import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/pokemon/data/content_hash.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_mapper.dart';

import 'catalog_test_data.dart';

typedef _Types = List<({int slot, int typeId})>;
typedef _Abilities = List<({int slot, int abilityId, bool isHidden})>;
typedef _Stats = List<({int statId, int baseStat})>;

String _hash({
  String name = 'bulbasaur',
  int height = 7,
  int weight = 69,
  _Types? types,
  _Abilities? abilities,
  _Stats? stats,
}) => computeContentHash(
  name: name,
  height: height,
  weight: weight,
  types: types ?? [(slot: 1, typeId: 12), (slot: 2, typeId: 4)],
  abilities:
      abilities ??
      [
        (slot: 1, abilityId: 65, isHidden: false),
        (slot: 3, abilityId: 34, isHidden: true),
      ],
  stats: stats ?? [(statId: 1, baseStat: 45), (statId: 2, baseStat: 49)],
);

void main() {
  test('es un SHA-1 hexadecimal de 40 caracteres y estable', () {
    final hash = _hash();

    expect(hash, matches(RegExp(r'^[0-9a-f]{40}$')));
    expect(_hash(), hash);
  });

  test('no depende del orden de tipos, habilidades ni stats', () {
    final reordered = _hash(
      types: [(slot: 2, typeId: 4), (slot: 1, typeId: 12)],
      abilities: [
        (slot: 3, abilityId: 34, isHidden: true),
        (slot: 1, abilityId: 65, isHidden: false),
      ],
      stats: [(statId: 2, baseStat: 49), (statId: 1, baseStat: 45)],
    );

    expect(reordered, _hash());
  });

  group('cambia si cambia un campo canónico', () {
    final base = _hash();

    test('nombre', () => expect(_hash(name: 'ivysaur'), isNot(base)));
    test('altura', () => expect(_hash(height: 8), isNot(base)));
    test('peso', () => expect(_hash(weight: 70), isNot(base)));
    test(
      'tipo',
      () => expect(
        _hash(types: [(slot: 1, typeId: 12), (slot: 2, typeId: 5)]),
        isNot(base),
      ),
    );
    test(
      'habilidad oculta',
      () => expect(
        _hash(
          abilities: [
            (slot: 1, abilityId: 65, isHidden: false),
            (slot: 3, abilityId: 34, isHidden: false),
          ],
        ),
        isNot(base),
      ),
    );
    test(
      'stat base',
      () => expect(
        _hash(stats: [(statId: 1, baseStat: 46), (statId: 2, baseStat: 49)]),
        isNot(base),
      ),
    );
  });

  group('formato canónico fijado', () {
    // Si el formato cambiara en una actualización, todos los hashes guardados
    // dejarían de coincidir y la verificación marcaría el catálogo entero.
    test('nombre|altura|peso|tipos|habilidades|stats da este SHA-1', () {
      // bulbasaur|7|69|1:12,2:4|1:65:0,3:34:1|1:45,2:49
      expect(_hash(), '54b368b0aa5d8992b51117506ed53beb6b7c15ef');
    });

    test('con las listas vacías el separador sigue ahí', () {
      final hash = computeContentHash(
        name: 'x',
        height: 0,
        weight: 0,
        types: const [],
        abilities: const [],
        stats: const [],
      );

      // x|0|0|||
      expect(hash, '06616fc3be5ec016d56b69d621636f31e38c2ca1');
    });

    test('el mapeo de la respuesta de PokéAPI produce el mismo hash', () {
      final record = mapPokemonPage({
        'pokemon': [syntheticPokemon(1)],
      }, DateTime(2026, 11, 26)).single;

      // pokemon-1|1|10|1:2|1:2:0|1:41,2:42,3:43,4:44,5:45,6:46
      expect(
        record.pokemon.contentHash.value,
        'dcc65d7ffdae18d1cf6b24f0163a31b396d3e232',
      );
    });

    test('las URLs de sprite y artwork no cuentan', () {
      final other = syntheticPokemon(1)
        ..['pokemonsprites'] = [
          {
            'front': 'https://otro.test/1.png',
            'artwork': 'https://otro.test/a.png',
          },
        ];

      final a = mapPokemonPage({
        'pokemon': [syntheticPokemon(1)],
      }, DateTime(2026, 11, 26)).single;
      final b = mapPokemonPage({
        'pokemon': [other],
      }, DateTime(2026, 11, 26)).single;

      expect(b.pokemon.contentHash.value, a.pokemon.contentHash.value);
    });
  });
}
