// Casos límite de SyncRetryScheduler (RD-41): dispose, horas ya vencidas, filas
// repetidas, claves que desaparecen y varios recursos pendientes a la vez.
import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/core/sync/sync_retry_scheduler.dart';

SyncMetadataRow _row(
  String key,
  DateTime? retryAt, {
  String status = SyncMetadataStatus.failed,
  int attempts = 1,
}) => SyncMetadataRow(
  resourceKey: key,
  status: status,
  attempts: attempts,
  nextRetryAt: retryAt,
  cursorOffset: 0,
);

void main() {
  late StreamController<List<SyncMetadataRow>> rows;
  late List<String> retried;
  late bool online;
  late SyncRetryScheduler scheduler;

  SyncRetryScheduler build() => SyncRetryScheduler(
    rows: rows.stream,
    isOnline: () => online,
    retry: (key) async => retried.add(key),
  )..start();

  Duration seconds(int n) => Duration(seconds: n);

  setUp(() {
    rows = StreamController<List<SyncMetadataRow>>();
    retried = [];
    online = true;
  });
  tearDown(() async {
    scheduler.dispose();
    await rows.close();
  });

  group('dispose', () {
    test('cancela los temporizadores pendientes', () {
      fakeAsync((async) {
        scheduler = build();
        rows.add([_row('catalog', clock.now().add(seconds(5)))]);
        async.flushMicrotasks();

        scheduler.dispose();
        async.elapse(seconds(30));

        expect(retried, isEmpty);
      });
    });

    test('después, onServiceOnline ya no reintenta nada', () {
      fakeAsync((async) {
        scheduler = build();
        online = false;
        rows.add([_row('catalog', clock.now().add(seconds(1)))]);
        async.elapse(seconds(5));

        scheduler.dispose();
        online = true;
        scheduler.onServiceOnline();
        async.flushMicrotasks();

        expect(retried, isEmpty);
      });
    });

    test('después, start no vuelve a observar las filas', () {
      fakeAsync((async) {
        scheduler = build();
        scheduler.dispose();

        scheduler.start();
        rows.add([_row('catalog', clock.now().add(seconds(1)))]);
        async.elapse(seconds(5));

        expect(retried, isEmpty);
      });
    });

    test('se puede llamar más de una vez', () {
      scheduler = build();
      scheduler.dispose();

      expect(scheduler.dispose, returnsNormally);
    });
  });

  group('start', () {
    test('llamarlo otra vez no duplica la suscripción ni el reintento', () {
      fakeAsync((async) {
        scheduler = build();

        scheduler.start();
        rows.add([_row('catalog', clock.now().add(seconds(1)))]);
        async.elapse(seconds(2));

        expect(retried, ['catalog']);
      });
    });
  });

  group('horas', () {
    test('una hora que ya pasó (app reabierta) reintenta de inmediato', () {
      fakeAsync((async) {
        scheduler = build();

        rows.add([_row('catalog', clock.now().subtract(seconds(30)))]);
        async.elapse(Duration.zero);

        expect(retried, ['catalog']);
      });
    });

    test('la misma fila repetida no reprograma ni duplica el reintento', () {
      fakeAsync((async) {
        scheduler = build();
        final at = clock.now().add(seconds(4));

        rows.add([_row('catalog', at)]);
        async.flushMicrotasks();
        async.elapse(seconds(2));
        rows.add([_row('catalog', at), _row('reference', null, attempts: 5)]);
        async.elapse(seconds(2));

        // Si se hubiera reprogramado desde cero, no habría llegado todavía.
        expect(retried, ['catalog']);
        async.elapse(seconds(10));
        expect(retried, ['catalog']);
      });
    });
  });

  group('filas', () {
    test('si la clave desaparece de las filas, cancela su reintento', () {
      fakeAsync((async) {
        scheduler = build();
        rows.add([_row('catalog', clock.now().add(seconds(5)))]);
        async.flushMicrotasks();

        rows.add(const []);
        async.elapse(seconds(10));

        expect(retried, isEmpty);
      });
    });

    test('una fila «syncing» con nextRetryAt no se programa', () {
      fakeAsync((async) {
        scheduler = build();

        rows.add([
          _row(
            'catalog',
            clock.now().add(seconds(1)),
            status: SyncMetadataStatus.syncing,
          ),
        ]);
        async.elapse(seconds(10));

        expect(retried, isEmpty);
      });
    });

    test('con varios recursos, cada uno reintenta a su hora', () {
      fakeAsync((async) {
        scheduler = build();
        final start = clock.now();
        rows.add([
          _row('catalog', start.add(seconds(2))),
          _row('images', start.add(seconds(6))),
          _row('detail:25', start.add(seconds(4))),
        ]);

        async.elapse(seconds(3));
        expect(retried, ['catalog']);
        async.elapse(seconds(2));
        expect(retried, ['catalog', 'detail:25']);
        async.elapse(seconds(2));
        expect(retried, ['catalog', 'detail:25', 'images']);
      });
    });
  });

  group('sin servicio', () {
    test('al volver, reintenta todos los vencidos y deja los que no tocan', () {
      fakeAsync((async) {
        scheduler = build();
        online = false;
        final start = clock.now();
        rows.add([
          _row('catalog', start.add(seconds(1))),
          _row('images', start.add(seconds(2))),
          _row('detail:25', start.add(const Duration(minutes: 5))),
        ]);
        async.elapse(seconds(10));
        expect(retried, isEmpty);

        online = true;
        scheduler.onServiceOnline();
        async.flushMicrotasks();

        expect(retried, ['catalog', 'images']);
        async.elapse(const Duration(minutes: 5));
        expect(retried, ['catalog', 'images', 'detail:25']);
      });
    });

    test(
      'una fila repetida mientras no hay servicio no pierde el pendiente',
      () {
        fakeAsync((async) {
          scheduler = build();
          online = false;
          final at = clock.now().add(seconds(1));
          rows.add([_row('catalog', at)]);
          async.elapse(seconds(5));

          rows.add([_row('catalog', at), _row('images', null, attempts: 5)]);
          async.elapse(seconds(5));
          expect(retried, isEmpty);

          online = true;
          scheduler.onServiceOnline();
          async.flushMicrotasks();
          expect(retried, ['catalog']);
        });
      },
    );
  });
}
