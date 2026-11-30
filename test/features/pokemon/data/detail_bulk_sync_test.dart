import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/pokemon/data/catalog_local_source.dart';
import 'package:regi_dex/features/pokemon/data/detail_bulk_sync.dart';
import 'package:regi_dex/features/pokemon/data/detail_sync.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_mapper.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../core/sync/fake_time.dart';
import 'catalog_test_data.dart';
import 'fake_pokemon_remote.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeTime time;
  late SyncCoordinator coordinator;
  late FakePokemonRemote remote;
  late CatalogLocalSource local;

  setUp(() async {
    db = createTestDatabase();
    time = FakeTime();
    coordinator = SyncCoordinator(
      metadata: db.syncMetadataDao,
      backoff: BackoffPolicy(jitter: 0),
    );
    remote = FakePokemonRemote();
    local = CatalogLocalSource(db);
    await local.saveReference(mapReferenceData(syntheticReference()));
    // Catálogo ligero de 60 Pokémon, sin detalle.
    await local.savePokemon(
      mapPokemonPage(syntheticPage(offset: 0, limit: 60, total: 60), time.now),
    );
  });
  tearDown(() async {
    coordinator.dispose();
    await db.close();
  });

  DetailBulkSync bulk({int batchSize = 25, bool Function()? canContinue}) =>
      DetailBulkSync(
        remote: remote,
        local: local,
        coordinator: coordinator,
        batchSize: batchSize,
        canContinue: canContinue,
        offload: <R>(computation) async => computation(),
      );

  Future<DetailBulkResult> run(DetailBulkSync sync) =>
      time.run(() => sync.run());

  test('baja el detalle en lotes de una llamada y los guarda', () async {
    final result = await run(bulk());

    expect(remote.detailBatches.map((b) => b.length), [25, 25, 10]);
    expect(remote.detailBatches.first.first, 1);
    expect(result.downloaded, 60);
    expect(result.pending, 0);
    expect(result.waitFor, isNull);
    final pokemon = (await db.catalogDao.getPokemon(7))!;
    expect(pokemon.detailSyncedAt, time.now);
    expect((await catalogCounts(db))['pokemon_move'], 60 * 2);
  });

  test('los favoritos van primero', () async {
    await db.favoriteDao.addFavorite(50);
    await db.favoriteDao.addFavorite(33);

    await run(bulk(batchSize: 10));

    expect(remote.detailBatches.first.take(2).toSet(), {50, 33});
    expect(remote.detailBatches.first.skip(2).first, 1);
  });

  test('no repite lo que ya está vigente', () async {
    await run(bulk());
    remote.detailBatches.clear();

    final result = await run(bulk());

    expect(remote.detailBatches, isEmpty);
    expect(result.downloaded, 0);
    expect(result.pending, 0);
  });

  test('salta el Pokémon que el usuario ya abrió en primer plano', () async {
    final detail = DetailSync(
      remote: remote,
      local: local,
      coordinator: coordinator,
    );
    await time.run(() => detail.sync(3));

    await run(bulk());

    expect(remote.detailBatches.expand((b) => b), isNot(contains(3)));
    expect(remote.detailIds, [3]);
  });

  test('un detalle de hace 3 días o más se vuelve a pedir', () async {
    await run(bulk());
    remote.detailBatches.clear();
    time.advance(DetailSync.detailMaxAge + const Duration(minutes: 1));

    await run(bulk());

    expect(remote.detailBatches.expand((b) => b), hasLength(60));
  });

  test(
    'al agotarse el cupo de fondo para sin fallar y dice cuánto esperar',
    () async {
      remote.batchFailure = const BudgetExhaustedFailure(
        'cupo',
        retryAfter: Duration(minutes: 25),
      );

      final result = await run(bulk());

      expect(result.waitFor, const Duration(minutes: 25));
      expect(result.pending, 60);
      final entry = await db.syncMetadataDao.getEntry(
        DetailBulkSync.resourceKey,
      );
      expect(entry!.status, SyncMetadataStatus.completed);
    },
  );

  test('tras un timeout baja el tamaño del lote a la mitad', () async {
    remote.batchFailure = const TimeoutFailure();
    remote.batchFailureOnce = true;

    await run(bulk(batchSize: 20));

    expect(remote.detailBatches.take(2).map((b) => b.length), [20, 10]);
  });

  test(
    'un fallo de red se propaga, queda registrado y conserva lo guardado',
    () async {
      await run(bulk());
      time.advance(DetailSync.detailMaxAge + const Duration(minutes: 1));
      remote.detailBatches.clear();
      remote.batchFailure = const NetworkFailure();

      await expectLater(run(bulk()), throwsA(isA<NetworkFailure>()));

      expect(remote.detailBatches, hasLength(1));
      final entry = await db.syncMetadataDao.getEntry(
        DetailBulkSync.resourceKey,
      );
      expect(entry!.status, SyncMetadataStatus.failed);
      expect(entry.attempts, 1);
      expect((await db.catalogDao.getPokemon(1))!.detailSyncedAt, isNotNull);
    },
  );

  test('un id que la API no devuelve no provoca un bucle', () async {
    remote.omitFromBatch.add(5);

    final result = await run(bulk(batchSize: 60));

    expect(remote.detailBatches, hasLength(1));
    expect(result.downloaded, 59);
    expect(result.pending, 1);
  });

  test('si canContinue dice que no, no descarga nada', () async {
    final result = await run(bulk(canContinue: () => false));

    expect(remote.detailBatches, isEmpty);
    expect(result.pending, 60);
  });

  test('canContinue puede cortar entre lotes', () async {
    var allowed = true;
    final sync = bulk(
      batchSize: 20,
      canContinue: () {
        final value = allowed;
        allowed = false; // solo deja pasar el primer lote
        return value;
      },
    );

    final result = await run(sync);

    expect(remote.detailBatches, hasLength(1));
    expect(result.downloaded, 20);
    expect(result.pending, 40);
  });

  test('una respuesta sin ningún Pokémon falla y no guarda nada', () async {
    remote.omitFromBatch.addAll(List.generate(60, (i) => i + 1));

    await expectLater(run(bulk()), throwsA(isA<ValidationFailure>()));

    expect((await catalogCounts(db))['pokemon_move'], 0);
  });
}
