// Casos límite de IntegrityChecker (RD-41): el detalle y los datos del usuario
// sobreviven a una restauración, el presupuesto agotado o un 429, la reserva del
// presupuesto, la transacción que se revierte y las llamadas concurrentes.
import 'package:clock/clock.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/api_budget.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/catalog_local_source.dart';
import 'package:regi_dex/features/pokemon/data/integrity_checker.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_detail_mapper.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_mapper.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../helpers/budgeted_remote.dart';
import 'catalog_test_data.dart';
import 'fake_pokemon_remote.dart';

final _syncedAt = DateTime(2026, 11, 26, 9);

/// Remoto que falla con el error elegido en `fetchByIds`.
class _Throwing extends FakePokemonRemote {
  Object? error;

  @override
  Future<Map<String, dynamic>> fetchByIds(List<int> ids) async {
    final failure = error;
    if (failure != null) throw failure;
    return super.fetchByIds(ids);
  }
}

void main() {
  late AppDatabase db;
  late CatalogLocalSource local;
  late _Throwing remote;
  late ApiBudget budget;
  late List<String> logs;

  IntegrityChecker build({
    int batchSize = 200,
    int reserve = 10,
    bool budgeted = false,
  }) => IntegrityChecker(
    remote: budgeted ? BudgetedRemote(remote, budget) : remote,
    local: local,
    metadata: db.syncMetadataDao,
    budget: budget,
    isOnline: () => true,
    batchSize: batchSize,
    reserve: reserve,
    offload: <R>(computation) async => computation(),
    log: logs.add,
  );

  Future<void> seed(int count) => local.savePokemon(
    mapPokemonPage({
      'pokemon': [for (var id = 1; id <= count; id++) syntheticPokemon(id)],
    }, _syncedAt),
  );

  Future<String> nameOf(int id) async =>
      (await db.catalogDao.getPokemon(id))!.name;

  Future<void> rename(int id, String name) => (db.update(
    db.pokemons,
  )..where((p) => p.id.equals(id))).write(PokemonsCompanion(name: Value(name)));

  Future<SyncMetadataRow?> entry() =>
      db.syncMetadataDao.getEntry(IntegrityChecker.resourceKey);

  Future<void> useCalls(int count) async {
    for (var i = 0; i < count; i++) {
      await db.apiCallLogDao.record('x', calledAt: clock.now());
    }
  }

  setUp(() async {
    logs = [];
    db = createTestDatabase();
    local = CatalogLocalSource(db);
    remote = _Throwing();
    budget = ApiBudget(log: db.apiCallLogDao);
    await local.saveReference(mapReferenceData(syntheticReference()));
  });
  tearDown(() => db.close());

  group('lo que sobrevive a una restauración', () {
    test(
      'los movimientos, formas y evoluciones ya descargados no se tocan',
      () async {
        await seed(2);
        for (final id in [1, 2]) {
          await local.saveDetail(
            mapPokemonDetail(syntheticDetail(id), _syncedAt),
          );
        }
        final before = await catalogCounts(db);
        // El detalle de verdad está guardado: sin esto la prueba no probaría nada.
        expect(before['pokemon_move'], greaterThan(0));
        expect(before['pokemon_form'], greaterThan(0));
        expect(before['evolution'], greaterThan(0));
        await rename(1, 'hackeado');

        final report = await build().verify();

        expect(report.restored, [1]);
        expect(await nameOf(1), 'pokemon-1');
        expect(await catalogCounts(db), before);
      },
    );

    test('favoritos, preferencias, trivia, logros y equipos quedan '
        'intactos (OF-21, PA-16)', () async {
      await seed(5);
      await db
          .into(db.favorites)
          .insert(
            FavoritesCompanion.insert(
              pokemonId: const Value(3),
              createdAt: _syncedAt,
            ),
          );
      await db.preferenceDao.setValue('catalog_query', '{"x":1}');
      final game = await db
          .into(db.triviaResults)
          .insert(
            TriviaResultsCompanion.insert(
              score: 900,
              correctAnswers: 9,
              totalQuestions: 10,
              durationMs: 60000,
              locale: 'es',
              playedAt: _syncedAt,
            ),
          );
      await db
          .into(db.triviaAnswers)
          .insert(
            TriviaAnswersCompanion.insert(
              triviaResultId: game,
              pokemonId: 3,
              correct: true,
              timeMs: 4000,
            ),
          );
      await db.triviaDao.unlock(['firstGame'], _syncedAt);
      final team = await db
          .into(db.teams)
          .insert(
            TeamsCompanion.insert(
              name: 'Mi equipo',
              format: 'Singles',
              regulation: 'm-a',
              updatedAt: _syncedAt,
            ),
          );
      await db
          .into(db.teamMembers)
          .insert(
            TeamMembersCompanion.insert(
              teamId: team,
              slot: 1,
              showdownId: 'garchomp',
              nature: 'jolly',
            ),
          );
      await rename(3, 'hackeado');

      final report = await build().verify();

      expect(report.restored, [3]);
      expect(await nameOf(3), 'pokemon-3');
      expect(await rowCount(db, 'favorite'), 1);
      expect(await db.preferenceDao.getValue('catalog_query'), '{"x":1}');
      expect(await rowCount(db, 'trivia_result'), 1);
      expect(await rowCount(db, 'trivia_answer'), 1);
      expect(await db.triviaDao.unlockedCodes(), {'firstGame'});
      expect(await rowCount(db, 'team'), 1);
      expect(await rowCount(db, 'team_member'), 1);
    });
  });

  group('otros campos alterados', () {
    test('la altura, el peso y una habilidad oculta se restauran', () async {
      await seed(4);
      await (db.update(db.pokemons)..where((p) => p.id.equals(1))).write(
        const PokemonsCompanion(height: Value(999)),
      );
      await (db.update(db.pokemons)..where((p) => p.id.equals(2))).write(
        const PokemonsCompanion(weight: Value(999)),
      );
      await (db.update(db.pokemonAbilities)
            ..where((a) => a.pokemonId.equals(3)))
          .write(const PokemonAbilitiesCompanion(isHidden: Value(true)));

      final report = await build().verify();

      expect(report.restored, unorderedEquals([1, 2, 3]));
      expect((await db.catalogDao.getPokemon(1))!.height, 1);
      expect((await db.catalogDao.getPokemon(2))!.weight, 20);
      final abilities = await (db.select(
        db.pokemonAbilities,
      )..where((a) => a.pokemonId.equals(3))).get();
      expect(abilities.single.isHidden, isFalse);
    });

    test('si el remoto devuelve menos Pokémon de los pedidos, no borra ni '
        'falla', () async {
      await seed(4);
      await rename(2, 'hackeado');
      await rename(4, 'hackeado-4');
      // El remoto «pierde» el Pokémon 4.
      remote.tamperByIds = (page) => (page['pokemon'] as List).removeWhere(
        (pokemon) => (pokemon as Map<String, dynamic>)['id'] == 4,
      );

      final report = await build().verify();

      expect(report.isSuccess, isTrue);
      expect(report.restored, [2]);
      expect(await nameOf(4), 'hackeado-4');
      expect(await db.catalogDao.countPokemon(), 4);
    });
  });

  group('presupuesto', () {
    test('cada verificación gasta exactamente una llamada '
        'GetPokemonsByIds', () async {
      await seed(5);
      final checker = build(budgeted: true);

      await checker.verify();
      expect(await budget.used(), 1);
      await checker.verify();
      expect(await budget.used(), 2);

      final rows = await db.select(db.apiCallLogs).get();
      expect(rows.map((r) => r.operation), everyElement('GetPokemonsByIds'));
      expect(rows.map((r) => r.httpStatus), everyElement(200));
    });

    test('con el presupuesto agotado devuelve el error y no cambia la '
        'base', () async {
      await seed(3);
      await rename(2, 'hackeado');
      budget = ApiBudget(log: db.apiCallLogDao, limit: 1);
      await useCalls(1);

      final report = await build(budgeted: true).verify();

      expect(report.error, isA<BudgetExhaustedFailure>());
      expect(await nameOf(2), 'hackeado');
      expect(remote.idBatches, isEmpty);
      final row = await entry();
      expect(row?.status, SyncMetadataStatus.failed);
      expect(row?.lastError, contains('BudgetExhaustedFailure'));
    });

    test('un 429 pausa el presupuesto y la siguiente verificación ni '
        'llama', () async {
      await seed(3);
      await rename(2, 'hackeado');
      remote.error = const RateLimitFailure(
        '429',
        retryAfter: Duration(minutes: 2),
      );
      final checker = build(budgeted: true);

      final first = await checker.verify();
      expect(first.error, isA<RateLimitFailure>());
      expect((await entry())?.status, SyncMetadataStatus.failed);
      expect((await db.select(db.apiCallLogs).getSingle()).httpStatus, 429);

      remote.error = null;
      final second = await checker.verify();

      expect(second.error, isA<BudgetExhaustedFailure>());
      expect(remote.idBatches, isEmpty);
      expect(await nameOf(2), 'hackeado');
    });

    test('con la reserva de 10 el recorrido corre con 1 llamada gastada y se '
        'omite con 2', () async {
      await seed(5);
      budget = ApiBudget(log: db.apiCallLogDao, limit: 12);

      await useCalls(1);
      await build().verify();
      expect(remote.idBatches, hasLength(1));

      await useCalls(1);
      final report = await build().verify();
      expect(report.skipped, isTrue);
      expect(remote.idBatches, hasLength(1));
    });

    test('sin reserva el recorrido corre hasta agotar el cupo', () async {
      await seed(5);
      budget = ApiBudget(log: db.apiCallLogDao, limit: 12);

      await useCalls(11);
      await build(reserve: 0).verify();
      expect(remote.idBatches, hasLength(1));

      await useCalls(1);
      final report = await build(reserve: 0).verify();
      expect(report.skipped, isTrue);
      expect(remote.idBatches, hasLength(1));
    });
  });

  group('transacción', () {
    test('si la restauración falla a medias, no queda nada a medias', () async {
      await seed(3);
      await rename(1, 'hackeado-1');
      await rename(2, 'hackeado-2');
      // El remoto manda un tipo que no existe para el segundo: rompe la FK.
      remote.tamperByIds = (page) {
        final second = (page['pokemon'] as List)[1] as Map<String, dynamic>;
        ((second['pokemontypes'] as List).first
                as Map<String, dynamic>)['type_id'] =
            999;
      };

      final report = await build().verify();

      expect(report.error, isNotNull);
      // El primero tampoco se restauró: todo o nada.
      expect(await nameOf(1), 'hackeado-1');
      expect(await nameOf(2), 'hackeado-2');
      final row = await entry();
      expect(row?.status, SyncMetadataStatus.failed);
      expect(row?.cursorOffset, 0);
    });
  });

  group('verifyPokemon', () {
    test('dos solicitudes del mismo Pokémon comparten una llamada', () async {
      await seed(3);
      final checker = build();

      final results = await Future.wait([
        checker.verifyPokemon(1),
        checker.verifyPokemon(1),
      ]);

      expect(remote.idBatches, [
        [1],
      ]);
      expect(identical(results[0], results[1]), isTrue);
    });

    test('Pokémon distintos a la vez hacen una llamada cada uno', () async {
      await seed(3);
      final checker = build();

      await Future.wait([checker.verifyPokemon(1), checker.verifyPokemon(2)]);

      expect(remote.idBatches, hasLength(2));
      expect(remote.idBatches.expand((ids) => ids), unorderedEquals([1, 2]));
    });

    test('un fallo no cuenta como visto: al reintentar sí compara', () async {
      await seed(3);
      final checker = build();
      remote.error = const NetworkFailure();

      final failed = await checker.verifyPokemon(3);
      expect(failed.error, isA<NetworkFailure>());

      remote.error = null;
      final retried = await checker.verifyPokemon(3);

      expect(retried.checked, 1);
      expect(remote.idBatches, [
        [3],
      ]);
    });
  });

  group('en el registro', () {
    test('una verificación omitida no escribe en la consola', () async {
      await build().verify(); // catálogo vacío

      expect(logs, isEmpty);
    });
  });
}
