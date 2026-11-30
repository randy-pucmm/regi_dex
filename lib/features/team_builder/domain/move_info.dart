import '../../pokemon/domain/move_info.dart';
import 'name_key.dart';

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
