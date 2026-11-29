import 'package:flutter/material.dart';

import '../domain/battle_stat.dart';
import '../domain/champions_pokemon.dart';
import '../domain/nature.dart';
import '../domain/regulation.dart';
import '../domain/stat_calculator.dart';
import '../domain/stat_points.dart';

/// Reparto de Stat Points de un miembro (RF-TB-04, RF-TB-05): una fila por
/// estadística con control deslizante y botones de +1/−1, la estadística final a
/// nivel 50 y los SP que quedan por repartir. Los controles no permiten pasar
/// de 32 en una estadística ni de 66 en total: el botón «+» se deshabilita y el
/// deslizador se detiene en el máximo posible.
class StatPointsEditor extends StatelessWidget {
  const StatPointsEditor({
    super.key,
    required this.points,
    required this.regulation,
    required this.nature,
    required this.stats,
    required this.onChanged,
  });

  final StatPoints points;
  final Regulation regulation;
  final Nature nature;

  /// Estadísticas base del Pokémon; null si no se conoce, y entonces no se
  /// muestran las finales.
  final ChampionsStats? stats;

  /// Se llama con la estadística y el valor pedido; quien la recibe lo limita.
  final void Function(BattleStat stat, int value) onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final remaining = points.remaining(regulation);
    final finals = stats == null ? null : finalStats(stats!, points, nature);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text('Puntos de estadística (SP)', style: text.titleMedium),
        ),
        Semantics(
          liveRegion: true,
          label:
              'Quedan $remaining SP de ${regulation.maxPointsTotal}. '
              'Máximo ${regulation.maxPointsPerStat} por estadística.',
          child: ExcludeSemantics(
            child: Text(
              'Quedan $remaining de ${regulation.maxPointsTotal} SP '
              '(máximo ${regulation.maxPointsPerStat} por estadística)',
              style: text.titleSmall,
            ),
          ),
        ),
        for (final stat in BattleStat.values)
          _StatRow(
            stat: stat,
            value: points[stat],
            max: points.maxFor(stat, regulation),
            perStat: regulation.maxPointsPerStat,
            finalValue: finals == null ? null : _valueOf(finals, stat),
            nature: nature,
            onChanged: (value) => onChanged(stat, value),
          ),
      ],
    );
  }

  static int _valueOf(ChampionsStats stats, BattleStat stat) => switch (stat) {
    BattleStat.hp => stats.hp,
    BattleStat.attack => stats.attack,
    BattleStat.defense => stats.defense,
    BattleStat.spAttack => stats.spAttack,
    BattleStat.spDefense => stats.spDefense,
    BattleStat.speed => stats.speed,
  };
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.stat,
    required this.value,
    required this.max,
    required this.perStat,
    required this.finalValue,
    required this.nature,
    required this.onChanged,
  });

  final BattleStat stat;
  final int value;

  /// Lo más que se puede tener ahora en esta estadística.
  final int max;
  final int perStat;
  final int? finalValue;
  final Nature nature;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tone = nature.up == stat
        ? ' (sube un 10 %)'
        : nature.down == stat
        ? ' (baja un 10 %)'
        : '';
    final finalText = finalValue == null ? '' : ' Final: $finalValue.';
    return Semantics(
      container: true,
      label: '${stat.label}$tone: $value SP.$finalText',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Wrap(
              spacing: 12,
              children: [
                Text('${stat.label}$tone', style: text.titleSmall),
                if (finalValue != null)
                  Text('Final: $finalValue', style: text.bodyMedium),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Quitar 1 SP de ${stat.label}',
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Slider(
                  value: value.toDouble().clamp(0, perStat.toDouble()),
                  min: 0,
                  max: perStat.toDouble(),
                  divisions: perStat,
                  label: '$value',
                  semanticFormatterCallback: (v) => '${v.round()} SP',
                  // El deslizador se detiene en el máximo que deja el total.
                  onChanged: (v) => onChanged(v.round()),
                ),
              ),
              SizedBox(
                width: 36,
                child: ExcludeSemantics(
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: text.titleMedium,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Añadir 1 SP a ${stat.label}',
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
