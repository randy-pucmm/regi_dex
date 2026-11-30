import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/routes.dart';
import '../../../core/images/static_sprites.dart';
import '../../../ui/components/cached_sprite.dart';
import '../../../ui/components/move_card.dart';
import '../../../ui/components/stat_value_bar.dart';
import '../domain/battle_stat.dart';
import '../domain/name_key.dart';
import '../domain/nature.dart';
import '../domain/stat_calculator.dart';
import '../domain/usage_suggestions.dart';
import 'member_scaffold.dart';
import 'move_dialogs.dart';
import 'nature_label.dart';
import 'stat_points_sheet.dart';
import 'team_draft.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';
import '../../pokemon/presentation/move_info_dialog.dart';

/// Porcentaje de uso de [name] en [entries], o null si no figura.
double? _percentOf(List<UsageEntry> entries, String name) {
  for (final entry in entries) {
    if (normalizeName(entry.name) == normalizeName(name)) {
      return entry.percentage;
    }
  }
  return null;
}

String _suffix(double? percent) =>
    percent == null ? '' : '${percent.round()} %';

/// Aviso cuando no hay conexión ni sugerencias guardadas.
class _OfflineNote extends StatelessWidget {
  const _OfflineNote({required this.member});

  final MemberContext member;

  @override
  Widget build(BuildContext context) {
    if (!member.usageFailed || !member.usage.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Text(
        context.l10n.usageOffline,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// Fila de una opción: título, detalle, imagen opcional y el porcentaje de
/// uso. Es un botón de al menos 56 dp; la elegida lleva «✓».
class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.percent,
    this.selected = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final String? percent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: [
        title,
        ?subtitle,
        if (percent != null && percent!.isNotEmpty)
          context.l10n.usageSpoken(percent!),
        if (selected) context.l10n.chosen,
      ].join(', '),
      onTap: onTap,
      child: Card(
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: selected
              ? BorderSide(
                  color: Theme.of(context).colorScheme.onSurface,
                  width: 2,
                )
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                spacing: 12,
                children: [
                  ?leading,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        if (subtitle != null)
                          Text(subtitle!, style: text.bodySmall),
                      ],
                    ),
                  ),
                  if (percent != null && percent!.isNotEmpty)
                    Text(percent!, style: text.labelLarge),
                  if (selected) const Icon(Icons.check, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «Entrenar»: lista de lo que se puede entrenar, cada destino con su valor
/// actual. Las vistas cuelgan de `.../train/{ability|item|nature|moves|stats}`.
class MemberTrainPage extends StatelessWidget {
  const MemberTrainPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _TrainMenu(member: member),
  );
}

class _TrainMenu extends ConsumerWidget {
  const _TrainMenu({required this.member});

  final MemberContext member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = member.member;
    final args = member.args;
    final remaining = data.points.remaining(member.regulation);
    void open(String part) => context.push(
      AppRoutes.memberTrainPart(
        args.teamId,
        args.slot,
        part,
        format: args.format,
      ),
    );
    final l10n = context.l10n;
    final entries = <(IconData, String, String, String)>[
      (
        Icons.bolt,
        l10n.ability,
        data.ability.isEmpty ? l10n.noAbility : data.ability,
        AppRoutes.trainAbilityChild,
      ),
      (
        Icons.backpack_outlined,
        l10n.item,
        data.item.isEmpty ? l10n.noItem : data.item,
        AppRoutes.trainItemChild,
      ),
      (
        Icons.psychology_outlined,
        l10n.nature,
        data.nature.displayName,
        AppRoutes.trainNatureChild,
      ),
      (
        Icons.flash_on,
        l10n.moves,
        l10n.countOf(data.moves.length, member.regulation.moveSlots),
        AppRoutes.trainMovesChild,
      ),
      (
        Icons.bar_chart,
        l10n.statPoints,
        l10n.pointsLeft(remaining, member.regulation.maxPointsTotal),
        AppRoutes.trainStatsChild,
      ),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        for (final (icon, title, value, part) in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionTile(
              title: title,
              subtitle: value,
              leading: Icon(icon),
              onTap: () => open(part),
            ),
          ),
      ],
    );
  }
}

/// Habilidad: las del Pokémon, con su porcentaje de uso; las más usadas
/// primero. Elegir una vuelve a «Entrenar».
class TrainAbilityPage extends StatelessWidget {
  const TrainAbilityPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _AbilityBody(member: member),
  );
}

class _AbilityBody extends ConsumerWidget {
  const _AbilityBody({required this.member});

