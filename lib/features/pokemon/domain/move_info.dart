import 'pokemon_move.dart' show MoveCategory;

/// Datos de un movimiento: tipo, categoría, potencia, precisión, PP y prioridad.
/// Salen de PokéAPI, ya guardada en la base (Champions no los publica).
class MoveInfo {
  const MoveInfo({
    this.typeKey,
    this.typeLabel,
    this.category,
    this.power,
    this.accuracy,
    this.pp,
    this.priority,
  });

  /// Clave del tipo en PokéAPI (`fire`), o null si no se conoce.
  final String? typeKey;

  /// Nombre del tipo para mostrar (`Fuego`).
  final String? typeLabel;
  final MoveCategory? category;
  final int? power;
  final int? accuracy;
  final int? pp;

  /// Prioridad del movimiento (0 normal, positiva ataca antes); null si no se
  /// conoce.
  final int? priority;
}
