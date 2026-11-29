import 'package:flutter/material.dart';

import '../tokens/stat_value_color.dart';

/// Barra compacta de una estadística: etiqueta, barra y valor. La barra se
/// llena según `value / max` y cambia de rojo (0) a verde (máximo) con
/// [statValueColor]. Con [onTap] es un botón de al menos 48 dp; [note] es un
/// texto corto tras el valor (por ejemplo, los SP).
class StatValueBar extends StatelessWidget {
  const StatValueBar({
    super.key,
    required this.label,
    required this.value,
    this.max = 255,
    this.note,
    this.onTap,
    this.semanticHint,
  });

  final String label;
  final int value;
  final int max;
  final String? note;
  final VoidCallback? onTap;

  /// Lo que se lee tras el valor, por ejemplo «toca para repartir SP».
  final String? semanticHint;

  static const _barHeight = 12.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = statValueColor(value, max: max);
    final fraction = (value / max).clamp(0.0, 1.0).toDouble();
    final scheme = Theme.of(context).colorScheme;
    final row = Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 76,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge,
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_barHeight),
            child: SizedBox(
              height: _barHeight,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: scheme.onSurface.withAlpha(36)),
                  ),
                  Positioned.fill(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: fraction,
                        heightFactor: 1,
                        child: ColoredBox(color: color),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(
          width: note == null ? 36 : 84,
          child: Text(
            note == null ? '$value' : '$value · $note',
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
    final spoken =
        '$label: $value${note == null ? '' : ', $note'}'
        '${semanticHint == null ? '' : '. $semanticHint'}';
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: onTap != null,
      label: spoken,
      onTap: onTap,
      child: onTap == null
          ? row
          : InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Center(child: row),
              ),
            ),
    );
  }
}
