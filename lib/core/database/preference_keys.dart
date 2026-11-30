/// Claves de la tabla `user_preference`.
abstract final class PreferenceKeys {
  /// Búsqueda, filtros y orden del catálogo, como JSON (RF-FIL-04).
  static const catalogQuery = 'catalog_query';

  /// Total de Pokémon que informó PokéAPI en la última sincronización de
  /// referencia, para el aviso de catálogo parcial (RF-FIL-05).
  static const catalogTotal = 'catalog_total';

  /// Descargas en segundo plano con datos móviles ('true' o 'false').
  static const allowMobileData = 'bg_mobile_data';

  /// Descarga de sprites del catálogo y de objetos en segundo plano.
  static const backgroundSprites = 'bg_sprites';

  /// Descarga de artworks de Pokémon en segundo plano.
  static const backgroundArtworks = 'bg_artworks';

  /// Sincronización de datos de Pokémon (PokéAPI y Champions) en segundo plano.
  static const backgroundPokemonData = 'bg_pokemon_data';
}
