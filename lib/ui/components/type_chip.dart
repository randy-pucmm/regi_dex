import 'package:flutter/material.dart';

import '../tokens/contrast.dart';
import '../tokens/regi_colors.dart';
import '../tokens/regi_type_icons.dart';
import 'type_icon.dart';
import '../../l10n/l10n.dart';

/// Etiqueta de tipo Pokémon: una cápsula del color del tipo con su icono a la
/// izquierda y su nombre. [typeKey] es la clave de PokéAPI (`rock`) y [label] el
/// nombre traducido; los tipos sin icono (sombra, desconocido) van solo con el
/// nombre. Con [onTap] es un botón de al menos 48 dp. Con [selected] es una
/// opción de un filtro: la elegida lleva «✓» y un aro blanco, no solo color, y
/// la cápsula mide lo mismo elegida o no.
class TypeChip extends StatelessWidget {
  const TypeChip({
    super.key,
    required this.typeKey,
    required this.label,
    this.onTap,
    this.selected,
  });

  final String typeKey;
  final String label;
  final VoidCallback? onTap;

  /// null: etiqueta o botón simple. true/false: opción elegida o no.
  final bool? selected;

  /// Lado del icono con el texto a tamaño normal; crece con el texto, sin
  /// pasar de 1,5 veces.
  static const _iconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final color = RegiTypeColors.of(typeKey);
    final foreground = readableOn(color);
    final chosen = selected == true;
    final hasIcon = RegiTypeIcons.assetOf(typeKey) != null;
    final iconSize = MediaQuery.textScalerOf(context)
        .scale(_iconSize)
        .clamp(_iconSize, _iconSize * 1.5);
    final chip = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        // El aro de la elegida; la que no, deja el hueco para no mover nada.
        border: selected == null
            ? null
            : Border.all(
                color: chosen ? RegiInk.onShell : Colors.transparent,
                width: 2,
              ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          hasIcon ? 4 : 10,
          selected == null ? 3 : 1,
          selected == null ? 10 : 8,
          selected == null ? 3 : 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasIcon) ...[
              TypeIcon(typeKey: typeKey, size: iconSize, dark: true),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
              ),
            ),
            if (chosen) ...[
              const SizedBox(width: 4),
              Icon(Icons.check, size: 14, color: foreground),
            ],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return Semantics(
        label: context.l10n.typeSemantics(label),
        excludeSemantics: true,
        child: chip,
      );
    }
    return Semantics(
      label: context.l10n.typeSemantics(label),
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Center(widthFactor: 1, heightFactor: 1, child: chip),
        ),
      ),
    );
  }
}
