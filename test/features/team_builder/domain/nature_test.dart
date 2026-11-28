import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';

void main() {
  test(
    'hay 25 naturalezas: 5 neutras y 20 que suben una estadística y bajan otra',
    () {
      final neutral = Nature.values.where((n) => n.up == null);
      final active = Nature.values.where((n) => n.up != null);

      expect(Nature.values, hasLength(25));
      expect(neutral.map((n) => n.name), [
        'hardy',
        'docile',
        'serious',
        'bashful',
        'quirky',
      ]);
      expect(active, hasLength(20));
      for (final nature in active) {
        expect(nature.down, isNotNull, reason: nature.name);
        expect(nature.up, isNot(nature.down), reason: nature.name);
        expect(nature.up, isNot(BattleStat.hp), reason: nature.name);
        expect(nature.down, isNot(BattleStat.hp), reason: nature.name);
      }
    },
  );

  test('cada pareja (sube, baja) aparece una sola vez', () {
    final pairs = {
      for (final n in Nature.values.where((n) => n.up != null)) (n.up, n.down),
    };

    expect(pairs, hasLength(20));
  });

  test('algunas naturalezas conocidas', () {
    expect(Nature.adamant.up, BattleStat.attack);
    expect(Nature.adamant.down, BattleStat.spAttack);
    expect(Nature.timid.up, BattleStat.speed);
    expect(Nature.timid.down, BattleStat.attack);
    expect(Nature.careful.up, BattleStat.spDefense);
    expect(Nature.careful.down, BattleStat.spAttack);
  });

  test('displayName pone la inicial en mayúscula', () {
    expect(Nature.jolly.displayName, 'Jolly');
    expect(Nature.hardy.displayName, 'Hardy');
  });

  test(
    'fromName no distingue mayúsculas ni espacios y devuelve null si no existe',
    () {
      expect(Nature.fromName('Jolly'), Nature.jolly);
      expect(Nature.fromName('  ADAMANT '), Nature.adamant);
      expect(Nature.fromName('Tímida'), isNull);
      expect(Nature.fromName(''), isNull);
    },
  );
}
