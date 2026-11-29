import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/champions_pokemon.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import 'champions_attribution.dart';
import 'pokemon_picker.dart';
import 'showdown_dialogs.dart';
import 'team_draft.dart';
import 'team_tile.dart';

/// Editor de un equipo (RF-TB-01, RF-TB-06): nombre, formato, miembros y los
/// problemas que impiden guardarlo. [teamId] es el id o `new`; [format] es el
/// formato de un equipo nuevo.
class TeamEditorPage extends ConsumerStatefulWidget {
  const TeamEditorPage({super.key, required this.teamId, this.format});

  final String teamId;
  final String? format;

  @override
  ConsumerState<TeamEditorPage> createState() => _TeamEditorPageState();
}

class _TeamEditorPageState extends ConsumerState<TeamEditorPage> {
  final _name = TextEditingController();
  var _nameLoaded = false;
  var _justSaved = false;

  DraftKey get _key => draftKeyFor(widget.teamId, widget.format);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _addMember() async {
    final pool = ref.read(championsPoolProvider).value ?? const [];
    final picked = await showPokemonPicker(
      context,
      pool: pool,
      cacheManager: ref.read(imageCacheManagerProvider),
    );
    if (picked == null) return;
    await ref
        .read(teamDraftProvider(_key).notifier)
        .addMember(picked.showdownId, picked.allAbilities);
    if (mounted) setState(() => _justSaved = false);
  }

  Future<void> _save() async {
    await ref.read(teamDraftProvider(_key).notifier).save();
    if (mounted) setState(() => _justSaved = true);
  }

