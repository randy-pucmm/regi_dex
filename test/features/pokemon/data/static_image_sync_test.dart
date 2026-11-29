import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/static_image_auto_sync.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/images/image_prefetcher.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/image_sync.dart';
import 'package:regi_dex/features/pokemon/data/static_image_sync.dart';

import '../../../core/database/database_test_helpers.dart';

SyncMetadataRow _row({
  String status = SyncMetadataStatus.completed,
  int cursorOffset = 6,
}) => SyncMetadataRow(
  resourceKey: StaticImageSync.resourceKey,
  status: status,
  attempts: 0,
  cursorOffset: cursorOffset,
);

void main() {
  group('staticImagesNeedSync', () {
    test('sin fila hay que bajarlas', () {
      expect(staticImagesNeedSync(null, 6), isTrue);
    });

    test('completada con la misma cantidad está al día', () {
      expect(staticImagesNeedSync(_row(), 6), isFalse);
    });

    test('una lista más larga en una versión nueva las vuelve a pedir', () {
      expect(staticImagesNeedSync(_row(), 7), isTrue);
    });

    test('fallida o a medias también hace falta', () {
      expect(
        staticImagesNeedSync(_row(status: SyncMetadataStatus.failed), 6),
        isTrue,
      );
      expect(
        staticImagesNeedSync(_row(status: SyncMetadataStatus.syncing), 6),
        isTrue,
      );
    });
  });

  group('shouldStartStaticImageSync', () {
    bool start({
      SyncMetadataRow? row,
      bool running = false,
      bool afterReconnect = false,
    }) => shouldStartStaticImageSync(
      row: row,
      expected: 6,
      running: running,
      afterReconnect: afterReconnect,
    );

    test('arranca la primera vez, sin esperar al catálogo', () {
      expect(start(), isTrue);
    });

    test('no arranca si ya está al día ni si ya corre', () {
      expect(start(row: _row()), isFalse);
      expect(start(running: true), isFalse);
    });

    test('tras un fallo espera al reintento salvo que vuelva el servicio', () {
      final failed = _row(status: SyncMetadataStatus.failed);

      expect(start(row: failed), isFalse);
      expect(start(row: failed, afterReconnect: true), isTrue);
    });

    test('una pasada marcada en curso que ya no corre se retoma', () {
      expect(start(row: _row(status: SyncMetadataStatus.syncing)), isTrue);
    });
  });

  group('StaticImageSync', () {
    late AppDatabase db;
    late SyncCoordinator coordinator;
    late List<String> downloaded;
    late Map<String, Object> errors;
    late StaticImageSync sync;
    final urls = [for (var i = 1; i <= 6; i++) 'https://img.test/regi$i.png'];

    setUp(() {
      db = createTestDatabase();
      downloaded = [];
      errors = {};
      coordinator = SyncCoordinator(
        metadata: db.syncMetadataDao,
        backoff: BackoffPolicy(jitter: 0),
        log: (_) {},
      );
      sync = StaticImageSync(
        urls: urls,
        prefetcher: ImagePrefetcher(
          isCached: (_) async => false,
          download: (url) async {
            final error = errors[url];
            if (error != null) throw error;
            downloaded.add(url);
          },
        ),
        coordinator: coordinator,
        metadata: db.syncMetadataDao,
      );
    });
    tearDown(() async {
      coordinator.dispose();
      await db.close();
    });

    test('baja las seis, queda completada y recuerda cuántas eran', () async {
      await sync.run();

      expect(downloaded.toSet(), urls.toSet());
      final entry = await db.syncMetadataDao.getEntry(
        StaticImageSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
      expect(entry?.lastSuccessAt, isNotNull);
      expect(entry?.cursorOffset, 6);
      expect(staticImagesNeedSync(entry, urls.length), isFalse);
    });

    test(
      'si falta alguna por la red, falla y queda lista para reintentar',
      () async {
        errors[urls[2]] = StateError('sin red');

        await expectLater(sync.run(), throwsA(isA<ImageSyncIncomplete>()));

        final entry = await db.syncMetadataDao.getEntry(
          StaticImageSync.resourceKey,
        );
        expect(entry?.status, SyncMetadataStatus.failed);
        expect(entry?.attempts, 1);
        expect(entry?.nextRetryAt, isNotNull);
        expect(staticImagesNeedSync(entry, urls.length), isTrue);
      },
    );

    test('una imagen que el servidor no tiene (404) no es un fallo', () async {
      errors[urls[0]] = HttpExceptionWithStatus(404, 'no existe');

      await sync.run();

      final entry = await db.syncMetadataDao.getEntry(
        StaticImageSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
      expect(downloaded, hasLength(5));
    });

    test('un reintento tras el fallo completa lo que faltaba', () async {
      errors[urls[2]] = StateError('sin red');
      await expectLater(sync.run(), throwsA(isA<ImageSyncIncomplete>()));
      errors.clear();

      await sync.run();

      final entry = await db.syncMetadataDao.getEntry(
        StaticImageSync.resourceKey,
      );
      expect(entry?.status, SyncMetadataStatus.completed);
      expect(entry?.cursorOffset, 6);
      expect(entry?.attempts, 0);
    });

    test('dos ejecuciones a la vez comparten una sola pasada', () async {
      await Future.wait([sync.run(), sync.run()]);

      expect(downloaded, hasLength(6));
    });

    test('la lista de URL no se puede modificar desde fuera', () {
      expect(() => sync.urls.add('x'), throwsUnsupportedError);
    });
  });
}
