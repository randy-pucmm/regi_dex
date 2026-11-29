import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/images/static_sprites.dart';

void main() {
  group('itemSlug', () {
    const cases = {
      'Life Orb': 'life-orb',
      'Focus Sash': 'focus-sash',
      "King's Rock": 'kings-rock',
      'King’s Rock': 'kings-rock',
      'Poké Ball': 'poke-ball',
      'Charizardite X': 'charizardite-x',
      'Normal Gem': 'normal-gem',
      'Sitrus Berry': 'sitrus-berry',
      'Mr. Mime Plate': 'mr-mime-plate',
      '  Choice   Scarf  ': 'choice-scarf',
      'Rocky Helmet': 'rocky-helmet',
      'leftovers': 'leftovers',
      'X-Attack': 'x-attack',
      'Never-Melt Ice': 'never-melt-ice',
    };

    cases.forEach((name, slug) {
      test('«$name» es $slug', () => expect(itemSlug(name), slug));
    });

    test('sin letras ni números queda vacío', () {
      expect(itemSlug(''), '');
      expect(itemSlug('   '), '');
      expect(itemSlug("--'.--"), '');
    });
  });

  group('URL de sprites', () {
    test('el objeto va bajo items/ con su nombre de PokéAPI', () {
      expect(
        itemSpriteUrl('Life Orb'),
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/items/life-orb.png',
      );
    });

    test('un nombre vacío no tiene URL', () {
      expect(itemSpriteUrl(''), isNull);
      expect(itemSpriteUrl('  '), isNull);
    });

    test('el Pokémon va bajo pokemon/ con su número', () {
      expect(
        pokemonSpriteUrl(377),
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/377.png',
      );
    });
  });
}
