import 'dart:async';

import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/static_image_auto_sync.dart';
import 'package:regi_dex/app/sync_retry.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/images/image_prefetcher.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/static_image_sync.dart';
import 'package:regi_dex/ui/tokens/regi_sprites.dart';

import '../core/database/database_test_helpers.dart';

void main() {
  test('las imágenes fijas se reintentan solas', () {
    expect(isRetryable(StaticImageSync.resourceKey), isTrue);
    expect(isRetryable('images'), isTrue);
  });

  group('staticImageAutoSyncProvider', () {
    late AppDatabase db;
    late StreamController<ConnectivitySnapshot> connectivity;
    late List<String> downloaded;
    late Set<String> failing;
    late ProviderContainer container;

    setUp(() {
      db = createTestDatabase();
      connectivity = StreamController<ConnectivitySnapshot>();
      downloaded = [];
      failing = {};
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          serviceStatusProvider.overrideWith((ref) => connectivity.stream),
          imagePrefetcherProvider.overrideWithValue(
            ImagePrefetcher(
              isCached: (_) async => false,
              download: (url) async {
                if (failing.contains(url)) throw StateError('sin red');
                downloaded.add(url);
              },
            ),
          ),
        ],
      );
      container.listen(serviceStatusProvider, (_, _) {});
      container.listen(staticImageAutoSyncProvider, (_, _) {});
      container.listen(syncRetryProvider, (_, _) {});
    });
    tearDown(() async {
      container.dispose();
      await connectivity.close();
      await db.close();
    });

    Future<void> emit(ServiceStatus status) async {
      connectivity.add(ConnectivitySnapshot(status: status));
      await pumpEventQueue(times: 50);
    }

    test('con servicio baja los seis Regis sin esperar al catálogo', () async {
      await emit(ServiceStatus.online);

      expect(downloaded.toSet(), RegiSprites.all.toSet());
      final entry = await db.syncMetadataDao.getEntry(
        StaticImageSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
    });

    test('sin servicio espera y descarga al volver', () async {
      await emit(ServiceStatus.offline);
      expect(downloaded, isEmpty);

      await emit(ServiceStatus.online);

      expect(downloaded, hasLength(6));
    });

    test(
      'ya descargadas, un nuevo estado online no vuelve a bajarlas',
      () async {
        await emit(ServiceStatus.online);
        await emit(ServiceStatus.offline);
        await emit(ServiceStatus.online);

        expect(downloaded, hasLength(6));
      },
    );

    test(
      'si una falla, queda registrado y se reintenta al volver el servicio',
      () async {
        failing.add(RegiSprites.all[3]);
        await emit(ServiceStatus.online);
        var entry = await db.syncMetadataDao.getEntry(
          StaticImageSync.resourceKey,
        );
        expect(entry?.status, SyncMetadataStatus.failed);

        failing.clear();
        await emit(ServiceStatus.offline);
        await emit(ServiceStatus.online);

        entry = await db.syncMetadataDao.getEntry(StaticImageSync.resourceKey);
        expect(entry?.status, SyncMetadataStatus.completed);
        expect(downloaded, contains(RegiSprites.all[3]));
      },
    );

    test(
      'el planificador relanza una pasada fallida cuyo reintento ya venció',
      () async {
        await emit(ServiceStatus.offline);
        await db.syncMetadataDao.upsert(
          SyncMetadataEntriesCompanion.insert(
            resourceKey: StaticImageSync.resourceKey,
            status: SyncMetadataStatus.failed,
            attempts: const Value(1),
            nextRetryAt: Value(
              clock.now().subtract(const Duration(seconds: 1)),
            ),
          ),
        );
        await pumpEventQueue(times: 50);
        expect(downloaded, isEmpty);

        await emit(ServiceStatus.online);

        expect(downloaded, hasLength(6));
      },
    );
  });
}
