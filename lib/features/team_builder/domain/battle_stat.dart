/// Las seis estadísticas de combate.
enum BattleStat {
  hp('HP'),
  attack('Atk'),
  defense('Def'),
  spAttack('SpA'),
  spDefense('SpD'),
  speed('Spe');

  const BattleStat(this.showdownLabel);

  /// Abreviatura del texto de Showdown.
  final String showdownLabel;
}
