/// Estados visuales del LED; los calcula `lib/app`.
enum LedState {
  online,
  offline,
  down,

  /// Una de las dos APIs (PokéAPI o Champions) falla y la otra responde bien.
  partial,

  /// Sincronizando o verificando.
  sync,
}
