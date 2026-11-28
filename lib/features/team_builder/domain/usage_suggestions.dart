import 'nature.dart';
import 'stat_points.dart';

/// Un elemento popular (movimiento, objeto, habilidad o compañero) y el
/// porcentaje de equipos que lo usan; null si el servicio no lo da.
class UsageEntry {
  const UsageEntry({required this.name, this.percentage});

  final String name;
  final double? percentage;

  @override
  bool operator ==(Object other) =>
      other is UsageEntry &&
      other.name == name &&
      other.percentage == percentage;

  @override
  int get hashCode => Object.hash(name, percentage);
}

/// Una naturaleza popular.
class NatureUsage {
  const NatureUsage({required this.nature, this.percentage});

  final Nature nature;
  final double? percentage;

  @override
  bool operator ==(Object other) =>
      other is NatureUsage &&
      other.nature == nature &&
      other.percentage == percentage;

  @override
  int get hashCode => Object.hash(nature, percentage);
}

/// Un reparto de SP popular.
class SpreadUsage {
  const SpreadUsage({required this.points, this.percentage});

  final StatPoints points;
  final double? percentage;

  @override
  bool operator ==(Object other) =>
      other is SpreadUsage &&
      other.points == points &&
      other.percentage == percentage;

  @override
  int get hashCode => Object.hash(points, percentage);
}

/// Lo que más se usa con un Pokémon en un formato, de más a menos popular
/// (RF-TB-07).
class UsageSuggestions {
  const UsageSuggestions({
    this.moves = const [],
    this.items = const [],
    this.abilities = const [],
    this.natures = const [],
    this.spreads = const [],
    this.teammates = const [],
  });

  /// Sin ningún dato: aún no se consultó o el servicio no tiene estadísticas.
  static const empty = UsageSuggestions();

  final List<UsageEntry> moves;
  final List<UsageEntry> items;
  final List<UsageEntry> abilities;
  final List<NatureUsage> natures;
  final List<SpreadUsage> spreads;
  final List<UsageEntry> teammates;

  bool get isEmpty =>
      moves.isEmpty &&
      items.isEmpty &&
      abilities.isEmpty &&
      natures.isEmpty &&
      spreads.isEmpty &&
      teammates.isEmpty;
}
