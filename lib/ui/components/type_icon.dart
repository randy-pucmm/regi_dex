import 'package:flutter/material.dart';

import '../tokens/contrast.dart';
import '../tokens/regi_colors.dart';
import '../tokens/regi_type_icons.dart';
import 'hexagon_border.dart';

/// Icono de un tipo Pokémon. Si el tipo no tiene icono (o no se conoce), una
/// placa hexagonal gris con un signo de interrogación. Con [dark] usa la versión
/// de contorno oscuro, que destaca sobre fondos de color o claros.
class TypeIcon extends StatelessWidget {
  const TypeIcon({
    super.key,
    required this.typeKey,
    this.size = 46,
    this.dark = false,
  });

  /// Clave del tipo en PokéAPI (`fire`); null si no se conoce.
  final String? typeKey;

  /// Lado del icono en puntos lógicos.
  final double size;

  /// Versión de contorno oscuro en lugar del borde claro.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final asset = RegiTypeIcons.assetOf(typeKey, dark: dark);
    if (asset != null) {
      return ExcludeSemantics(
        child: Image.asset(
          asset,
          width: size,
          height: size,
          // Son pixel art de 38 px: se amplían sin borrarlos del todo.
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    final color = RegiTypeColors.of(typeKey ?? '');
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: const HexagonBorder(
          side: BorderSide(color: RegiInk.onShell, width: 1.5),
        ),
      ),
      child: SizedBox(
        width: size * .96,
        height: size,
        child: Icon(
          Icons.help_outline,
          size: size * .56,
          color: readableOn(color),
        ),
      ),
    );
  }
}
