/// Las seis estadísticas de combate.
enum BattleStat {
  hp('PS', 'HP'),
  attack('Ataque', 'Atk'),
  defense('Defensa', 'Def'),
  spAttack('At. Esp.', 'SpA'),
  spDefense('Def. Esp.', 'SpD'),
  speed('Velocidad', 'Spe');

  const BattleStat(this.label, this.showdownLabel);

  /// Nombre para mostrar y para los mensajes.
  final String label;

  /// Abreviatura del texto de Showdown.
  final String showdownLabel;
}
