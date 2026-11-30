import 'package:flutter/material.dart';

import '../tokens/stat_value_color.dart';
import '../../l10n/l10n.dart';

/// Barra compacta de una estadística: etiqueta, barra y valor. La barra se
/// llena según `value / max` y cambia de rojo (0) a verde (máximo) con
/// [statValueColor]. Con [onTap] es un botón de al menos 48 dp; [note] es un
/// texto corto tras el valor (por ejemplo, los SP). Con [base] menor que
/// [value], el tramo que sobra (lo ganado con SP y naturaleza) se pinta con
/// [statGainColor]. [trend] marca con ▲ o ▼ la estadística que la naturaleza
/// sube o baja.
class StatValueBar extends StatelessWidget {
  const StatValueBar({
    super.key,
    required this.label,
    required this.value,
    this.base,
    this.trend = 0,
    this.max = 255,
    this.note,
    this.onTap,
    this.semanticHint,
  });

  final String label;
  final int value;

  /// Valor sin SP ni naturaleza, o null si no se distingue lo ganado.
  final int? base;

  /// 1 si la naturaleza sube la estadística, −1 si la baja y 0 si no la toca.
  final int trend;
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
    final gain = base == null ? 0 : value - base!;
    final fill = gain > 0 && value > 0
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: value - gain,
                child: ColoredBox(color: color),
              ),
              Expanded(
                flex: gain,
                child: const ColoredBox(color: statGainColor),
              ),
            ],
          )
        : ColoredBox(color: color);
    final row = Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 92,
          child: Row(
            spacing: 2,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelLarge,
                ),
              ),
              if (trend != 0)
                Icon(
                  trend > 0 ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                  size: 16,
                  color: trend > 0 ? statGainColor : scheme.error,
                ),
            ],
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
                        child: fill,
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
    final l10n = context.l10n;
    final spoken =
        '$label: $value${note == null ? '' : ', $note'}'
        '${trend > 0 ? ', ${l10n.natureRaises}' : ''}'
        '${trend < 0 ? ', ${l10n.natureLowers}' : ''}'
        '${gain > 0 ? ', ${l10n.statGained(gain)}' : ''}'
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
