import 'package:flutter/material.dart';

import '../themes/regi_theme.dart';
import '../tokens/regi_colors.dart';
import '../../l10n/l10n.dart';

/// Una estadística base con su barra proporcional, para fondos oscuros.
class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    required this.stat,
    required this.value,
    this.max = 255,
  });

  final RegiStat stat;
  final int value;

  /// Valor que llena la barra (255 es el tope de PokéAPI).
  final int max;

  double get fraction => max <= 0 ? 0 : (value / max).clamp(0.0, 1.0);

  int get percent => (fraction * 100).round();

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final label = switch (stat) {
      RegiStat.hp => l10n.statHp,
      RegiStat.attack => l10n.statAttack,
      RegiStat.defense => l10n.statDefense,
      RegiStat.specialAttack => l10n.statSpecialAttack,
      RegiStat.specialDefense => l10n.statSpecialDefense,
      RegiStat.speed => l10n.statSpeed,
    };
    return Semantics(
      label: l10n.statSemantics(label, value, max, percent),
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: text.labelSmall?.copyWith(
              color: stat.color,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '$value',
            style: text.headlineMedium?.copyWith(color: regi.onShell),
          ),
          Text(
            '$percent %',
            style: text.labelSmall?.copyWith(color: regi.onShellMuted),
          ),
          const SizedBox(height: 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: Color(0xFF2A3033)),
                  FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: fraction,
                    child: ColoredBox(color: stat.color),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
