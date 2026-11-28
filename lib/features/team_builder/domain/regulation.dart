import 'team_format.dart';

/// Cláusulas que puede exigir una regulación.
enum RegulationClause {
  /// Una especie solo puede aparecer una vez en el equipo.
  species,

  /// Un objeto solo puede llevarlo un miembro del equipo.
  item,
}

/// Reglas de una regulación de Pokémon Champions (RF-TB-04..06). El servicio no
/// las publica: salen del `regulation.json` empaquetado.
class Regulation {
  const Regulation({
    required this.id,
    required this.level,
    required this.teamSize,
    required this.moveSlots,
    required this.maxPointsPerStat,
    required this.maxPointsTotal,
    required this.clauses,
    required this.bringSingles,
    required this.bringDoubles,
  });

  /// Reglas de la regulación M-B, por si el archivo empaquetado no se puede
  /// leer (por ejemplo, en pruebas sin assets).
  static const standard = Regulation(
    id: 'M-B',
    level: 50,
    teamSize: 6,
    moveSlots: 4,
    maxPointsPerStat: 32,
    maxPointsTotal: 66,
    clauses: {RegulationClause.species, RegulationClause.item},
    bringSingles: 3,
    bringDoubles: 4,
  );

  final String id;

  /// Nivel al que se calculan las estadísticas.
  final int level;

  /// Máximo de miembros por equipo.
  final int teamSize;

  /// Máximo de movimientos por miembro.
  final int moveSlots;

  /// Máximo de SP en una sola estadística.
  final int maxPointsPerStat;

  /// Máximo de SP repartidos entre las seis estadísticas.
  final int maxPointsTotal;

  final Set<RegulationClause> clauses;

  /// Cuántos miembros se llevan a un combate Singles.
  final int bringSingles;

  /// Cuántos miembros se llevan a un combate Dobles.
  final int bringDoubles;

  /// Miembros que se llevan a un combate de [format].
  int bringFor(TeamFormat format) => switch (format) {
    TeamFormat.singles => bringSingles,
    TeamFormat.doubles => bringDoubles,
  };
}
