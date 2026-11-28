import 'battle_stat.dart';

/// Las 25 naturalezas. Cada una sube una estadística un 10 % y baja otra un
/// 10 %; las neutras no cambian ninguna (RF-TB-03).
enum Nature {
  hardy(null, null),
  lonely(BattleStat.attack, BattleStat.defense),
  brave(BattleStat.attack, BattleStat.speed),
  adamant(BattleStat.attack, BattleStat.spAttack),
  naughty(BattleStat.attack, BattleStat.spDefense),
  bold(BattleStat.defense, BattleStat.attack),
  docile(null, null),
  relaxed(BattleStat.defense, BattleStat.speed),
  impish(BattleStat.defense, BattleStat.spAttack),
  lax(BattleStat.defense, BattleStat.spDefense),
  timid(BattleStat.speed, BattleStat.attack),
  hasty(BattleStat.speed, BattleStat.defense),
  serious(null, null),
  jolly(BattleStat.speed, BattleStat.spAttack),
  naive(BattleStat.speed, BattleStat.spDefense),
  modest(BattleStat.spAttack, BattleStat.attack),
  mild(BattleStat.spAttack, BattleStat.defense),
  quiet(BattleStat.spAttack, BattleStat.speed),
  bashful(null, null),
  rash(BattleStat.spAttack, BattleStat.spDefense),
  calm(BattleStat.spDefense, BattleStat.attack),
  gentle(BattleStat.spDefense, BattleStat.defense),
  sassy(BattleStat.spDefense, BattleStat.speed),
  careful(BattleStat.spDefense, BattleStat.spAttack),
  quirky(null, null);

  const Nature(this.up, this.down);

  /// Estadística que sube un 10 %, o null si es neutra.
  final BattleStat? up;

  /// Estadística que baja un 10 %, o null si es neutra.
  final BattleStat? down;

  /// Nombre en inglés con inicial mayúscula, como en Showdown (`Jolly`).
  String get displayName => name[0].toUpperCase() + name.substring(1);

  /// Naturaleza llamada [name] sin distinguir mayúsculas, o null si no existe.
  static Nature? fromName(String name) {
    final wanted = name.trim().toLowerCase();
    for (final nature in values) {
      if (nature.name == wanted) return nature;
    }
    return null;
  }
}
