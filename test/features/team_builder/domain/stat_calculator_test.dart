import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_calculator.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';

/// Garchomp tal como lo publica Champions: nivel 50, 0 SP, naturaleza neutra.
const _garchomp = ChampionsStats(
  hp: 183,
  attack: 150,
  defense: 115,
  spAttack: 100,
  spDefense: 105,
  speed: 122,
);

void main() {
  test('sin SP y con naturaleza neutra devuelve las estadísticas base', () {
    expect(finalStats(_garchomp, StatPoints.zero, Nature.hardy), _garchomp);
  });

  test('cada SP suma un punto, también a los PS', () {
    final stats = finalStats(
      _garchomp,
      const StatPoints(hp: 2, attack: 32, speed: 32),
      Nature.serious,
    );

    expect(stats.hp, 185);
    expect(stats.attack, 182);
    expect(stats.defense, 115);
    expect(stats.speed, 154);
  });

  test('una naturaleza sube un 10 % y baja otro 10 %, redondeando hacia abajo', () {
    final stats = finalStats(
      _garchomp,
      const StatPoints(hp: 2, attack: 32, speed: 32),
      Nature.adamant,
    );

    // Ataque: (150 + 32) × 1,1 = 200,2 → 200. Ataque especial: 100 × 0,9 = 90.
    expect(stats.attack, 200);
    expect(stats.spAttack, 90);
    expect(stats.speed, 154);
    expect(stats.hp, 185);
  });

  test('Jolly sube la velocidad y baja el ataque especial', () {
    final stats = finalStats(
      _garchomp,
      const StatPoints(speed: 32),
      Nature.jolly,
    );

    expect(stats.speed, 169); // (122 + 32) × 1,1 = 169,4
    expect(stats.spAttack, 90);
  });

  test('al bajar con decimales se redondea hacia abajo', () {
    final stats = finalStats(_garchomp, StatPoints.zero, Nature.naughty);

    expect(stats.spDefense, 94); // 105 × 0,9 = 94,5
    expect(stats.attack, 165); // 150 × 1,1 = 165
  });

  test('la naturaleza nunca toca los PS', () {
    for (final nature in Nature.values) {
      expect(finalStats(_garchomp, StatPoints.zero, nature).hp, 183);
    }
  });

  test('una naturaleza neutra no cambia nada con ningún reparto', () {
    const points = StatPoints(
      hp: 10,
      attack: 11,
      defense: 12,
      spAttack: 13,
      spDefense: 10,
      speed: 10,
    );

    final stats = finalStats(_garchomp, points, Nature.quirky);

    expect(stats.hp, 193);
    expect(stats.attack, 161);
    expect(stats.defense, 127);
    expect(stats.spAttack, 113);
    expect(stats.spDefense, 115);
    expect(stats.speed, 132);
  });
}
