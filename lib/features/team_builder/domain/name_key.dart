/// Deja solo letras y dígitos en minúsculas: `Raichu-Alola`, `raichualola` y
/// `raichu-alola` dan la misma clave. Sirve para comparar nombres de Champions
/// entre sí y con los de PokéAPI.
String normalizeName(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