  Future<bool> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => RegiDialog(
        title: 'Cambios sin guardar',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const Text(
              'Si sales ahora, se pierden los cambios de este equipo.',
              style: TextStyle(color: RegiInk.onShell),
            ),
            HexChoice(
              label: 'Descartar cambios',
              filled: true,
              selected: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            HexChoice(
              label: 'Seguir editando',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(teamDraftProvider(_key));
    return switch (draft) {
      AsyncData(:final value) => _content(context, value),
      AsyncError() => _Notice(
        message: 'No se encontró el equipo.',
        onBack: () => context.go(AppRoutes.teamBuilder),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }

  Widget _content(BuildContext context, TeamDraft draft) {
    final text = Theme.of(context).textTheme;
    final regi = RegiTheme.of(context);
    final team = draft.team;
    final regulation = regulationOf(ref);
    final issues = ref.watch(teamIssuesProvider(_key));
    final pool = {
      for (final p in ref.watch(championsPoolProvider).value ?? const [])
        p.showdownId: p,
    };
    if (!_nameLoaded) {
      _nameLoaded = true;
      _name.text = team.name;
    }
    final hasName = team.name.trim().isNotEmpty;
    final canSave =
        hasName && issues.isEmpty && (draft.dirty || team.id == null);
    final full = team.members.length >= regulation.teamSize;

    return PopScope(
      canPop: !draft.dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = GoRouter.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
          Semantics(
            header: true,
            child: Text(
              team.id == null ? 'Nuevo equipo' : 'Editar equipo',
              style: text.headlineSmall,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nombre del equipo'),
            onChanged: (value) {
              ref.read(teamDraftProvider(_key).notifier).rename(value);
              if (_justSaved) setState(() => _justSaved = false);
            },
          ),
          const SizedBox(height: 12),
          Semantics(
            label: 'Formato del equipo',
            child: SegmentedButton<TeamFormat>(
              segments: [
                for (final format in TeamFormat.values)
                  ButtonSegment(
                    value: format,
                    label: Text(teamFormatLabel(format)),
                  ),
              ],
              selected: {team.format},
              onSelectionChanged: (selection) => ref
                  .read(teamDraftProvider(_key).notifier)
                  .setFormat(selection.first),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              'Miembros (${team.members.length} de ${regulation.teamSize})',
              style: text.titleMedium,
            ),
          ),
          const SizedBox(height: 8),
          if (team.members.isEmpty)
            const Text('Aún no hay Pokémon en este equipo.')
          else
            for (final (index, member) in team.members.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _MemberCard(
                  member: member,
                  pokemon: pool[member.showdownId],
                  slot: index + 1,
                  pointsTotal: member.points.total,
                  pointsMax: regulation.maxPointsTotal,
                  problems: [
                    for (final issue in issues)
                      if (issue.slot == index + 1) issue,
                  ].length,
                  cacheManager: ref.watch(imageCacheManagerProvider),
                  onOpen: () => context.push(
                    AppRoutes.teamMember(
                      widget.teamId,
                      index + 1,
                      format: widget.format,
                    ),
                  ),
                  onRemove: () {
                    ref
                        .read(teamDraftProvider(_key).notifier)
                        .removeMember(index + 1);
                    setState(() => _justSaved = false);
                  },
                ),
              ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 220,
              child: HexButton(
                label: 'Agregar Pokémon',
                color: RegiHubColors.teams,
                onPressed: full ? null : _addMember,
              ),
            ),
          ),
          if (full)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'El equipo ya tiene el máximo de ${regulation.teamSize} Pokémon.',
                style: text.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          if (issues.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: regi.onScreen, width: 1.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text('Problemas del equipo', style: text.titleSmall),
                    for (final issue in issues)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8,
                        children: [
                          const Icon(Icons.error_outline, size: 20),
                          Expanded(child: Text(issue.message)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          if (!hasName)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Ponle un nombre al equipo para guardarlo.',
                style: text.bodySmall,
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              SizedBox(
                width: 170,
                child: HexButton(
                  label: 'Guardar',
                  color: RegiHubColors.teams,
                  onPressed: canSave ? _save : null,
                ),
              ),
              SizedBox(
                width: 170,
                child: HexButton(
                  label: 'Exportar',
                  color: RegiHubColors.teams,
                  onPressed:
                      issues.isEmpty && team.members.isNotEmpty && hasName
                      ? () => showExportTeamDialog(context, ref, team)
                      : null,
                ),
              ),
            ],
          ),
          if (_justSaved && !draft.dirty)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Equipo guardado.', style: text.bodyMedium),
              ),
            ),
          const ChampionsAttribution(),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.pokemon,
    required this.slot,
    required this.pointsTotal,
    required this.pointsMax,
    required this.problems,
    required this.cacheManager,
    required this.onOpen,
    required this.onRemove,
  });

  final TeamMember member;
  final ChampionsPokemon? pokemon;
  final int slot;
  final int pointsTotal;
  final int pointsMax;
  final int problems;
  final BaseCacheManager cacheManager;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = pokemon?.name ?? member.showdownId;
    final details = [
      member.ability.isEmpty ? 'Sin habilidad' : member.ability,
      member.item.isEmpty ? 'Sin objeto' : member.item,
      '${member.nature.displayName} Nature',
    ].join(' · ');
    final moves = member.moves.isEmpty
        ? 'Sin movimientos'
        : member.moves.join(', ');
    final summary =
        '$details. $moves. SP $pointsTotal de $pointsMax.'
        '${problems == 0 ? '' : ' $problems ${problems == 1 ? 'problema' : 'problemas'}.'}';
    return Card(
      margin: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: 'Miembro $slot, $name. $summary',
              onTap: onOpen,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      PokemonImage(
                        url: pokemon?.spriteUrl,
                        size: 48,
                        cacheManager: cacheManager,
                        label: name,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(name, style: text.titleMedium),
                            Text(details, style: text.bodySmall),
                            Text(moves, style: text.bodySmall),
                            Text(
                              'SP $pointsTotal de $pointsMax'
                              '${problems == 0 ? '' : ' · $problems ${problems == 1 ? 'problema' : 'problemas'}'}',
                              style: text.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Quitar a $name',
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            onPressed: onRemove,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, required this.onBack});

  final String message;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text(message),
        SizedBox(
          width: 200,
          child: HexButton(
            label: 'Volver',
            color: RegiInk.onShell,
            onPressed: onBack,
          ),
        ),
      ],
    ),
  );
}
