import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/detail_bulk_auto_sync.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/catalog_local_source.dart';
import 'package:regi_dex/features/pokemon/data/detail_bulk_sync.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_mapper.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';

import '../core/database/database_test_helpers.dart';
import '../features/pokemon/data/catalog_test_data.dart';
import '../features/pokemon/data/fake_pokemon_remote.dart';

final _at = DateTime(2026, 11, 26, 9);

SyncMetadataRow _row(
  String key, {
  String status = SyncMetadataStatus.completed,
  DateTime? lastSuccessAt,
  int cursorOffset = 0,
}) => SyncMetadataRow(
  resourceKey: key,
  status: status,
  lastSuccessAt: lastSuccessAt,
  attempts: 0,
  cursorOffset: cursorOffset,
);

void main() {
  group('shouldStartDetailBulk', () {
    final catalog = _row('catalog', lastSuccessAt: _at);

    bool should({
      SyncMetadataRow? bulk,
      SyncMetadataRow? catalogRow,
      bool running = false,
      bool afterReconnect = false,
    }) => shouldStartDetailBulk(
      bulk: bulk,
      catalog: catalogRow ?? catalog,
      running: running,
      afterReconnect: afterReconnect,
    );

    test('con el catálogo completo arranca', () => expect(should(), isTrue));

    test('sin catálogo completo o a medias espera', () {
      expect(should(catalogRow: _row('catalog')), isFalse);
      expect(
        should(
          catalogRow: _row('catalog', lastSuccessAt: _at, cursorOffset: 200),
        ),
        isFalse,
      );
    });

    test('con una pasada corriendo no duplica', () {
      expect(should(running: true), isFalse);
    });

    test('tras un fallo lo reintenta el planificador, salvo al reconectar', () {
      final failed = _row('detail-bulk', status: SyncMetadataStatus.failed);

      expect(should(bulk: failed), isFalse);
      expect(should(bulk: failed, afterReconnect: true), isTrue);
    });
  });

  group('detailBulkAutoSyncProvider', () {
    late AppDatabase db;
    late StreamController<ConnectivitySnapshot> connectivity;
    late FakePokemonRemote remote;
    late ProviderContainer container;

    setUp(() async {
      db = createTestDatabase();
      connectivity = StreamController<ConnectivitySnapshot>();
      remote = FakePokemonRemote();
      final local = CatalogLocalSource(db);
      await local.saveReference(mapReferenceData(syntheticReference()));
      await local.savePokemon(
        mapPokemonPage({
          'pokemon': [for (var id = 1; id <= 3; id++) syntheticPokemon(id)],
        }, _at),
      );
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          serviceStatusProvider.overrideWith((ref) => connectivity.stream),
          pokemonRemoteSourceProvider.overrideWithValue(remote),
        ],
      );
      container.listen(serviceStatusProvider, (_, _) {});
      container.listen(detailBulkAutoSyncProvider, (_, _) {});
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

    // La descarga mapea en un isolate real: espera a que la fila deje de estar
    // «en curso» (pumpEventQueue no espera al isolate).
    Future<void> settled() async {
      for (var i = 0; i < 100; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        final entry = await db.syncMetadataDao.getEntry(
          DetailBulkSync.resourceKey,
        );
        if (entry != null && entry.status != SyncMetadataStatus.syncing) {
          return;
        }
      }
    }

    Future<void> completeCatalog() => db.syncMetadataDao.upsert(
      SyncMetadataEntriesCompanion.insert(
        resourceKey: 'catalog',
        status: SyncMetadataStatus.completed,
        lastSuccessAt: Value(DateTime.now()),
      ),
    );

    test('con catálogo completo y servicio baja los detalles', () async {
      await completeCatalog();
      await emit(ServiceStatus.online);
      await settled();

      expect(remote.detailBatches, [
        [1, 2, 3],
      ]);
      final entry = await db.syncMetadataDao.getEntry(
        DetailBulkSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
    });

    test('no baja nada hasta que el catálogo esté completo', () async {
      await emit(ServiceStatus.online);
      expect(remote.detailBatches, isEmpty);

      await completeCatalog();
      await pumpEventQueue(times: 80);
      await settled();

      expect(remote.detailBatches, hasLength(1));
    });

    test('sin servicio espera y baja al volver', () async {
      await completeCatalog();
      await emit(ServiceStatus.offline);
      expect(remote.detailBatches, isEmpty);

      await emit(ServiceStatus.online);
      await settled();

      expect(remote.detailBatches, hasLength(1));
    });

    test('con todo vigente no vuelve a llamar ni en bucle', () async {
      await completeCatalog();
      await emit(ServiceStatus.online);
      await settled();
      await emit(ServiceStatus.offline);
      await emit(ServiceStatus.online);
      await pumpEventQueue(times: 80);

      expect(remote.detailBatches, hasLength(1));
    });

    test('con el interruptor apagado no descarga y al encenderlo sí', () async {
      container.read(backgroundSyncProvider.notifier).setPokemonData(false);
      await completeCatalog();
      await emit(ServiceStatus.online);
      expect(remote.detailBatches, isEmpty);

      container.read(backgroundSyncProvider.notifier).setPokemonData(true);
      await pumpEventQueue(times: 80);
      await settled();

      expect(remote.detailBatches, hasLength(1));
    });

    test('con datos móviles apagados no descarga hasta tener Wi-Fi', () async {
      await completeCatalog();
      await emit(ServiceStatus.online, kind: NetworkKind.mobile);
      expect(remote.detailBatches, isEmpty);
      // Ni siquiera abre una pasada vacía.
      expect(
        await db.syncMetadataDao.getEntry(DetailBulkSync.resourceKey),
        isNull,
      );

      await emit(ServiceStatus.online, kind: NetworkKind.wifi);
      await settled();

      expect(remote.detailBatches, hasLength(1));
    });

    test('con datos móviles permitidos descarga en red móvil', () async {
      container.read(backgroundSyncProvider.notifier).setAllowMobileData(true);
      await completeCatalog();

      await emit(ServiceStatus.online, kind: NetworkKind.mobile);
      await settled();

      expect(remote.detailBatches, hasLength(1));
    });

    test('un fallo no rompe: queda registrado para el reintento', () async {
      remote.batchFailure = const NetworkFailure();
      await completeCatalog();
      await emit(ServiceStatus.online);
      await settled();

      final entry = await db.syncMetadataDao.getEntry(
        DetailBulkSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.failed);
    });
  });
}
