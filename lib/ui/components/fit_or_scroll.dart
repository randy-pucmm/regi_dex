import 'package:flutter/material.dart';

/// Contenido pensado para verse completo sin desplazarse. [builder] recibe
/// `bounded: true` y el alto disponible, así que puede repartirlo con
/// `Expanded` o `Spacer`. Solo si ese alto no alcanza para [minHeight], el alto
/// que necesita con el texto a escala normal (se multiplica por la escala del
/// texto del sistema), lo vuelve desplazable en lugar de desbordar: así sigue
/// utilizable con el texto al 200 % o en una pantalla muy baja (RNF-ACC-04).
/// Entonces `bounded` es false y [builder] no debe usar `Expanded` ni `Spacer`.
class FitOrScroll extends StatelessWidget {
  const FitOrScroll({
    super.key,
    required this.minHeight,
    required this.builder,
  });

  /// Alto que necesita el contenido con el texto a escala normal.
  final double minHeight;
  final Widget Function(BuildContext context, bool bounded) builder;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    return LayoutBuilder(
      builder: (context, box) {
        final fits = box.hasBoundedHeight && box.maxHeight >= minHeight * scale;
        if (fits) {
          return SizedBox(height: box.maxHeight, child: builder(context, true));
        }
        return SingleChildScrollView(child: builder(context, false));
      },
    );
  }
}
