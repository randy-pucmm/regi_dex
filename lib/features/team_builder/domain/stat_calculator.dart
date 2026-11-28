import 'battle_stat.dart';
import 'champions_pokemon.dart';
import 'nature.dart';
import 'stat_points.dart';

/// Estadísticas finales de un miembro a nivel 50 (RF-TB-05).
///
/// Las de [base] ya vienen a nivel 50 con 0 SP y naturaleza neutra (así las
/// publica Champions); cada SP suma un punto. Los PS solo suman SP; el resto
/// se multiplica por 1,1 o 0,9 según [nature] y se redondea hacia abajo.
ChampionsStats finalStats(
  ChampionsStats base,
  StatPoints points,
  Nature nature,
) {
  int stat(BattleStat which, int baseValue) {
    final raw = baseValue + points[which];
    if (which == BattleStat.hp) return raw;
    if (nature.up == which) return raw * 11 ~/ 10;
    if (nature.down == which) return raw * 9 ~/ 10;
    return raw;
  }

  return ChampionsStats(
    hp: stat(BattleStat.hp, base.hp),
    attack: stat(BattleStat.attack, base.attack),
    defense: stat(BattleStat.defense, base.defense),
    spAttack: stat(BattleStat.spAttack, base.spAttack),
    spDefense: stat(BattleStat.spDefense, base.spDefense),
    speed: stat(BattleStat.speed, base.speed),
  );
}
