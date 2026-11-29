import 'nature.dart';
import 'stat_points.dart';
import 'team_format.dart';

/// Un Pokémon dentro de un equipo, con su configuración (RF-TB-03).
class TeamMember {
  const TeamMember({
    required this.showdownId,
    this.ability = '',
    this.item = '',
    this.nature = Nature.hardy,
    this.points = StatPoints.zero,
    this.moves = const [],
  });

  /// Pokémon de Champions (`ChampionsPokemon.showdownId`).
  final String showdownId;

  /// Habilidad elegida; vacía mientras no se elija.
  final String ability;

  /// Objeto que lleva; vacío si no lleva ninguno.
  final String item;

  final Nature nature;
  final StatPoints points;

  /// Movimientos por nombre, en orden; no hay huecos.
  final List<String> moves;

  TeamMember copyWith({
    String? showdownId,
    String? ability,
    String? item,
    Nature? nature,
    StatPoints? points,
    List<String>? moves,
  }) => TeamMember(
    showdownId: showdownId ?? this.showdownId,
    ability: ability ?? this.ability,
    item: item ?? this.item,
    nature: nature ?? this.nature,
    points: points ?? this.points,
    moves: moves ?? this.moves,
  );

  @override
  bool operator ==(Object other) =>
      other is TeamMember &&
      other.showdownId == showdownId &&
      other.ability == ability &&
      other.item == item &&
      other.nature == nature &&
      other.points == points &&
      _sameList(other.moves, moves);

  @override
  int get hashCode => Object.hash(
    showdownId,
    ability,
    item,
    nature,
    points,
    Object.hashAll(moves),
  );
}

/// Equipo del usuario (RF-TB-01). Es un dato del usuario: la sincronización
/// nunca lo modifica (RF-TB-09).
class Team {
  const Team({
    this.id,
    required this.name,
    required this.format,
    required this.regulationId,
    this.members = const [],
    this.updatedAt,
  });

  /// Null mientras el equipo no se haya guardado.
  final int? id;
  final String name;
  final TeamFormat format;

  /// Regulación contra la que se armó (`Regulation.id`).
  final String regulationId;
  final List<TeamMember> members;
  final DateTime? updatedAt;

  Team copyWith({
    int? id,
    String? name,
    TeamFormat? format,
    String? regulationId,
    List<TeamMember>? members,
    DateTime? updatedAt,
  }) => Team(
    id: id ?? this.id,
    name: name ?? this.name,
    format: format ?? this.format,
    regulationId: regulationId ?? this.regulationId,
    members: members ?? this.members,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Team &&
      other.id == id &&
      other.name == name &&
      other.format == format &&
      other.regulationId == regulationId &&
      other.updatedAt == updatedAt &&
      _sameList(other.members, members);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    format,
    regulationId,
    updatedAt,
    Object.hashAll(members),
  );
}

bool _sameList<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
