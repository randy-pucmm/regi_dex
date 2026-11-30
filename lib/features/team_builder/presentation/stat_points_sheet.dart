import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/stat_value_bar.dart';
import '../domain/battle_stat.dart';
import '../domain/stat_calculator.dart';
import 'member_scaffold.dart';
import 'team_draft.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

/// Hoja para repartir los SP de una estadística (RF-TB-04, RF-TB-05): un
/// deslizador y botones de +1/−1, la estadística final a nivel 50 y los SP que
/// quedan. No deja pasar de 32 en una estadística ni de 66 en total: el botón
/// «+» se deshabilita y el deslizador se detiene en el máximo posible.
Future<void> showStatPointsSheet(
  BuildContext context, {
  required MemberArgs args,
  required BattleStat stat,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _StatPointsSheet(args: args, stat: stat),
);

class _StatPointsSheet extends ConsumerWidget {
  const _StatPointsSheet({required this.args, required this.stat});

  final MemberArgs args;
  final BattleStat stat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final draft = ref.watch(teamDraftProvider(args.key)).value;
    final regulation = regulationOf(ref);
    final pool = ref.watch(championsPoolProvider).value ?? const [];
    final members = draft?.team.members ?? const [];
    if (args.slot < 1 || args.slot > members.length) {
      return const SizedBox.shrink();
    }
    final member = members[args.slot - 1];
    final base = pool
        .where((p) => p.showdownId == member.showdownId)
        .firstOrNull
        ?.stats;
    final points = member.points;
    final value = points[stat];
    final max = points.maxFor(stat, regulation);
    final remaining = points.remaining(regulation);
    final finalValue = base == null
        ? null
        : finalStats(base, points, member.nature)[stat];
    final tone = member.nature.up == stat
        ? context.l10n.natureUp
        : member.nature.down == stat
        ? context.l10n.natureDown
        : '';

    void change(int next) => ref
        .read(teamDraftProvider(args.key).notifier)
        .setPoints(args.slot, stat, next);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Semantics(
              header: true,
              child: Text(
                '${battleStatLabel(stat, context.l10n)}$tone',
                style: text.titleLarge,
              ),
            ),
            if (finalValue != null)
              StatValueBar(label: context.l10n.statFinal, value: finalValue),
            Semantics(
              liveRegion: true,
              label: context.l10n.spSemantics(
                remaining,
                regulation.maxPointsTotal,
                regulation.maxPointsPerStat,
              ),
              child: ExcludeSemantics(
                child: Text(
                  context.l10n.spLeftShort(
                    remaining,
                    regulation.maxPointsTotal,
                    regulation.maxPointsPerStat,
                  ),
                  style: text.titleSmall,
                ),
              ),
            ),
            Row(
              children: [
                IconButton(
                  tooltip: context.l10n.removeSp(
                    battleStatLabel(stat, context.l10n),
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: value > 0 ? () => change(value - 1) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Slider(
                    value: value.toDouble().clamp(
                      0,
                      regulation.maxPointsPerStat.toDouble(),
                    ),
                    min: 0,
                    max: regulation.maxPointsPerStat.toDouble(),
                    divisions: regulation.maxPointsPerStat,
                    label: '$value',
                    semanticFormatterCallback: (v) => '${v.round()} SP',
                    // El deslizador se detiene en el máximo que deja el total.
                    onChanged: (v) => change(v.round()),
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
                  tooltip: context.l10n.addSp(
                    battleStatLabel(stat, context.l10n),
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: value < max ? () => change(value + 1) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(context.l10n.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
