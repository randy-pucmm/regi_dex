import 'package:flutter/material.dart';

import '../tokens/regi_colors.dart';
import 'move_tile.dart' show TypeIcon;
import '../../l10n/l10n.dart';

/// Tarjeta compacta de un movimiento: el icono de su tipo a toda la altura, el
/// nombre y solo el número de PP. Sin [name] es una casilla vacía. Con [onTap]
/// y [onLongPress] es un botón de al menos 48 dp; mantenerla pulsada suele
/// mostrar la información del movimiento.
class MoveCard extends StatelessWidget {
  const MoveCard({
    super.key,
    this.name,
    this.typeKey,
    this.typeLabel,
    this.pp,
    this.onTap,
    this.onLongPress,
    this.emptyLabel,
  });

  /// Null para una casilla vacía.
  final String? name;

  /// Clave del tipo en PokéAPI (`fire`); null si no se conoce.
  final String? typeKey;
  final String? typeLabel;
  final int? pp;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Texto de la casilla vacía.
  final String? emptyLabel;

  /// Alto mínimo y lado del icono (llena la altura de la tarjeta).
  static const height = 52.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final emptyText = emptyLabel ?? l10n.moveEmpty;
    final move = name;
    final empty = move == null;
    final color = empty
        ? RegiInk.onShellMuted
        : RegiTypeColors.of(typeKey ?? '');
    final spoken = empty
        ? l10n.moveEmptySemantics(emptyText)
        : [
            move,
            if (typeLabel != null) l10n.moveTypeSpoken(typeLabel!),
            if (pp != null) 'PP $pp',
          ].join(', ');
    final body = Row(
      children: [
        if (empty)
          const SizedBox.square(
            dimension: height - 4,
            child: Icon(Icons.add, color: RegiInk.onShellMuted),
          )
        else
          TypeIcon(typeKey: typeKey, size: height - 4),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                empty ? emptyText : move,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(
                  color: empty ? RegiInk.onShellMuted : RegiInk.onShell,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (!empty && pp != null)
                Text(
                  'PP $pp',
                  style: text.labelMedium?.copyWith(color: RegiInk.onShell),
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: onTap != null,
      label: spoken,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Material(
        color: RegiInk.shell,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color, width: empty ? 1 : 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: height),
            child: Padding(padding: const EdgeInsets.all(2), child: body),
          ),
        ),
      ),
    );
  }
}
