import 'battle_stat.dart';
import 'regulation.dart';

/// Reparto de Stat Points entre las seis estadísticas de un miembro. Los
/// valores no se limitan aquí: el validador señala los fuera de rango y
/// [withClamped] sirve para que la interfaz nunca los produzca (RF-TB-04).
class StatPoints {
  const StatPoints({
    this.hp = 0,
    this.attack = 0,
    this.defense = 0,
    this.spAttack = 0,
    this.spDefense = 0,
    this.speed = 0,
  });

  /// Sin ningún SP repartido.
  static const zero = StatPoints();

  final int hp;
  final int attack;
  final int defense;
  final int spAttack;
  final int spDefense;
  final int speed;

  /// SP asignados a [stat].
  int operator [](BattleStat stat) => switch (stat) {
    BattleStat.hp => hp,
    BattleStat.attack => attack,
    BattleStat.defense => defense,
    BattleStat.spAttack => spAttack,
    BattleStat.spDefense => spDefense,
    BattleStat.speed => speed,
  };

  /// SP repartidos en total.
  int get total => hp + attack + defense + spAttack + spDefense + speed;

  /// SP que quedan por repartir según [regulation] (negativo si se pasó).
  int remaining(Regulation regulation) => regulation.maxPointsTotal - total;

  /// Copia con [value] en [stat], sin limitarlo.
  StatPoints withValue(BattleStat stat, int value) => StatPoints(
    hp: stat == BattleStat.hp ? value : hp,
    attack: stat == BattleStat.attack ? value : attack,
    defense: stat == BattleStat.defense ? value : defense,
    spAttack: stat == BattleStat.spAttack ? value : spAttack,
    spDefense: stat == BattleStat.spDefense ? value : spDefense,
    speed: stat == BattleStat.speed ? value : speed,
  );

  /// Máximo que puede tener [stat] ahora: el tope por estadística o, si es
  /// menor, lo que deja libre el total.
  int maxFor(BattleStat stat, Regulation regulation) {
    final room = regulation.maxPointsTotal - (total - this[stat]);
    final limit = room < regulation.maxPointsPerStat
        ? room
        : regulation.maxPointsPerStat;
    return limit < 0 ? 0 : limit;
  }

  /// Copia con [value] en [stat] llevado al rango permitido (0 a [maxFor]).
  StatPoints withClamped(BattleStat stat, int value, Regulation regulation) {
    final max = maxFor(stat, regulation);
    return withValue(stat, value < 0 ? 0 : (value > max ? max : value));
  }

  @override
  bool operator ==(Object other) =>
      other is StatPoints &&
      other.hp == hp &&
      other.attack == attack &&
      other.defense == defense &&
      other.spAttack == spAttack &&
      other.spDefense == spDefense &&
      other.speed == speed;

  @override
  int get hashCode =>
      Object.hash(hp, attack, defense, spAttack, spDefense, speed);

  @override
  String toString() =>
      'StatPoints($hp/$attack/$defense/$spAttack/$spDefense/$speed)';
}
