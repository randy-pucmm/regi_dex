import '../../pokemon/domain/pokemon_move.dart' show MoveCategory;
import 'name_key.dart';

/// Datos de un movimiento que Champions no publica (tipo, categoría, potencia,
/// precisión y PP): salen de PokéAPI, ya guardada en la base.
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

  /// Resumen corto: `Físico · Pot. 90 · Prec. 100`; vacío si no hay datos.
  String get summary => [
    ?category?.label,
    if (power != null) 'Pot. $power',
    if (accuracy != null) 'Prec. $accuracy',
  ].join(' · ');
}

/// Los movimientos de PokéAPI por nombre, para completar los de Champions.
class MoveInfoIndex {
  const MoveInfoIndex(this._byKey);

  /// Sin ningún dato: la referencia de PokéAPI aún no se descargó.
  static const empty = MoveInfoIndex({});

  /// [byKey]: los datos por nombre normalizado (`doubleedge`).
  final Map<String, MoveInfo> _byKey;

  /// Datos del movimiento llamado [name] (`Double-Edge`), o null si no se
  /// conoce.
  MoveInfo? of(String name) => _byKey[normalizeName(name)];
}
