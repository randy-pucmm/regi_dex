import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';
import 'package:regi_dex/ui/tokens/regi_sprites.dart';

void main() {
  test('cada Regi apunta al sprite de su número nacional', () {
    const ids = {
      RegiVariant.regirock: 377,
      RegiVariant.regice: 378,
      RegiVariant.registeel: 379,
      RegiVariant.regigigas: 486,
      RegiVariant.regieleki: 894,
      RegiVariant.regidrago: 895,
    };

    for (final entry in ids.entries) {
      expect(
        RegiSprites.urlOf(entry.key),
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/${entry.value}.png',
        reason: entry.key.displayName,
      );
    }
  });

  test('all trae las seis, distintas y en el orden de los temas', () {
    expect(RegiSprites.all, hasLength(RegiVariant.values.length));
    expect(RegiSprites.all.toSet(), hasLength(RegiVariant.values.length));
    expect(RegiSprites.all, [
      for (final variant in RegiVariant.values) RegiSprites.urlOf(variant),
    ]);
  });
}
