import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';

import 'database_test_helpers.dart';

ChampionsPokemonsCompanion _pokemon(String id, {int? pokeapiId}) =>
    ChampionsPokemonsCompanion.insert(
      showdownId: id,
      name: id,
      showdownName: id,
      types: 'normal',
      abilities: 'x',
      hp: 1,
      attack: 1,
      defense: 1,
      spAttack: 1,
      spDefense: 1,
      speed: 1,
      spriteUrl: 'https://img.test/$id.png',
      pokeapiPokemonId: Value(pokeapiId),
    );

ChampionsLearnableMovesCompanion _move(String id, String move, {int? moveId}) =>
    ChampionsLearnableMovesCompanion.insert(
      showdownId: id,
      moveName: move,
      pokeapiMoveId: Value(moveId),
    );

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('pokemonWithoutPokeapiId devuelve solo los que no tienen id', () async {
    await db.batch((b) {
      b.insertAll(db.championsPokemons, [
        _pokemon('garchomp', pokeapiId: 445),
        _pokemon('rotom-wash'),
        _pokemon('floette-eternal'),
      ]);
    });

    final pending = await db.championsDao.pokemonWithoutPokeapiId();

    expect([for (final p in pending) p.showdownId]..sort(), [
      'floette-eternal',
      'rotom-wash',
    ]);
  });

  test(
    'moveNamesWithoutPokeapiId no repite nombres ni trae los resueltos',
    () async {
      await db.batch((b) {
        b.insertAll(db.championsLearnableMoves, [
          _move('garchomp', 'Earthquake', moveId: 89),
          _move('garchomp', 'Dragon Claw'),
          _move('gible', 'Dragon Claw'),
          _move('gible', 'Sand Attack'),
          _move('gabite', 'Earthquake', moveId: 89),
        ]);
      });

      final pending = await db.championsDao.moveNamesWithoutPokeapiId();

      expect(pending, {'Dragon Claw', 'Sand Attack'});
    },
  );

  test('sin pendientes devuelve vacío', () async {
    await db.batch((b) {
      b.insertAll(db.championsPokemons, [_pokemon('garchomp', pokeapiId: 445)]);
      b.insertAll(db.championsLearnableMoves, [
        _move('garchomp', 'Earthquake', moveId: 89),
      ]);
    });

    expect(await db.championsDao.pokemonWithoutPokeapiId(), isEmpty);
    expect(await db.championsDao.moveNamesWithoutPokeapiId(), isEmpty);
  });
}
