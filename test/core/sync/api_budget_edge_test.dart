// Casos límite del presupuesto de llamadas (RD-41): fronteras exactas de la
// ventana y de la retención, pausas, guard bajo pausa y concurrencia, y lo que
// cuesta sincronizar el catálogo completo (1025 Pokémon).
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/database/daos/api_call_log_dao.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/api_budget.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/catalog_local_source.dart';
import 'package:regi_dex/features/pokemon/data/catalog_sync.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_remote_source.dart';

import '../../features/pokemon/data/fake_pokemon_remote.dart';
import '../database/database_test_helpers.dart';
import 'fake_time.dart';

/// Remoto cuyas llamadas pasan por el presupuesto, como en la app.
class _Budgeted implements PokemonRemoteSource {
  _Budgeted(this._inner, this._budget);

  final PokemonRemoteSource _inner;
  final ApiBudget _budget;

  @override
  Future<Map<String, dynamic>> fetchReference() =>
      _budget.guard('GetReferenceData', _inner.fetchReference);

  @override
  Future<Map<String, dynamic>> fetchPage({
    required int offset,
    required int limit,
  }) => _budget.guard(
    'GetPokemonPage',
    () => _inner.fetchPage(offset: offset, limit: limit),
  );

  @override
  Future<Map<String, dynamic>> fetchDetail(int id) =>
      _budget.guard('GetPokemonDetail', () => _inner.fetchDetail(id));

  @override
  Future<Map<String, dynamic>> searchPokemon({
    String? name,
    int? number,
    int limit = PokemonRemoteSource.searchLimit,
  }) => _budget.guard(
    'SearchPokemonRemote',
    () => _inner.searchPokemon(name: name, number: number, limit: limit),
  );

  @override
  Future<Map<String, dynamic>> fetchByIds(List<int> ids) =>
      _budget.guard('GetPokemonsByIds', () => _inner.fetchByIds(ids));
}

/// Registro de llamadas que falla en la primera escritura.
class _FlakyLog extends ApiCallLogDao {
  _FlakyLog(super.db);

  var failures = 1;

  @override
  Future<int> record(
    String operation, {
    DateTime? calledAt,
    int? httpStatus,
  }) async {
    if (failures > 0) {
      failures--;
      throw StateError('base ocupada');
    }
    return super.record(operation, calledAt: calledAt, httpStatus: httpStatus);
  }
}

