/// Iconos de los 18 tipos Pokémon, recortados de la hoja de iconos de
/// audreyeyeyeye (ver README) con `tools/crop_type_icons.py`.
///
/// Cada tipo tiene dos versiones del mismo icono: [light], con el borde claro
/// original, que destaca sobre fondos oscuros como la carcasa Regi, y [dark],
/// con contorno oscuro, para fondos claros.
abstract final class RegiTypeIcons {
  /// Claves de PokéAPI de los tipos que tienen icono.
  static const keys = {
    'normal',
    'grass',
    'fire',
    'water',
    'fighting',
    'electric',
    'flying',
    'bug',
    'poison',
    'ice',
    'rock',
    'ground',
    'steel',
    'psychic',
    'ghost',
    'dark',
    'fairy',
    'dragon',
  };

  /// Lado en píxeles de cada icono: son pixel art y se ven nítidos a múltiplos
  /// de este tamaño.
  static const sourceSize = 38.0;

  /// Ruta del icono del tipo [key] (`fire`), o null si ese tipo no tiene
  /// (sombra, desconocido). Con [dark] es la versión de contorno oscuro.
  static String? assetOf(String? key, {bool dark = false}) => keys.contains(key)
      ? 'assets/icons/types/${dark ? 'dark' : 'light'}/$key.png'
      : null;
}
