import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/components/move_tile.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/type_chip.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/battle_stat.dart';
import '../domain/move_info.dart';
import '../domain/name_key.dart';
import '../domain/nature.dart';
import '../domain/team.dart';
import '../domain/usage_suggestions.dart';
import 'stat_points_editor.dart';
import 'team_draft.dart';

/// Editor de un miembro del equipo (RF-TB-03, RF-TB-04, RF-TB-07): habilidad,
/// objeto, naturaleza, hasta 4 movimientos y el reparto de SP, con las
/// sugerencias de uso de Champions. [teamId] y [format] identifican el equipo
/// como en `TeamEditorPage`; [slot] es la posición del miembro, desde 1.
class MemberEditorPage extends ConsumerStatefulWidget {
  const MemberEditorPage({
    super.key,
    required this.teamId,
    required this.slot,
    this.format,
  });

  final String teamId;
  final int slot;
  final String? format;

  @override
  ConsumerState<MemberEditorPage> createState() => _MemberEditorPageState();
}

class _MemberEditorPageState extends ConsumerState<MemberEditorPage> {
  final _item = TextEditingController();
  var _itemLoaded = false;

  DraftKey get _key => draftKeyFor(widget.teamId, widget.format);

  @override
  void dispose() {
    _item.dispose();
    super.dispose();
  }

  void _update(TeamMember Function(TeamMember member) change) => ref
      .read(teamDraftProvider(_key).notifier)
      .updateMember(widget.slot, change);

