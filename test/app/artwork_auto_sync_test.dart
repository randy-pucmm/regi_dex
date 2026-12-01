import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/artwork_auto_sync.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/images/image_prefetcher.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/artwork_sync.dart';
import 'package:regi_dex/features/pokemon/data/catalog_local_source.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_mapper.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';

import '../core/database/database_test_helpers.dart';
import '../features/pokemon/data/catalog_test_data.dart';

final _at = DateTime(2026, 11, 26, 9);

void main() {
  late AppDatabase db;
  late StreamController<ConnectivitySnapshot> connectivity;
  late ProviderContainer container;
  late List<String> downloaded;

  setUp(() async {
    db = createTestDatabase();
    downloaded = [];
    connectivity = StreamController<ConnectivitySnapshot>();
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
        artworkPrefetcherProvider.overrideWithValue(
          ImagePrefetcher(
            isCached: (_) async => false,
            download: (url) async => downloaded.add(url),
          ),
        ),
      ],
    );
    container.listen(serviceStatusProvider, (_, _) {});
    container.listen(artworkAutoSyncProvider, (_, _) {});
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
    await pumpEventQueue(times: 50);
  }

  Future<void> completeCatalog() => db.syncMetadataDao.upsert(
    SyncMetadataEntriesCompanion.insert(
      resourceKey: 'catalog',
      status: SyncMetadataStatus.completed,
      lastSuccessAt: Value(_at),
    ),
  );

  test('con el catálogo completo y servicio descarga los artworks', () async {
    await completeCatalog();
    await emit(ServiceStatus.online);

    expect(downloaded, [
      'https://img.test/a/1.png',
      'https://img.test/a/2.png',
      'https://img.test/a/3.png',
    ]);
    final entry = await db.syncMetadataDao.getEntry(ArtworkSync.resourceKey);
    expect(entry?.status, SyncMetadataStatus.completed);
  });

  test('con el interruptor apagado no descarga y al encenderlo sí', () async {
    container.read(backgroundSyncProvider.notifier).setArtworks(false);
    await completeCatalog();
    await emit(ServiceStatus.online);
    expect(downloaded, isEmpty);

    container.read(backgroundSyncProvider.notifier).setArtworks(true);
    await pumpEventQueue(times: 50);

    expect(downloaded, hasLength(3));
  });

  test('con datos móviles apagados espera al Wi-Fi', () async {
    await completeCatalog();
    await emit(ServiceStatus.online, kind: NetworkKind.mobile);
    expect(downloaded, isEmpty);

    await emit(ServiceStatus.online);

    expect(downloaded, hasLength(3));
  });

  test('sin servicio espera y descarga al volver', () async {
    await completeCatalog();
    await emit(ServiceStatus.offline);
    expect(downloaded, isEmpty);

    await emit(ServiceStatus.online);

    expect(downloaded, hasLength(3));
  });

  test('ya descargados no vuelve a bajarlos al reconectar', () async {
    await completeCatalog();
    await emit(ServiceStatus.online);
    await emit(ServiceStatus.offline);
    await emit(ServiceStatus.online);

    expect(downloaded, hasLength(3));
  });
}
