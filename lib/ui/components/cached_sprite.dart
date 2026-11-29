import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import 'reduced_motion.dart';

/// Sprite pequeño de red (objetos, Regis) con la caché de disco de la app:
/// se muestra al instante si ya está guardado y, si no hay red ni copia, queda
/// el [fallback] en lugar de un error.
///
/// Son pixel art, así que se amplían sin suavizar (`FilterQuality.none`) y se
/// decodifican al tamaño en pantalla. [label] es lo que lee el lector de
/// pantalla; sin él, la imagen es decorativa.
class CachedSprite extends StatelessWidget {
  const CachedSprite({
    super.key,
    required this.url,
    required this.size,
    required this.cacheManager,
    this.label,
    this.fallback,
  });

  /// Null muestra directamente el [fallback].
  final String? url;
  final double size;
  final BaseCacheManager cacheManager;
  final String? label;

  /// Se ve mientras carga y si falla; por defecto, un hueco del mismo tamaño.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final placeholder = SizedBox.square(
      dimension: size,
      child: Center(child: fallback),
    );
    final imageUrl = url;
    final image = imageUrl == null
        ? placeholder
        : CachedNetworkImage(
            imageUrl: imageUrl,
            cacheManager: cacheManager,
            width: size,
            height: size,
            memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                .round(),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.none,
            fadeInDuration: reducedMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            placeholder: (_, _) => placeholder,
            errorWidget: (_, _, _) => placeholder,
          );
    if (label == null) return ExcludeSemantics(child: image);
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(child: image),
    );
  }
}
