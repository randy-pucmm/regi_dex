import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:regi_dex/app/champions_auto_sync.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/connectivity/champions_health.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';
import 'package:regi_dex/features/team_builder/data/champions_bulk_sync.dart';
import 'package:regi_dex/features/team_builder/data/champions_remote_source.dart';

import '../core/database/database_test_helpers.dart';
import '../features/team_builder/data/champions_test_data.dart';

SyncMetadataRow _row(String status) => SyncMetadataRow(
  resourceKey: 'champions-bulk',
  status: status,
  attempts: 0,
  cursorOffset: 0,
);

void main() {
  group('shouldStartChampionsBulk', () {
    test('arranca sin historial', () {
      expect(
        shouldStartChampionsBulk(
          bulk: null,
          running: false,
          afterReconnect: false,
        ),
        isTrue,
      );
    });

    test('no duplica una pasada en curso', () {
      expect(
        shouldStartChampionsBulk(
          bulk: null,
          running: true,
          afterReconnect: true,
        ),
        isFalse,
      );
    });

    test('tras un fallo lo reintenta el planificador, salvo al reconectar', () {
      final failed = _row(SyncMetadataStatus.failed);

      expect(
        shouldStartChampionsBulk(
          bulk: failed,
          running: false,
          afterReconnect: false,
        ),
        isFalse,
      );
      expect(
        shouldStartChampionsBulk(
          bulk: failed,
          running: false,
          afterReconnect: true,
        ),
        isTrue,
      );
    });
  });

  group('championsAutoSyncProvider', () {
    late AppDatabase db;
    late StreamController<ConnectivitySnapshot> connectivity;
    late ProviderContainer container;
    late List<String> paths;
    late ChampionsHealth health;
    var failEverything = false;

    setUp(() async {
      failEverything = false;
      health = ChampionsHealth();
      db = createTestDatabase();
      // Un equipo guardado con alpha: es lo único cuyo uso se baja de fondo.
      await db.teamDao.saveTeam(
        team: TeamsCompanion.insert(
          name: 'Equipo',
          format: 'Singles',
          regulation: 'M-B',
          updatedAt: DateTime(2026, 11, 30),
        ),
        members: [
          TeamMembersCompanion.insert(
            teamId: 0,
            slot: 1,
            showdownId: 'alpha',
            nature: 'jolly',
          ),
        ],
        moves: const [],
      );
      connectivity = StreamController<ConnectivitySnapshot>();
      paths = [];
      final remote = ChampionsRemoteSource(
        endpoint: Uri.parse('https://champions.test'),
        client: MockClient((request) async {
          paths.add(request.url.path);
          if (failEverything) return http.Response('', 503);
          if (request.url.path == '/api') {
            return http.Response.bytes(
              championsIndexBytes(
                pokemon: [championsPokemonJson(showdownId: 'alpha')],
              ),
              200,
            );
          }
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'season': 'Current',
                'rows': [
                  {
                    'category': 'move',
                    'rank': 1,
                    'name': 'Protect',
                    'percentage_value': 50.0,
                  },
                ],
              }),
            ),
            200,
          );
        }),
        health: health,
        log: (_) {},
      );
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          serviceStatusProvider.overrideWith((ref) => connectivity.stream),
          championsHealthProvider.overrideWithValue(health),
          championsRemoteSourceProvider.overrideWithValue(remote),
        ],
      );
      container.listen(serviceStatusProvider, (_, _) {});
      container.listen(championsAutoSyncProvider, (_, _) {});
    });
    tearDown(() async {
      container.dispose();
      await connectivity.close();
      await db.close();
    });

    Future<void> emit(
      ServiceStatus status, {
      NetworkKind kind = NetworkKind.wifi,
    }) async {
      connectivity.add(ConnectivitySnapshot(status: status, networkKind: kind));
      await pumpEventQueue(times: 80);
    }

    // El índice se traduce en un isolate real y la pausa entre peticiones es
    // real: espera a que la fila deje de estar «en curso».
    Future<void> settled() async {
      for (var i = 0; i < 200; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final entry = await db.syncMetadataDao.getEntry(
          ChampionsBulkSync.resourceKey,
        );
        if (entry != null && entry.status != SyncMetadataStatus.syncing) {
          return;
        }
      }
    }

    test('con servicio baja el índice y el uso de los dos formatos', () async {
      await emit(ServiceStatus.online);
      await settled();

      expect(paths.first, '/api');
      expect(paths.skip(1).toSet(), {
        '/api/battle/Singles/alpha',
        '/api/battle/Doubles/alpha',
      });
      final entry = await db.syncMetadataDao.getEntry(
        ChampionsBulkSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
    });

    test('sin servicio espera y baja al volver', () async {
      await emit(ServiceStatus.offline);
      expect(paths, isEmpty);

      await emit(ServiceStatus.online);
      await settled();

      expect(paths, isNotEmpty);
    });

    test('con el interruptor apagado no baja y al encenderlo sí', () async {
      container.read(backgroundSyncProvider.notifier).setPokemonData(false);
      await emit(ServiceStatus.online);
      expect(paths, isEmpty);

      container.read(backgroundSyncProvider.notifier).setPokemonData(true);
      await pumpEventQueue(times: 80);
      await settled();

      expect(paths, isNotEmpty);
    });

    test('con datos móviles apagados espera al Wi-Fi', () async {
      await emit(ServiceStatus.online, kind: NetworkKind.mobile);
      expect(paths, isEmpty);

      await emit(ServiceStatus.online);
      await settled();

      expect(paths, isNotEmpty);
    });

    test(
      'con todo en local no pide datos pero sí comprueba Champions',
      () async {
        await emit(ServiceStatus.online);
        await settled();
        expect(health.current, ApiHealth.ok);
        paths.clear();

        // Al volver la red el estado se reinicia y, sin nada que bajar, una
        // petición de un solo Pokémon lo vuelve a confirmar.
        await emit(ServiceStatus.offline);
        await emit(ServiceStatus.online);
        for (var i = 0; i < 40 && health.current != ApiHealth.ok; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }

        expect(health.current, ApiHealth.ok);
        expect(paths, ['/api/battle/Singles/alpha']);
      },
    );

    test(
      'tras un fallo no insiste: espera un rato largo y no reintenta enseguida',
      () async {
        failEverything = true;
        await emit(ServiceStatus.online);
        await settled();
        final calls = paths.length;

        // Con el backoff rápido de antes habría reintentado a los 2 s.
        await Future<void>.delayed(const Duration(seconds: 3));

        expect(
          calls,
          1,
          reason: 'solo el índice: el primer fallo corta la pasada',
        );
        expect(paths, hasLength(calls));
        expect(health.current, ApiHealth.down);
      },
    );

    test('con todo al día, al reconectar solo hace la comprobación', () async {
      await emit(ServiceStatus.online);
      await settled();
      final calls = paths.length;

      await emit(ServiceStatus.offline);
      await emit(ServiceStatus.online);
      await pumpEventQueue(times: 80);
      await Future<void>.delayed(const Duration(milliseconds: 300));

      // Ni el índice ni el resto del uso: solo el Pokémon de la comprobación.
      expect(paths.length - calls, lessThanOrEqualTo(1));
      expect(paths.skip(calls), isNot(contains('/api')));
    });
  });
}
