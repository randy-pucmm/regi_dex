import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';

void main() {
  const regulation = Regulation.standard;

  test('suma el total y calcula los SP restantes', () {
    const points = StatPoints(hp: 2, attack: 32, speed: 32);

    expect(points.total, 66);
    expect(points.remaining(regulation), 0);
    expect(StatPoints.zero.remaining(regulation), 66);
  });

  test('el índice devuelve los SP de cada estadística', () {
    const points = StatPoints(
      hp: 1,
      attack: 2,
      defense: 3,
      spAttack: 4,
      spDefense: 5,
      speed: 6,
    );

    expect(
      [for (final stat in BattleStat.values) points[stat]],
      [1, 2, 3, 4, 5, 6],
    );
  });

  test('withValue cambia una sola estadística y no limita', () {
    const points = StatPoints(attack: 10);

    final changed = points.withValue(BattleStat.speed, 99);

    expect(changed.speed, 99);
    expect(changed.attack, 10);
  });

  group('maxFor', () {
    test('es el tope por estadística si el total deja margen', () {
      expect(StatPoints.zero.maxFor(BattleStat.attack, regulation), 32);
    });

    test('es lo que deja libre el total cuando es menor', () {
      const points = StatPoints(hp: 32, attack: 30);

      // Quedan 4 SP; la velocidad puede llegar a 4.
      expect(points.maxFor(BattleStat.speed, regulation), 4);
    });

    test('cuenta los SP que ya tiene la propia estadística', () {
      const points = StatPoints(hp: 32, attack: 30, speed: 4);

      expect(points.maxFor(BattleStat.speed, regulation), 4);
      expect(points.maxFor(BattleStat.attack, regulation), 30);
    });

    test('con el total agotado deja 0 a las demás estadísticas', () {
      const points = StatPoints(hp: 32, attack: 32, speed: 2);

      expect(points.maxFor(BattleStat.defense, regulation), 0);
    });

    test('nunca es negativo aunque el reparto se haya pasado', () {
      const points = StatPoints(hp: 32, attack: 32, speed: 32);

      expect(points.maxFor(BattleStat.defense, regulation), 0);
    });
  });

  group('withClamped (bloqueo de excesos)', () {
    test('33 SP en una estadística se queda en 32', () {
      final points = StatPoints.zero.withClamped(
        BattleStat.attack,
        33,
        regulation,
      );

      expect(points.attack, 32);
    });

    test('no pasa de 66 en total', () {
      var points = const StatPoints(hp: 32, attack: 32);

      points = points.withClamped(BattleStat.speed, 32, regulation);

      expect(points.speed, 2);
      expect(points.total, 66);
    });

    test('un valor negativo se queda en 0', () {
      final points = const StatPoints(attack: 5)
          .withClamped(BattleStat.attack, -3, regulation);

      expect(points.attack, 0);
    });

    test('un valor dentro del margen se respeta', () {
      final points = StatPoints.zero.withClamped(BattleStat.hp, 17, regulation);

      expect(points.hp, 17);
    });
  });

  test('dos repartos iguales son iguales', () {
    expect(
      const StatPoints(hp: 2, speed: 3),
      const StatPoints(hp: 2, speed: 3),
    );
    expect(const StatPoints(hp: 2).hashCode, const StatPoints(hp: 2).hashCode);
    expect(const StatPoints(hp: 2) == const StatPoints(hp: 3), isFalse);
  });
}
