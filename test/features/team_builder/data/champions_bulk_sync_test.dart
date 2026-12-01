import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:regi_dex/core/connectivity/champions_health.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/network/champions_config.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/foreground_activity.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/team_builder/data/champions_bulk_sync.dart';
import 'package:regi_dex/features/team_builder/data/champions_local_source.dart';
import 'package:regi_dex/features/team_builder/data/champions_remote_source.dart';
import 'package:regi_dex/features/team_builder/data/champions_sync.dart';
import 'package:regi_dex/features/team_builder/data/champions_usage_sync.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../core/sync/fake_time.dart';
import 'champions_test_data.dart';

/// Respuesta mínima de `GET /api/battle/{formato}/{id}`.
http.Response _usage(String id, String format) => http.Response.bytes(
  utf8.encode(
    jsonEncode({
      'pokemon': id,
      'showdownId': id,
      'format': format,
      'season': 'Current',
      'rows': [
        {
          'pokemon': id,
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

void main() {
  late AppDatabase db;
  late FakeTime time;
  late SyncCoordinator coordinator;
  late ChampionsLocalSource local;
  late ForegroundActivity activity;
  late ChampionsHealth health;
  late List<String> paths;
  late List<Duration> pauses;
  late http.Response Function(http.Request) handler;

  setUp(() async {
    db = createTestDatabase();
    time = FakeTime();
    coordinator = SyncCoordinator(
      metadata: db.syncMetadataDao,
      backoff: BackoffPolicy(jitter: 0),
      log: (_) {},
    );
    local = ChampionsLocalSource(db);
    activity = ForegroundActivity();
    health = ChampionsHealth();
    paths = [];
    pauses = [];
    handler = (request) {
      final path = request.url.path;
      if (path == '/api') {
        return http.Response.bytes(
          championsIndexBytes(
            pokemon: [
              for (final id in ['alpha', 'beta', 'gamma'])
                championsPokemonJson(showdownId: id),
            ],
          ),
          200,
        );
      }
      final parts = path.split('/'); // '', api, battle, formato, id
      return _usage(parts[4], parts[3]);
    };
  });
  tearDown(() async {
    health.dispose();
    coordinator.dispose();
    await db.close();
  });

  ChampionsBulkSync bulk({
    int perHour = 120,
    bool Function()? canContinue,
    ForegroundActivity? foreground,
  }) {
    final remote = ChampionsRemoteSource(
      endpoint: Uri.parse('https://champions.test'),
      client: MockClient((request) async {
        paths.add(request.url.path);
        return handler(request);
      }),
      health: health,
      log: (_) {},
    );
    return ChampionsBulkSync(
      sync: ChampionsSync(
        remote: remote,
        local: local,
        coordinator: coordinator,
        offload: <R>(computation) async => computation(),
        log: (_) {},
      ),
      usageSync: ChampionsUsageSync(
        remote: remote,
        local: local,
        coordinator: coordinator,
      ),
      local: local,
      coordinator: coordinator,
      activity: foreground ?? activity,
      canContinue: canContinue,
      perHour: perHour,
      delay: (pause) async => pauses.add(pause),
    );
  }

  Future<ChampionsBulkResult> run(ChampionsBulkSync sync) =>
      time.run(() => sync.run());

  /// Guarda un equipo con estos miembros (lo único cuyo uso se baja de fondo).
  Future<void> saveTeam(List<String> members) => db.teamDao.saveTeam(
    team: TeamsCompanion.insert(
      name: 'Equipo',
      format: TeamFormat.singles.apiName,
      regulation: 'M-B',
      updatedAt: time.now,
    ),
    members: [
      for (var i = 0; i < members.length; i++)
        TeamMembersCompanion.insert(
          teamId: 0,
          slot: i + 1,
          showdownId: members[i],
          nature: 'jolly',
        ),
    ],
    moves: const [],
  );

  test('baja el índice y el uso de los Pokémon de los equipos guardados en los dos formatos', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    final result = await run(bulk());

    expect(paths.first, '/api');
    expect(paths.skip(1), hasLength(6));
    expect(paths.skip(1).toSet(), {
      for (final id in ['alpha', 'beta', 'gamma'])
        for (final format in ['Singles', 'Doubles']) '/api/battle/$format/$id',
    });
    expect(result.downloaded, 6);
    expect(result.pending, 0);
    expect(pauses, everyElement(championsBackgroundPace));
    expect(pauses, hasLength(6));
  });

  test('no repite lo que ya está en local ni el índice vigente', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    await run(bulk());
    paths.clear();

    final result = await run(bulk());

    expect(paths, isEmpty);
    expect(result.downloaded, 0);
    expect(result.pending, 0);
  });

  test('un uso de hace más de 7 días se vuelve a pedir', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    await run(bulk());
    paths.clear();
    time.advance(const Duration(days: 8));

    final result = await run(bulk());

    // El índice vencido (24 h) y los seis usos vencidos (7 días).
    expect(paths.first, '/api');
    expect(result.downloaded, 6);
  });

  test('sin equipos guardados solo baja el índice', () async {
    final result = await run(bulk());

    expect(paths, ['/api']);
    expect(result.downloaded, 0);
    expect(result.pending, 0);
  });

  test(
    'solo pide el uso de los Pokémon de los equipos, no el de todo el índice',
    () async {
      await saveTeam(['gamma']);

      final result = await run(bulk());

      expect(paths, [
        '/api',
        '/api/battle/Singles/gamma',
        '/api/battle/Doubles/gamma',
      ]);
      expect(result.downloaded, 2);
    },
  );

  test('ignora a un miembro que ya no está en el índice', () async {
    await saveTeam(['desaparecido']);

    final result = await run(bulk());

    expect(paths, ['/api']);
    expect(result.pending, 0);
  });

  test('respeta el tope por hora y dice cuánto esperar', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    final result = await run(bulk(perHour: 4));

    expect(paths.skip(1), hasLength(4));
    expect(result.downloaded, 4);
    expect(result.pending, 2);
    expect(result.waitFor, const Duration(hours: 1));
  });

  test('el tope por hora se libera con el tiempo', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    final sync = bulk(perHour: 4);
    await run(sync);
    paths.clear();
    time.advance(const Duration(hours: 1, minutes: 1));

    final result = await run(sync);

    // El índice sigue vigente (24 h): solo los dos usos que faltaban.
    expect(paths, hasLength(2));
    expect(result.pending, 0);
  });

  test(
    'un 404 de un Pokémon sin datos se salta y sigue con el resto',
    () async {
      await saveTeam(['alpha', 'beta', 'gamma']);
      final normal = handler;
      handler = (request) => request.url.path.endsWith('/beta')
          ? http.Response('', 404)
          : normal(request);

      final result = await run(bulk());

      expect(result.downloaded, 4);
      expect(result.pending, 0);
      expect(health.current, ApiHealth.ok);
    },
  );

  test('no repite un 404 reciente en la pasada siguiente', () async {
    await saveTeam(['beta']);
    final normal = handler;
    handler = (request) => request.url.path.endsWith('/beta')
        ? http.Response('', 404)
        : normal(request);
    await run(bulk());
    paths.clear();

    final result = await run(bulk());

    expect(paths, isEmpty);
    expect(result.pending, 0);
  });

  test('vuelve a pedir un 404 pasados 7 días', () async {
    await saveTeam(['beta']);
    final normal = handler;
    handler = (request) => request.url.path.endsWith('/beta')
        ? http.Response('', 404)
        : normal(request);
    await run(bulk());
    paths.clear();
    time.advance(const Duration(days: 8));

    await run(bulk());

    expect(paths, contains('/api/battle/Singles/beta'));
  });

  test(
    'un fallo de red corta la pasada, se registra y marca Champions caído',
    () async {
      await saveTeam(['alpha', 'beta', 'gamma']);
      final normal = handler;
      handler = (request) => request.url.path.contains('/Doubles/')
          ? http.Response('', 503)
          : normal(request);

      await expectLater(run(bulk()), throwsA(isA<ServiceUnavailableFailure>()));

      final entry = await db.syncMetadataDao.getEntry(
        ChampionsBulkSync.resourceKey,
      );
      expect(entry!.status, SyncMetadataStatus.failed);
      expect(health.current, ApiHealth.down);
    },
  );

  test('si canContinue dice que no, solo actualiza el índice', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    final result = await run(bulk(canContinue: () => false));

    expect(paths, ['/api']);
    expect(result.downloaded, 0);
    expect(result.pending, 6);
  });

  test('cede el paso mientras haya una llamada de primer plano', () async {
    await saveTeam(['alpha', 'beta', 'gamma']);
    final foreground = ForegroundActivity();
    final release = foreground.track(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );

    final result = await run(bulk(foreground: foreground));
    await release;

    expect(result.downloaded, 6);
    expect(foreground.isBusy, isFalse);
  });
}
