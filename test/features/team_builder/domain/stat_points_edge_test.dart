// Casos límite del reparto de SP (RD-41): cada estadística por separado,
// reparto pasado de largo y regulaciones con otros topes.
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';

Regulation _regulation({int perStat = 32, int total = 66}) => Regulation(
  id: 'prueba',
  level: 50,
  teamSize: 6,
  moveSlots: 4,
  maxPointsPerStat: perStat,
  maxPointsTotal: total,
  clauses: const {},
  bringSingles: 3,
  bringDoubles: 4,
);

void main() {
  const standard = Regulation.standard;

  group('suma y restantes', () {
    test('un reparto pasado de largo deja restantes negativos', () {
      const points = StatPoints(hp: 32, attack: 32, speed: 32);

      expect(points.total, 96);
      expect(points.remaining(standard), -30);
    });

    test('11 SP en cada estadística suman justo el máximo', () {
      const points = StatPoints(
        hp: 11,
        attack: 11,
        defense: 11,
        spAttack: 11,
        spDefense: 11,
        speed: 11,
      );

      expect(points.total, 66);
      expect(points.remaining(standard), 0);
    });

    test('toString muestra las seis estadísticas en orden', () {
      const points = StatPoints(
        hp: 1,
        attack: 2,
        defense: 3,
        spAttack: 4,
        spDefense: 5,
        speed: 6,
      );

      expect(points.toString(), 'StatPoints(1/2/3/4/5/6)');
    });
  });

  group('withValue', () {
    for (final stat in BattleStat.values) {
      test('cambia solo ${stat.name}', () {
        const base = StatPoints(
          hp: 1,
          attack: 2,
          defense: 3,
          spAttack: 4,
          spDefense: 5,
          speed: 6,
        );

        final changed = base.withValue(stat, 20);

        for (final other in BattleStat.values) {
          expect(changed[other], other == stat ? 20 : base[other]);
        }
        // El reparto original no cambia.
        expect(base[stat], isNot(20));
      });
    }
  });

  group('cada estadística respeta los mismos topes', () {
    for (final stat in BattleStat.values) {
      test('${stat.name}: 32 se acepta, 33 queda en 32 y -1 en 0', () {
        expect(StatPoints.zero.withClamped(stat, 32, standard)[stat], 32);
        expect(StatPoints.zero.withClamped(stat, 33, standard)[stat], 32);
        expect(StatPoints.zero.withClamped(stat, -1, standard)[stat], 0);
        expect(StatPoints.zero.maxFor(stat, standard), 32);
      });

      test('${stat.name}: con 66 repartidos en otras no admite ninguno', () {
        final others = BattleStat.values.where((s) => s != stat).toList();
        var points = StatPoints.zero;
        for (final (index, other) in others.indexed) {
          // 32 + 32 + 2 entre las otras estadísticas.
          points = points.withValue(other, [32, 32, 2, 0, 0][index]);
        }
        expect(points.total, 66);

        expect(points.maxFor(stat, standard), 0);
        expect(points.withClamped(stat, 5, standard)[stat], 0);
      });
    }

    test('con 11 en cada una, cada estadística solo conserva sus 11', () {
      const points = StatPoints(
        hp: 11,
        attack: 11,
        defense: 11,
        spAttack: 11,
        spDefense: 11,
        speed: 11,
      );

      for (final stat in BattleStat.values) {
        expect(points.maxFor(stat, standard), 11, reason: stat.name);
        expect(points.withClamped(stat, 12, standard)[stat], 11);
      }
    });
  });

  group('con otra regulación', () {
    test('si el tope por estadística es menor, manda ese', () {
      final regulation = _regulation(perStat: 10, total: 100);

      expect(StatPoints.zero.maxFor(BattleStat.hp, regulation), 10);
      expect(StatPoints.zero.withClamped(BattleStat.hp, 50, regulation).hp, 10);
    });

    test(
      'si el total es menor que el tope por estadística, manda el total',
      () {
        final regulation = _regulation(perStat: 40, total: 30);

        expect(StatPoints.zero.maxFor(BattleStat.hp, regulation), 30);
        expect(
          StatPoints.zero.withClamped(BattleStat.attack, 35, regulation).attack,
          30,
        );
        const points = StatPoints(hp: 20);
        expect(points.maxFor(BattleStat.attack, regulation), 10);
        expect(points.remaining(regulation), 10);
      },
    );

    test('con un total de 0 no se puede repartir nada', () {
      final regulation = _regulation(total: 0);

      for (final stat in BattleStat.values) {
        expect(StatPoints.zero.maxFor(stat, regulation), 0);
      }
    });
  });
}