  Future<void> _addMove(
    TeamMember member,
    Set<String> learnable,
    UsageSuggestions usage,
    MoveInfoIndex info,
  ) async {
    final taken = {for (final m in member.moves) normalizeName(m)};
    final percent = {
      for (final u in usage.moves) normalizeName(u.name): u.percentage,
    };
    final options =
        [
          for (final move in learnable)
            if (!taken.contains(normalizeName(move))) move,
        ]..sort((a, b) {
          final pa = percent[normalizeName(a)] ?? -1;
          final pb = percent[normalizeName(b)] ?? -1;
          return pb != pa ? pb.compareTo(pa) : a.compareTo(b);
        });
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) =>
          _MovePicker(options: options, percent: percent, info: info),
    );
    if (picked != null) {
      _update((m) => m.copyWith(moves: [...m.moves, picked]));
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(teamDraftProvider(_key));
    final team = draft.value?.team;
    final member =
        team != null && widget.slot >= 1 && widget.slot <= team.members.length
        ? team.members[widget.slot - 1]
        : null;
    if (member == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            draft.isLoading
                ? const CircularProgressIndicator()
                : const Text('No se encontró este miembro del equipo.'),
            if (!draft.isLoading)
              SizedBox(
                width: 200,
                child: HexButton(
                  label: 'Volver',
                  color: RegiInk.onShell,
                  onPressed: () => context.pop(),
                ),
              ),
          ],
        ),
      );
    }
    return _content(context, draft.requireValue, member);
  }

  Widget _content(BuildContext context, TeamDraft draft, TeamMember member) {
    final text = Theme.of(context).textTheme;
    final regulation = regulationOf(ref);
    final pool = ref.watch(championsPoolProvider).value ?? const [];
    final pokemon = pool
        .where((p) => p.showdownId == member.showdownId)
        .firstOrNull;
    final name = pokemon?.name ?? member.showdownId;
    final usageKey = (showdownId: member.showdownId, format: draft.team.format);
    final usage =
        ref.watch(championsUsageProvider(usageKey)).value ??
        UsageSuggestions.empty;
    // Pide el uso al servicio (una vez cada 24 h); si falla, queda la caché.
    final usageFailed =
        ref.watch(championsUsageRefreshProvider(usageKey)).value != null;
    final issues = [
      for (final issue in ref.watch(teamIssuesProvider(_key)))
        if (issue.slot == widget.slot) issue,
    ];
    final learnable = draft.learnsets[member.showdownId] ?? const <String>{};
    final moveInfo =
        ref.watch(championsMoveInfoProvider).value ?? MoveInfoIndex.empty;
    if (!_itemLoaded) {
      _itemLoaded = true;
      _item.text = member.item;
    }

    String suffix(double? percent) =>
        percent == null ? '' : ' · ${percent.round()} %';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: IconButton(
            tooltip: 'Volver',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        Row(
          spacing: 12,
          children: [
            PokemonImage(
              url: pokemon?.spriteUrl,
              size: 64,
              cacheManager: ref.watch(imageCacheManagerProvider),
              label: name,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(name, style: text.headlineSmall),
                  ),
                  if (pokemon != null)
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final type in pokemon.types)
                          TypeChip(typeKey: type.toLowerCase(), label: type),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
        if (usageFailed && usage.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Sin conexión: aún no hay sugerencias de uso para este Pokémon.',
            ),
          ),
        if (issues.isNotEmpty) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                for (final issue in issues)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      const Icon(Icons.error_outline, size: 20),
                      Expanded(child: Text(issue.detail)),
                    ],
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text('Habilidad', style: text.titleMedium),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final ability in pokemon?.allAbilities ?? [member.ability])
              if (ability.isNotEmpty)
                ChoiceChip(
                  label: Text(
                    '$ability${pokemon?.hiddenAbility == ability ? ' (oculta)' : ''}'
                    '${suffix(_percentOf(usage.abilities, ability))}',
                  ),
                  selected:
                      normalizeName(member.ability) == normalizeName(ability),
                  onSelected: (_) =>
                      _update((m) => m.copyWith(ability: ability)),
                ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(header: true, child: Text('Objeto', style: text.titleMedium)),
        const SizedBox(height: 8),
        TextField(
          controller: _item,
          decoration: const InputDecoration(
            labelText: 'Objeto',
            helperText: 'Déjalo vacío si no lleva ninguno.',
          ),
          onChanged: (value) => _update((m) => m.copyWith(item: value.trim())),
        ),
        if (usage.items.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final item in usage.items.take(5))
                ActionChip(
                  label: Text('${item.name}${suffix(item.percentage)}'),
                  onPressed: () {
                    _item.text = item.name;
                    _update((m) => m.copyWith(item: item.name));
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text('Naturaleza', style: text.titleMedium),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Nature>(
          initialValue: member.nature,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Naturaleza'),
          items: [
            for (final nature in Nature.values)
              DropdownMenuItem(
                value: nature,
                child: Text(_natureLabel(nature)),
              ),
          ],
          onChanged: (nature) {
            if (nature != null) _update((m) => m.copyWith(nature: nature));
          },
        ),
        if (usage.natures.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final entry in usage.natures.take(3))
                ActionChip(
                  label: Text(
                    '${entry.nature.displayName}${suffix(entry.percentage)}',
                  ),
                  onPressed: () =>
                      _update((m) => m.copyWith(nature: entry.nature)),
                ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            'Movimientos (${member.moves.length} de ${regulation.moveSlots})',
            style: text.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        if (member.moves.isEmpty) const Text('Aún no tiene movimientos.'),
        for (final (index, move) in member.moves.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: MoveTile(
              name: move,
              typeKey: moveInfo.of(move)?.typeKey,
              typeLabel: moveInfo.of(move)?.typeLabel,
              detail: moveInfo.of(move)?.summary,
              pp: moveInfo.of(move)?.pp,
              trailing: IconButton(
                tooltip: 'Quitar $move',
                color: RegiInk.onShell,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: () => _update(
                  (m) => m.copyWith(
                    moves: [
                      for (final (i, other) in m.moves.indexed)
                        if (i != index) other,
                    ],
                  ),
                ),
                icon: const Icon(Icons.close),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 220,
            child: HexButton(
              label: 'Agregar movimiento',
              color: RegiHubColors.teams,
              onPressed:
                  member.moves.length >= regulation.moveSlots ||
                      learnable.isEmpty
                  ? null
                  : () => _addMove(member, learnable, usage, moveInfo),
            ),
          ),
        ),
        if (usage.moves.isNotEmpty &&
            member.moves.length < regulation.moveSlots) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final entry
                  in usage.moves
                      .where(
                        (u) => _canAdd(
                          u.name,
                          member,
                          learnable,
                          regulation.moveSlots,
                        ),
                      )
                      .take(6))
                ActionChip(
                  label: Text('${entry.name}${suffix(entry.percentage)}'),
                  onPressed: () => _update(
                    (m) => m.moves.length >= regulation.moveSlots
                        ? m
                        : m.copyWith(moves: [...m.moves, entry.name]),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 24),
        StatPointsEditor(
          points: member.points,
          regulation: regulation,
          nature: member.nature,
          stats: pokemon?.stats,
          onChanged: (stat, value) => ref
              .read(teamDraftProvider(_key).notifier)
              .setPoints(widget.slot, stat, value),
        ),
        if (usage.spreads.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text('Repartos populares', style: text.titleSmall),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final spread in usage.spreads.take(3))
                ActionChip(
                  label: Text(
                    '${_spreadLabel(spread)}${suffix(spread.percentage)}',
                  ),
                  onPressed: () async {
                    final notifier = ref.read(teamDraftProvider(_key).notifier);
                    // Se aplican uno a uno: cada valor queda limitado por la
                    // regulación y por lo ya repartido.
                    for (final stat in BattleStat.values) {
                      await notifier.setPoints(widget.slot, stat, 0);
                    }
                    for (final stat in BattleStat.values) {
                      await notifier.setPoints(
                        widget.slot,
                        stat,
                        spread.points[stat],
                      );
                    }
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }

  static double? _percentOf(List<UsageEntry> entries, String name) {
    for (final entry in entries) {
      if (normalizeName(entry.name) == normalizeName(name)) {
        return entry.percentage;
      }
    }
    return null;
  }

  static bool _canAdd(
    String move,
    TeamMember member,
    Set<String> learnable,
    int max,
  ) {
    final key = normalizeName(move);
    return member.moves.length < max &&
        learnable.any((m) => normalizeName(m) == key) &&
        !member.moves.any((m) => normalizeName(m) == key);
  }

  static String _natureLabel(Nature nature) {
    final up = nature.up;
    final down = nature.down;
    if (up == null || down == null) return '${nature.displayName} (neutra)';
    return '${nature.displayName} (+${up.label}, −${down.label})';
  }

  static String _spreadLabel(SpreadUsage spread) {
    final parts = [
      for (final stat in BattleStat.values)
        if (spread.points[stat] != 0)
          '${spread.points[stat]} ${stat.showdownLabel}',
    ];
    return parts.isEmpty ? 'Sin SP' : parts.join(' / ');
  }
}

class _MovePicker extends StatefulWidget {
  const _MovePicker({
    required this.options,
    required this.percent,
    required this.info,
  });

  final List<String> options;
  final Map<String, double?> percent;
  final MoveInfoIndex info;

  @override
  State<_MovePicker> createState() => _MovePickerState();
}

class _MovePickerState extends State<_MovePicker> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final key = normalizeName(_query);
    final shown = [
      for (final move in widget.options)
        if (key.isEmpty || normalizeName(move).contains(key)) move,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar movimiento',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('Ningún movimiento coincide.'))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final move = shown[index];
                      final percent = widget.percent[normalizeName(move)];
                      final data = widget.info.of(move);
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: MoveTile(
                          name: move,
                          typeKey: data?.typeKey,
                          typeLabel: data?.typeLabel,
                          detail: data?.summary,
                          pp: data?.pp,
                          onTap: () => Navigator.of(context).pop(move),
                          trailing: percent == null
                              ? null
                              : Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Text(
                                    '${percent.round()} %',
                                    style: const TextStyle(
                                      color: RegiInk.onShell,
                                    ),
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