void main() {
  late AppDatabase db;
  late FakeTime time;
  late ApiBudget budget;

  setUp(() {
    db = createTestDatabase();
    time = FakeTime();
    budget = ApiBudget(log: db.apiCallLogDao);
  });
  tearDown(() => db.close());

  Future<int> acquireMany(int count) async {
    var granted = 0;
    for (var i = 0; i < count; i++) {
      if (await budget.tryAcquire('GetPokemonPage') != null) granted++;
    }
    return granted;
  }

  group('frontera de la ventana', () {
    test(
      'una llamada que cumple justo 60 min todavía cuenta; un segundo después '
      'ya no',
      () => time.run(() async {
        await acquireMany(90);

        time.advance(const Duration(minutes: 60));
        expect(await budget.used(), 90);
        expect(await budget.tryAcquire('A'), isNull);

        time.advance(const Duration(seconds: 1));
        expect(await budget.used(), 0);
        expect(await budget.tryAcquire('A'), isNotNull);
      }),
    );

    test(
      'con otro límite y otra ventana: 2 llamadas cada 10 min',
      () => time.run(() async {
        final small = ApiBudget(
          log: db.apiCallLogDao,
          limit: 2,
          window: const Duration(minutes: 10),
        );

        expect(await small.tryAcquire('A'), isNotNull);
        expect(await small.tryAcquire('A'), isNotNull);
        expect(await small.tryAcquire('A'), isNull);

        time.advance(const Duration(minutes: 10, seconds: 1));
        expect(await small.tryAcquire('A'), isNotNull);
      }),
    );
  });

  group('retención del registro', () {
    Future<void> seed(Duration age) => db.apiCallLogDao.record(
      'vieja',
      calledAt: time.now.subtract(age),
      httpStatus: 200,
    );

    test(
      'se purga lo anterior a 24 h; lo que cumple justo 24 h se conserva',
      () => time.run(() async {
        await seed(const Duration(hours: 24));
        await seed(const Duration(hours: 24, seconds: 1));
        await seed(const Duration(hours: 23));

        await budget.tryAcquire('nueva');

        // Quedan la de justo 24 h, la de 23 h y la nueva.
        expect(await rowCount(db, 'api_call_log'), 3);
        final operations = (await db.select(db.apiCallLogs).get()).map(
          (row) => row.operation,
        );
        expect(operations, containsAll(['vieja', 'nueva']));
      }),
    );

    test(
      'con otra retención se purga antes',
      () => time.run(() async {
        final short = ApiBudget(
          log: db.apiCallLogDao,
          retention: const Duration(hours: 1),
        );
        await seed(const Duration(hours: 2));
        await seed(const Duration(minutes: 30));

        await short.tryAcquire('nueva');

        expect(await rowCount(db, 'api_call_log'), 2);
      }),
    );
  });

  group('pausas', () {
    test(
      'pauseUntil bloquea hasta esa hora',
      () => time.run(() async {
        budget.pauseUntil(time.now.add(const Duration(minutes: 5)));

        expect(await budget.tryAcquire('A'), isNull);
        expect(await budget.timeUntilAvailable(), const Duration(minutes: 5));

        time.advance(const Duration(minutes: 5));
        expect(await budget.tryAcquire('A'), isNotNull);
      }),
    );

    test(
      'una pausa más corta no acorta la vigente y una más larga la alarga',
      () => time.run(() async {
        budget.pauseUntil(time.now.add(const Duration(minutes: 5)));

        budget.pauseUntil(time.now.add(const Duration(minutes: 1)));
        expect(await budget.timeUntilAvailable(), const Duration(minutes: 5));

        budget.pauseUntil(time.now.add(const Duration(minutes: 10)));
        expect(await budget.timeUntilAvailable(), const Duration(minutes: 10));
      }),
    );

    test(
      'una pausa que ya pasó no bloquea nada',
      () => time.run(() async {
        budget.pauseUntil(time.now.subtract(const Duration(minutes: 1)));

        expect(await budget.tryAcquire('A'), isNotNull);
        expect(await budget.timeUntilAvailable(), Duration.zero);
      }),
    );

    test(
      'con la pausa y la ventana agotada, la espera es la mayor de las dos',
      () => time.run(() async {
        await acquireMany(90);
        time.advance(const Duration(minutes: 20)); // la ventana se libera en 40

        budget.pauseUntil(time.now.add(const Duration(minutes: 50)));
        expect(await budget.timeUntilAvailable(), const Duration(minutes: 50));

        // Con una pausa más corta que la ventana, manda la ventana.
        final other = ApiBudget(log: db.apiCallLogDao)
          ..pauseUntil(time.now.add(const Duration(minutes: 10)));
        expect(await other.timeUntilAvailable(), const Duration(minutes: 40));
      }),
    );
  });

  group('guard', () {
    test(
      'bajo una pausa lanza BudgetExhaustedFailure con lo que queda y no '
      'llama',
      () => time.run(() async {
        await expectLater(
          budget.guard(
            'A',
            () async => throw const RateLimitFailure(
              '429',
              retryAfter: Duration(seconds: 120),
            ),
          ),
          throwsA(isA<RateLimitFailure>()),
        );
        time.advance(const Duration(seconds: 20));
        var called = false;

        await expectLater(
          budget.guard('B', () async => called = true),
          throwsA(
            isA<BudgetExhaustedFailure>()
                .having(
                  (f) => f.retryAfter,
                  'retryAfter',
                  const Duration(seconds: 100),
                )
                .having((f) => f.message, 'message', contains('100 s')),
          ),
        );

        expect(called, isFalse);
        // Solo quedó la llamada que dio el 429: la bloqueada no se registra.
        expect(await rowCount(db, 'api_call_log'), 1);
      }),
    );

    test(
      'un fallo del servicio sin estado HTTP lo guarda vacío',
      () => time.run(() async {
        await expectLater(
          budget.guard(
            'A',
            () async => throw const ServiceUnavailableFailure('ilegible'),
          ),
          throwsA(isA<ServiceUnavailableFailure>()),
        );

        expect(
          (await db.select(db.apiCallLogs).getSingle()).httpStatus,
          isNull,
        );
      }),
    );

    test(
      '100 llamadas a la vez: 90 salen y 10 se quedan sin cupo',
      () => time.run(() async {
        var calls = 0;
        final results = await Future.wait([
          for (var i = 0; i < 100; i++)
            budget
                .guard('GetPokemonPage', () async => ++calls)
                .then<Object>((value) => value, onError: (Object e) => e),
        ]);

        expect(calls, 90);
        expect(results.whereType<int>(), hasLength(90));
        expect(results.whereType<BudgetExhaustedFailure>(), hasLength(10));
        expect(await rowCount(db, 'api_call_log'), 90);
      }),
    );

    test(
      'una escritura del registro que falla no deja atascadas las siguientes',
      () => time.run(() async {
        final flaky = ApiBudget(log: _FlakyLog(db));

        await expectLater(flaky.tryAcquire('A'), throwsA(isA<StateError>()));

        expect(await flaky.tryAcquire('B'), isNotNull);
        expect(await flaky.used(), 1);
      }),
    );
  });

  group('sincronizar el catálogo completo', () {
    test(
      '1025 Pokémon cuestan 7 llamadas y dejan 83 de cupo',
      () => time.run(() async {
        final coordinator = SyncCoordinator(
          metadata: db.syncMetadataDao,
          backoff: BackoffPolicy(jitter: 0),
          log: (_) {},
        );
        addTearDown(coordinator.dispose);
        final remote = FakePokemonRemote(total: 1025);
        final sync = CatalogSync(
          remote: _Budgeted(remote, budget),
          local: CatalogLocalSource(db),
          coordinator: coordinator,
        );

        await coordinator.run<void>(CatalogSync.resourceKey, sync.execute);

        expect(remote.referenceCalls, 1);
        expect(remote.pageOffsets, [0, 200, 400, 600, 800, 1000]);
        expect(await db.catalogDao.countPokemon(), 1025);
        expect(await budget.used(), 7);
        // El cupo que queda alcanza para los health-checks y la integridad.
        expect(await acquireMany(90), 83);
      }),
    );
  });
}
