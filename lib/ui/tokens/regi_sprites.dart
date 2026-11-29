import '../../core/images/static_sprites.dart';
import 'regi_palette.dart';

/// Sprites de los seis Regis, uno por tema (Ajustes → Tema Regi). Son
/// imágenes de red que se bajan en segundo plano y se fijan en el dispositivo.
abstract final class RegiSprites {
  /// Número nacional de cada Regi en PokéAPI.
  static const _ids = {
    RegiVariant.regirock: 377,
    RegiVariant.regice: 378,
    RegiVariant.registeel: 379,
    RegiVariant.regigigas: 486,
    RegiVariant.regieleki: 894,
    RegiVariant.regidrago: 895,
  };

  /// URL del sprite de [variant].
  static String urlOf(RegiVariant variant) => pokemonSpriteUrl(_ids[variant]!);

  /// Las seis URL, en el orden de [RegiVariant.values].
  static List<String> get all => [
    for (final variant in RegiVariant.values) urlOf(variant),
  ];
}
