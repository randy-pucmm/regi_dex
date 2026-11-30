import 'package:flutter/material.dart';

import '../tokens/regi_colors.dart';
import 'hexagon_border.dart';
import 'type_icon.dart';
import '../../l10n/l10n.dart';

/// Fila de un movimiento al estilo de Pokémon Champions, adaptada a pantalla
/// vertical y al tema Regi: el icono de su tipo, el nombre, un resumen y los PP. Con [onTap] es un botón de al menos 48 dp;
/// [trailing] va al final (por ejemplo, un botón de quitar).
class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.name,
    this.typeKey,
    this.typeLabel,
    this.detail,
    this.pp,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.dense = false,
  });

  final String name;

  /// Clave del tipo en PokéAPI (`fire`); null si no se conoce.
  final String? typeKey;

  /// Nombre del tipo para el lector de pantalla (`Fuego`).
  final String? typeLabel;

  /// Texto bajo el nombre, por ejemplo categoría, potencia y precisión.
  final String? detail;
  final int? pp;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Al mantenerla pulsada; en las listas muestra la información del movimiento.
  final VoidCallback? onLongPress;

  /// Versión baja para las pantallas sin desplazamiento: el tipo y el resumen
  /// comparten una línea y el icono es menor. Sigue midiendo 48 dp o más.
  final bool dense;

  static const _depth = 14.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = RegiTypeColors.of(typeKey ?? '');
    final spoken = [
      name,
      if (typeLabel != null) context.l10n.moveTypeSpoken(typeLabel!),
      if (pp != null) 'PP $pp',
      if (detail != null && detail!.isNotEmpty) detail!,
    ].join(', ');

    // Con el texto muy grande, los PP bajan al detalle para dejarle ancho al
    // nombre.
    final compact = MediaQuery.textScalerOf(context).scale(16) > 24;
    final hasDetail = detail != null && detail!.isNotEmpty;
    final typeStyle = text.labelSmall?.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
      letterSpacing: .8,
    );
    final detailStyle = text.labelSmall?.copyWith(color: RegiInk.onShellMuted);
    final body = Row(
      spacing: dense ? 8 : 12,
      children: [
        TypeIcon(typeKey: typeKey, size: dense ? 34 : 46),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: dense ? 0 : 2,
            children: [
              Text(
                name,
                style: text.titleMedium?.copyWith(
                  color: RegiInk.onShell,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (dense && (typeLabel != null || hasDetail))
                Text.rich(
                  TextSpan(
                    children: [
                      if (typeLabel != null)
                        TextSpan(
                          text: typeLabel!.toUpperCase(),
                          style: typeStyle,
                        ),
                      if (typeLabel != null && hasDetail)
                        const TextSpan(text: ' · '),
                      if (hasDetail) TextSpan(text: detail),
                    ],
                  ),
                  style: detailStyle,
                  // Con el texto muy grande se parte en líneas en vez de cortarse.
                  maxLines: compact ? null : 1,
                  overflow: compact ? null : TextOverflow.ellipsis,
                )
              else ...[
                if (typeLabel != null)
                  Text(typeLabel!.toUpperCase(), style: typeStyle),
                if (hasDetail) Text(detail!, style: detailStyle),
              ],
              if (compact && pp != null)
                Text(
                  'PP $pp',
                  style: text.labelMedium?.copyWith(
                    color: RegiInk.onShell,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        if (!compact && pp != null) _PpCapsule(pp: pp!, dense: dense),
      ],
    );

    final info = Semantics(
      container: true,
      excludeSemantics: true,
      button: onTap != null,
      label: spoken,
      onTap: onTap,
      onLongPress: onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: body,
        ),
      ),
    );

    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: RegiInk.shell,
        shape: HexagonBorder(
          pointAxis: Axis.horizontal,
          depth: _depth,
          side: BorderSide(color: RegiInk.onShellMuted, width: 1.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _depth + 2,
          dense ? 2 : 6,
          trailing == null ? _depth + 8 : 2,
          dense ? 2 : 6,
        ),
        child: Row(
          children: [
            Expanded(child: info),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Los PP del movimiento, en una cápsula como en Champions.
class _PpCapsule extends StatelessWidget {
  const _PpCapsule({required this.pp, required this.dense});

  final int pp;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final label = text.labelSmall?.copyWith(color: RegiInk.onShellMuted);
    final value = text.titleMedium?.copyWith(
      color: RegiInk.onShell,
      fontWeight: FontWeight.w700,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: RegiInk.onShellMuted, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 8 : 10,
          vertical: dense ? 3 : 4,
        ),
        // En la versión baja, «PP» y el número comparten línea.
        child: dense
            ? Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('PP', style: label),
                  Text('$pp', style: value),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('PP', style: label),
                  Text('$pp', style: value),
                ],
              ),
      ),
    );
  }
}
