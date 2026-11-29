/// Raíz del repositorio de sprites de PokéAPI, de donde salen los Regis y los
/// objetos (se guardan en la caché de imágenes; ADR-004).
const spritesBaseUrl =
    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites';

/// URL del sprite del Pokémon [id] de PokéAPI (número nacional o de forma).
String pokemonSpriteUrl(int id) => '$spritesBaseUrl/pokemon/$id.png';

/// Nombre de PokéAPI de un objeto a partir de su nombre en Champions: en
/// minúsculas, sin apóstrofos ni puntos, con guiones entre palabras
/// (`Life Orb` → `life-orb`, `King's Rock` → `kings-rock`, `Poké Ball` →
/// `poke-ball`). Devuelve una cadena vacía si no queda nada.
String itemSlug(String name) => name
    .toLowerCase()
    .replaceAll('é', 'e')
    .replaceAll(RegExp(r"['’.]"), '')
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');

/// URL del sprite del objeto llamado [name], o null si el nombre está vacío.
/// Algunos objetos muy nuevos no tienen sprite: la descarga da 404 y la
/// interfaz muestra el respaldo.
String? itemSpriteUrl(String name) {
  final slug = itemSlug(name);
  return slug.isEmpty ? null : '$spritesBaseUrl/items/$slug.png';
}