  final MemberContext member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = member.member;
    final abilities =
        [
          for (final a in member.pokemon?.allAbilities ?? [data.ability])
            if (a.isNotEmpty) a,
        ]..sort((a, b) {
          final pa = _percentOf(member.usage.abilities, a) ?? -1;
          final pb = _percentOf(member.usage.abilities, b) ?? -1;
          return pb.compareTo(pa);
        });
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _OfflineNote(member: member),
        for (final ability in abilities)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionTile(
              title: ability,
              subtitle: member.pokemon?.hiddenAbility == ability
                  ? context.l10n.hiddenAbilityLong
                  : null,
              percent: _suffix(_percentOf(member.usage.abilities, ability)),
              selected: normalizeName(data.ability) == normalizeName(ability),
              onTap: () {
                MemberScaffold.update(
                  ref,
                  member.args,
                  (m) => m.copyWith(ability: ability),
                );
                context.pop();
              },
            ),
          ),
      ],
    );
  }
}

/// Objeto: buscador, «Sin objeto» y los objetos más usados con su sprite. Lo
/// que se escribe y no está en la lista se puede usar tal cual.
class TrainItemPage extends StatelessWidget {
  const TrainItemPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _ItemBody(member: member),
  );
}

class _ItemBody extends ConsumerStatefulWidget {
  const _ItemBody({required this.member});

  final MemberContext member;

  @override
  ConsumerState<_ItemBody> createState() => _ItemBodyState();
}

class _ItemBodyState extends ConsumerState<_ItemBody> {
  var _query = '';

  void _choose(String item) {
    MemberScaffold.update(
      ref,
      widget.member.args,
      (m) => m.copyWith(item: item),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final current = member.member.item;
    final cache = ref.watch(imageCacheManagerProvider);
    final key = normalizeName(_query);
    final suggested = <UsageEntry>[
      for (final item in member.usage.items)
        if (key.isEmpty || normalizeName(item.name).contains(key)) item,
    ];
    final typed = _query.trim();
    final known = member.usage.items.any(
      (i) => normalizeName(i.name) == normalizeName(typed),
    );
    // El objeto actual siempre se ve, aunque no figure entre los más usados.
    final showCurrent =
        current.isNotEmpty &&
        key.isEmpty &&
        !member.usage.items.any(
          (i) => normalizeName(i.name) == normalizeName(current),
        );

    Widget sprite(String name) => CachedSprite(
      url: itemSpriteUrl(name),
      size: 36,
      cacheManager: cache,
      fallback: const Icon(Icons.circle_outlined, size: 18),
    );

    final tiles = <Widget>[
      if (key.isEmpty)
        _OptionTile(
          title: context.l10n.noItem,
          leading: const SizedBox.square(
            dimension: 36,
            child: Icon(Icons.block, size: 20),
          ),
          selected: current.isEmpty,
          onTap: () => _choose(''),
        ),
      if (showCurrent)
        _OptionTile(
          title: current,
          leading: sprite(current),
          selected: true,
          onTap: () => _choose(current),
        ),
      for (final item in suggested)
        _OptionTile(
          title: item.name,
          leading: sprite(item.name),
          percent: _suffix(item.percentage),
          selected: normalizeName(current) == normalizeName(item.name),
          onTap: () => _choose(item.name),
        ),
      if (typed.isNotEmpty && !known)
        _OptionTile(
          title: context.l10n.useTyped(typed),
          leading: sprite(typed),
          onTap: () => _choose(typed),
        ),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            autofocus: false,
            decoration: InputDecoration(
              labelText: context.l10n.searchItem,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        _OfflineNote(member: member),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: tiles.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) => tiles[index],
          ),
        ),
      ],
    );
  }
}

/// Naturaleza: las 25, las más usadas primero con su porcentaje.
class TrainNaturePage extends StatelessWidget {
  const TrainNaturePage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _NatureBody(member: member),
  );
}

class _NatureBody extends ConsumerWidget {
  const _NatureBody({required this.member});

  final MemberContext member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final percent = {
      for (final u in member.usage.natures) u.nature: u.percentage,
    };
    final natures = [...Nature.values]
      ..sort((a, b) {
        final pa = percent.containsKey(a) ? (percent[a] ?? 0) : -1.0;
        final pb = percent.containsKey(b) ? (percent[b] ?? 0) : -1.0;
        return pb != pa ? pb.compareTo(pa) : a.name.compareTo(b.name);
      });
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _OfflineNote(member: member),
        for (final nature in natures)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _OptionTile(
              title: nature.displayName,
              subtitle: natureEffectLabel(nature, context.l10n),
              percent: _suffix(percent[nature]),
              selected: member.member.nature == nature,
              onTap: () {
                MemberScaffold.update(
                  ref,
                  member.args,
                  (m) => m.copyWith(nature: nature),
                );
                context.pop();
              },
            ),
          ),
      ],
    );
  }
}

/// Movimientos: siempre las casillas de la regulación (4), vacías o no. Tocar
/// una abre la hoja para elegir; mantenerla pulsada muestra la información del
/// movimiento.
class TrainMovesPage extends StatelessWidget {
  const TrainMovesPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _MovesBody(member: member),
  );
}

