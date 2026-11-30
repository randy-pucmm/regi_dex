/// Iconos de los 18 tipos Pokémon: las siluetas de duiker101 (ver README) sobre
/// un círculo del color del tipo, generados con `tools/render_type_icons.py`.
///
/// Cada tipo tiene dos versiones del mismo icono: light, con aro claro, que
/// destaca sobre fondos oscuros como la carcasa Regi, y dark, con aro oscuro,
/// para etiquetas de color y fondos claros.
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

  /// Lado en píxeles de cada icono.
  static const sourceSize = 144.0;

  /// Ruta del icono del tipo [key] (`fire`), o null si ese tipo no tiene
  /// (sombra, desconocido). Con [dark] es la versión de contorno oscuro.
  static String? assetOf(String? key, {bool dark = false}) => keys.contains(key)
      ? 'assets/icons/types/${dark ? 'dark' : 'light'}/$key.png'
      : null;
}
