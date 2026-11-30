// Casos límite de SyncCoordinator (RD-41): fallos al guardar su propio registro,
// resultados mezclados, dispose, intentos agotados y registros huérfanos.
import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/database/daos/sync_metadata_dao.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/core/sync/sync_status.dart';

import '../database/database_test_helpers.dart';
import 'fake_time.dart';

const _down = ServiceUnavailableFailure('caída', statusCode: 503);

/// DAO que falla a pedido: al leer, o solo al guardar un fallo.
class _FlakyDao extends SyncMetadataDao {
  _FlakyDao(super.db);

  var failReads = false;
  var failWhenSavingFailure = false;

  @override
  Future<SyncMetadataRow?> getEntry(String resourceKey) async {
    if (failReads) throw StateError('base cerrada');
    return super.getEntry(resourceKey);
  }

  @override
  Future<void> upsert(SyncMetadataEntriesCompanion entry) async {
    if (failWhenSavingFailure &&
        entry.status.value == SyncMetadataStatus.failed) {
      throw StateError('no se puede guardar el fallo');
    }
    return super.upsert(entry);
  }
}

void main() {
  late AppDatabase db;
  late FakeTime time;
  late List<String> logs;
  late SyncCoordinator coordinator;

  SyncCoordinator build({SyncMetadataDao? dao, BackoffPolicy? backoff}) =>
      SyncCoordinator(
        metadata: dao ?? db.syncMetadataDao,
        backoff: backoff ?? BackoffPolicy(jitter: 0),
        log: logs.add,
      );

  setUp(() {
    db = createTestDatabase();
    time = FakeTime();
    logs = [];
    coordinator = build();
  });
  tearDown(() async {
    coordinator.dispose();
    await db.close();
  });

  Future<SyncMetadataRow> metadataOf(String key) async =>
      (await db.syncMetadataDao.getEntry(key))!;

  /// Ejecuta una sincronización que falla con [failure] y espera el error.
  Future<void> failOnce(
    String key, [
    Object failure = _down,
    SyncCoordinator? on,
  ]) => time.run(
    () => expectLater(
      (on ?? coordinator).run<void>(key, () async => throw failure),
      throwsA(anything),
    ),
  );

  group('fallos del propio registro', () {
    test('si no puede leer su registro, la acción no corre ni queda la clave '
        'atascada', () async {
      final dao = _FlakyDao(db)..failReads = true;
      final flaky = build(dao: dao);
      addTearDown(flaky.dispose);
      var ran = false;

      await time.run(
        () => expectLater(
          flaky.run<void>('catalog', () async => ran = true),
          throwsA(isA<StateError>()),
        ),
      );

      expect(ran, isFalse);
      expect(flaky.isRunning('catalog'), isFalse);
      // Sin llegar a la acción, el estado global queda en fallida.
      expect(flaky.status, SyncStatus.fallida);

      dao.failReads = false;
      expect(await time.run(() => flaky.run('catalog', () async => 1)), 1);
      expect(flaky.status, SyncStatus.completada);
    });

    test('si no puede guardar el fallo, igual lanza el error de la acción', () {
      return time.run(() async {
        final dao = _FlakyDao(db)..failWhenSavingFailure = true;
        final flaky = build(dao: dao);
        addTearDown(flaky.dispose);

        await expectLater(
          flaky.run<void>('catalog', () async => throw _down),
          throwsA(_down),
        );

        // El error original no se tapa y el estado global sigue su camino.
        expect(flaky.status, SyncStatus.esperandoReintento);
        // La fila se queda en «syncing»: la siguiente sincronización la
        // reemplaza.
        expect(
          (await metadataOf('catalog')).status,
          SyncMetadataStatus.syncing,
        );
        expect(logs.single, contains('catalog falló (intento 1 de 5)'));
      });
    });
  });

  group('estado global con varios recursos', () {
    test('el último en terminar decide: si falla uno y el otro termina bien, '
        'queda completada', () {
      return time.run(() async {
        final failing = Completer<void>();
        final ok = Completer<void>();
        final first = coordinator.run('reference', () => failing.future);
        final second = coordinator.run('catalog', () => ok.future);
        await pumpEventQueue();

        failing.completeError(_down);
        await expectLater(first, throwsA(_down));
        expect(coordinator.status, SyncStatus.sincronizando);
        ok.complete();
        await second;

        expect(coordinator.status, SyncStatus.completada);
        // El detalle de cada recurso no se pierde: está en sync_metadata.
        expect(
          (await metadataOf('reference')).status,
          SyncMetadataStatus.failed,
        );
        expect(
          (await metadataOf('catalog')).status,
          SyncMetadataStatus.completed,
        );
      });
    });

    test('si el último en terminar falla, queda esperando el reintento', () {
      return time.run(() async {
        final ok = Completer<void>();
        final failing = Completer<void>();
        final first = coordinator.run('reference', () => ok.future);
        final second = coordinator.run('catalog', () => failing.future);
        await pumpEventQueue();

        ok.complete();
        await first;
        expect(coordinator.status, SyncStatus.sincronizando);
        failing.completeError(_down);
        await expectLater(second, throwsA(_down));

        expect(coordinator.status, SyncStatus.esperandoReintento);
      });
    });
  });

  group('dispose', () {
    test('se puede llamar más de una vez', () {
      coordinator.dispose();

      expect(coordinator.dispose, returnsNormally);
    });

    test('después, run sigue guardando el registro pero ya no publica', () {
      return time.run(() async {
        final emitted = <SyncStatus>[];
        coordinator.statuses.listen(emitted.add);
        await pumpEventQueue();
        coordinator.dispose();
        await pumpEventQueue();
        final before = List.of(emitted);

        await coordinator.run('catalog', () async {});
        await pumpEventQueue();

        expect(emitted, before);
        expect(coordinator.status, SyncStatus.inactiva);
        expect(
          (await metadataOf('catalog')).status,
          SyncMetadataStatus.completed,
        );
      });
    });

    test('statuses entrega el estado actual y se cierra', () async {
      coordinator.dispose();

      expect(await coordinator.statuses.toList(), [SyncStatus.inactiva]);
    });

    test('cada suscriptor recibe el estado actual y cancelar deja de '
        'entregarle', () {
      return time.run(() async {
        final a = <SyncStatus>[];
        final b = <SyncStatus>[];
        final subscription = coordinator.statuses.listen(a.add);
        coordinator.statuses.listen(b.add);
        await pumpEventQueue();
        expect(a, [SyncStatus.inactiva]);
        expect(b, [SyncStatus.inactiva]);

        await subscription.cancel();
        await coordinator.run('catalog', () async {});
        await pumpEventQueue();

        expect(a, [SyncStatus.inactiva]);
        expect(b, [
          SyncStatus.inactiva,
          SyncStatus.sincronizando,
          SyncStatus.completada,
        ]);
      });
    });
  });

  group('intentos', () {
    test('pasado el quinto fallo los intentos siguen contando sin '
        'reintento', () async {
      for (var i = 0; i < 6; i++) {
        await failOnce('catalog');
      }

      final row = await metadataOf('catalog');
      expect(row.attempts, 6);
      expect(row.status, SyncMetadataStatus.failed);
      expect(row.nextRetryAt, isNull);
      expect(logs.last, contains('intento 6 de 5'));
      expect(logs.last, contains('sin más reintentos'));
    });

    test('con otro máximo de intentos, el último ya no reintenta', () async {
      final two = build(backoff: BackoffPolicy(jitter: 0, maxAttempts: 2));
      addTearDown(two.dispose);
      final emitted = <SyncStatus>[];
      two.statuses.listen(emitted.add);
      await pumpEventQueue();

      await failOnce('catalog', _down, two);
      expect((await metadataOf('catalog')).nextRetryAt, isNotNull);
      await failOnce('catalog', _down, two);
      await pumpEventQueue();

      final row = await metadataOf('catalog');
      expect(row.attempts, 2);
      expect(row.nextRetryAt, isNull);
      expect(logs.last, contains('intento 2 de 2'));
      expect(logs.last, contains('sin más reintentos'));
      expect(emitted.last, SyncStatus.inactiva);
    });

    test('un registro «syncing» de una app cerrada a la fuerza no estorba y '
        'conserva los intentos', () async {
      await db.syncMetadataDao.upsert(
        SyncMetadataEntriesCompanion.insert(
          resourceKey: 'catalog',
          status: SyncMetadataStatus.syncing,
          attempts: const Value(2),
        ),
      );

      await failOnce('catalog');

      final row = await metadataOf('catalog');
      expect(row.attempts, 3);
      expect(row.nextRetryAt, time.now.add(const Duration(seconds: 8)));

      await time.run(() => coordinator.run('catalog', () async {}));
      expect(
        (await metadataOf('catalog')).status,
        SyncMetadataStatus.completed,
      );
      expect((await metadataOf('catalog')).attempts, 0);
    });

    test('con el jitter por defecto la espera queda dentro de ±20 %', () async {
      final jittery = build(backoff: BackoffPolicy());
      addTearDown(jittery.dispose);

      for (var i = 0; i < 20; i++) {
        await failOnce('recurso-$i', _down, jittery);
      }

      // La base guarda las horas en segundos enteros; la espera exacta sale en
      // la consola.
      final waits = [
        for (final line in logs)
          double.parse(
            RegExp(r'reintento en ([\d.]+) s').firstMatch(line)![1]!,
          ),
      ];
      expect(waits, hasLength(20));
      expect(waits, everyElement(inInclusiveRange(1.6, 2.4)));
      expect(waits.toSet().length, greaterThan(1));
    });
  });

  group('el error que queda guardado', () {
    final cases = <String, (Object, String)>{
      'timeout': (const TimeoutFailure(), 'TimeoutFailure'),
      'datos parciales': (
        const PartialDataFailure('con errores', data: {'pokemon': []}),
        'PartialDataFailure: con errores',
      ),
      'validación': (
        const ValidationFailure('falta el id'),
        'ValidationFailure: falta el id',
      ),
      'sin conexión': (const NetworkFailure(), 'NetworkFailure'),
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () async {
        await failOnce('catalog', value.$1);

        expect((await metadataOf('catalog')).lastError, contains(value.$2));
        expect(logs.single, contains(value.$2));
      });
    }
  });
}