class _MovesBody extends ConsumerWidget {
  const _MovesBody({required this.member});

  final MemberContext member;

  Future<void> _pick(BuildContext context, WidgetRef ref, int index) async {
    final data = member.member;
    final current = index < data.moves.length ? data.moves[index] : null;
    final taken = {
      for (final m in data.moves)
        if (m != current) normalizeName(m),
    };
    final options = movePickerOptions(
      member.learnable,
      taken: taken,
      usage: member.usage.moves,
    );
    final picked = await showMovePicker(
      context,
      options: options,
      percent: {
        for (final u in member.usage.moves) normalizeName(u.name): u.percentage,
      },
      info: member.moveInfo,
      current: current,
    );
    if (picked == null) return;
    MemberScaffold.update(ref, member.args, (m) {
      final moves = [...m.moves];
      if (picked.remove) {
        if (index < moves.length) moves.removeAt(index);
      } else if (index < moves.length) {
        moves[index] = picked.move!;
      } else if (moves.length < member.regulation.moveSlots) {
        moves.add(picked.move!);
      }
      return m.copyWith(moves: moves);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final data = member.member;
    final slots = member.regulation.moveSlots;
    Widget card(int index) {
      final move = index < data.moves.length ? data.moves[index] : null;
      final info = move == null ? null : member.moveInfo.of(move);
      return Expanded(
        child: MoveCard(
          name: move,
          typeKey: info?.typeKey,
          typeLabel: moveTypeLabel(info, context.l10n),
          pp: info?.pp,
          onTap: () => _pick(context, ref, index),
          onLongPress: move == null
              ? null
              : () => showMoveInfoDialog(context, name: move, info: info),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _OfflineNote(member: member),
        Text(context.l10n.movesHelp, style: text.bodySmall),
        const SizedBox(height: 12),
        for (var i = 0; i < slots; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              spacing: 8,
              children: [
                card(i),
                if (i + 1 < slots) card(i + 1) else const Spacer(),
              ],
            ),
          ),
        if (member.learnable.isEmpty)
          Text(context.l10n.learnableUnknown, style: text.bodySmall),
      ],
    );
  }
}

/// Puntos de estadística: las seis estadísticas finales con su barra; tocar
/// una abre la hoja para repartirle SP. Debajo, los repartos más usados.
class TrainStatsPage extends StatelessWidget {
  const TrainStatsPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _StatsBody(member: member),
  );
}

class _StatsBody extends ConsumerWidget {
  const _StatsBody({required this.member});

  final MemberContext member;

  static String _spreadLabel(SpreadUsage spread, AppLocalizations l10n) {
    final parts = [
      for (final stat in BattleStat.values)
        if (spread.points[stat] != 0)
          '${spread.points[stat]} ${stat.showdownLabel}',
    ];
    return parts.isEmpty ? l10n.noSp : parts.join(' / ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final data = member.member;
    final regulation = member.regulation;
    final stats = member.pokemon?.stats;
    final finals = stats == null
        ? null
        : finalStats(stats, data.points, data.nature);
    final remaining = data.points.remaining(regulation);

    Future<void> applySpread(SpreadUsage spread) async {
      final notifier = ref.read(teamDraftProvider(member.args.key).notifier);
      // Se aplican uno a uno: cada valor queda limitado por la regulación y
      // por lo ya repartido.
      for (final stat in BattleStat.values) {
        await notifier.setPoints(member.args.slot, stat, 0);
      }
      for (final stat in BattleStat.values) {
        await notifier.setPoints(member.args.slot, stat, spread.points[stat]);
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        _OfflineNote(member: member),
        Semantics(
          liveRegion: true,
          child: Text(
            context.l10n.statsHelp(
              remaining,
              regulation.maxPointsTotal,
              regulation.maxPointsPerStat,
            ),
            style: text.titleSmall,
          ),
        ),
        const SizedBox(height: 8),
        for (final stat in BattleStat.values)
          StatValueBar(
            label: battleStatLabel(stat, context.l10n),
            value: finals?[stat] ?? 0,
            base: stats?[stat],
            trend: data.nature.up == stat
                ? 1
                : data.nature.down == stat
                ? -1
                : 0,
            note: 'SP ${data.points[stat]}',
            semanticHint: context.l10n.statTapHint,
            onTap: () =>
                showStatPointsSheet(context, args: member.args, stat: stat),
          ),
        if (member.usage.spreads.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(context.l10n.popularSpreads, style: text.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final spread in member.usage.spreads.take(3))
                ActionChip(
                  label: Text(
                    '${_spreadLabel(spread, context.l10n)}'
                    '${spread.percentage == null ? '' : ' · ${_suffix(spread.percentage)}'}',
                  ),
                  onPressed: () => applySpread(spread),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
