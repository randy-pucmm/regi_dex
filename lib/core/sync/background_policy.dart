import '../connectivity/service_status.dart';

/// Tipos de descarga masiva en segundo plano que el usuario puede apagar.
enum BackgroundKind { sprites, artworks, pokemonData }

/// Preferencias de descarga en segundo plano (Ajustes → Datos).
class BackgroundSyncPrefs {
  const BackgroundSyncPrefs({
    this.allowMobileData = false,
    this.sprites = true,
    this.artworks = true,
    this.pokemonData = true,
  });

  /// Permite las descargas en segundo plano con datos móviles.
  final bool allowMobileData;

  /// Sprites del catálogo y de los objetos.
  final bool sprites;

  /// Artworks de los Pokémon.
  final bool artworks;

  /// Datos de Pokémon (PokéAPI) y de Champions.
  final bool pokemonData;

  BackgroundSyncPrefs copyWith({
    bool? allowMobileData,
    bool? sprites,
    bool? artworks,
    bool? pokemonData,
  }) => BackgroundSyncPrefs(
    allowMobileData: allowMobileData ?? this.allowMobileData,
    sprites: sprites ?? this.sprites,
    artworks: artworks ?? this.artworks,
    pokemonData: pokemonData ?? this.pokemonData,
  );

  /// Indica si [kind] está activado, sin mirar la red.
  bool enabled(BackgroundKind kind) => switch (kind) {
    BackgroundKind.sprites => sprites,
    BackgroundKind.artworks => artworks,
    BackgroundKind.pokemonData => pokemonData,
  };

  /// Indica si una descarga de [kind] puede correr ahora: está activada y, si la
  /// red activa son datos móviles, el usuario los permitió. No afecta a lo que
  /// el usuario abre en pantalla.
  bool allows(BackgroundKind kind, NetworkKind network) =>
      enabled(kind) && (network != NetworkKind.mobile || allowMobileData);

  @override
  bool operator ==(Object other) =>
      other is BackgroundSyncPrefs &&
      other.allowMobileData == allowMobileData &&
      other.sprites == sprites &&
      other.artworks == artworks &&
      other.pokemonData == pokemonData;

  @override
  int get hashCode =>
      Object.hash(allowMobileData, sprites, artworks, pokemonData);
}
