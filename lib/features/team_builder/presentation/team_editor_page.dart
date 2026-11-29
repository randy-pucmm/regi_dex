import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../app/shell_bar.dart';
import '../../../core/images/static_sprites.dart';
import '../../../ui/components/cached_sprite.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/champions_pokemon.dart';
import '../domain/team.dart';
import 'pokemon_picker.dart';
import 'showdown_dialogs.dart';
import 'team_draft.dart';
import 'team_editor_dialogs.dart';
import 'team_tile.dart';

/// Editor de un equipo (RF-TB-01, RF-TB-06): solo muestra a los miembros. El
/// encabezado «Miembros (x de 6)» queda fijo y únicamente la lista se desplaza.
/// Las acciones van en la barra inferior: Agregar y Guardar a la izquierda de
/// «Inicio»; Editar (nombre y formato) y Exportar a la derecha. [teamId] es el
/// id o `new`; [format] es el formato de un equipo nuevo.
class TeamEditorPage extends ConsumerStatefulWidget {
  const TeamEditorPage({super.key, required this.teamId, this.format});

  final String teamId;
  final String? format;

  @override
  ConsumerState<TeamEditorPage> createState() => _TeamEditorPageState();
}

class _TeamEditorPageState extends ConsumerState<TeamEditorPage> {
  DraftKey get _key => draftKeyFor(widget.teamId, widget.format);

  TeamDraftNotifier get _draft => ref.read(teamDraftProvider(_key).notifier);

  Team get _team => ref.read(teamDraftProvider(_key)).requireValue.team;

  /// Abre el selector y agrega al Pokémon elegido.
  Future<void> _addMember() async {
    final pool = ref.read(championsPoolProvider).value ?? const [];
    final picked = await showPokemonPicker(
      context,
      pool: pool,
      cacheManager: ref.read(imageCacheManagerProvider),
    );
    if (picked == null) return;
    await _draft.addMember(picked.showdownId, picked.allAbilities);
  }

  /// Abre «Editar» y aplica el nombre y el formato. Devuelve true si el equipo
  /// queda con nombre.
  Future<bool> _edit() async {
    final team = _team;
    final details = await showEditTeamDialog(
      context,
      name: team.name,
      format: team.format,
    );
    if (details != null) {
      _draft.rename(details.name);
      _draft.setFormat(details.format);
    }
    return _team.name.trim().isNotEmpty;
  }

  /// Si el equipo no tiene nombre, abre «Editar» para ponérselo.
  Future<bool> _named() async {
    if (_team.name.trim().isNotEmpty) return true;
    return await _edit() && mounted;
  }

  /// Guarda el equipo. Sin nombre abre «Editar»; con problemas los lista y no
  /// guarda.
  Future<void> _save() async {
    if (!await _named()) return;
    final issues = ref.read(teamIssuesProvider(_key));
    if (issues.isNotEmpty) {
      if (mounted) {
        await showTeamIssuesDialog(context, action: 'guardar', issues: issues);
      }
      return;
    }
    await _draft.save();
  }

  /// Exporta el equipo. Sin nombre abre «Editar»; con problemas los lista.
  Future<void> _export() async {
    if (!await _named()) return;
    final issues = ref.read(teamIssuesProvider(_key));
    if (!mounted) return;
    if (issues.isNotEmpty) {
      await showTeamIssuesDialog(context, action: 'exportar', issues: issues);
      return;
    }
    await showExportTeamDialog(context, ref, _team);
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

  /// «Inicio» de la barra: pregunta antes de descartar cambios sin guardar.
  Future<bool> _homeGuard() async {
    final draft = ref.read(teamDraftProvider(_key)).value;
    if (draft == null || !draft.dirty) return true;
    return _confirmDiscard();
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
    final teamIssues = [
      for (final issue in issues)
        if (issue.slot == null) issue,
    ];
    final pool = {
      for (final p in ref.watch(championsPoolProvider).value ?? const [])
        p.showdownId: p,
    };
    final full = team.members.length >= regulation.teamSize;
    final unsaved = draft.dirty || team.id == null;
    final name = team.name.trim().isEmpty ? 'Sin nombre' : team.name.trim();

    return PopScope(
      canPop: !draft.dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = GoRouter.of(context);
        if (await _confirmDiscard()) navigator.pop();
      },
      child: ShellBarScope(
        homeGuard: _homeGuard,
        left: [
          ShellBarAction(
            icon: Icons.add,
            label: 'Agregar',
            onPressed: full ? null : _addMember,
          ),
          ShellBarAction(
            icon: Icons.save_outlined,
            label: 'Guardar',
            onPressed: unsaved ? _save : null,
          ),
        ],
        right: [
          ShellBarAction(
            icon: Icons.edit_outlined,
            label: 'Editar',
            onPressed: _edit,
          ),
          ShellBarAction(
            icon: Icons.ios_share,
            label: 'Exportar',
            onPressed: team.members.isEmpty ? null : _export,
          ),
        ],
        child: Column(
          children: [
            // Fijo arriba: solo se desplazan los miembros.
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Volver',
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            'Miembros (${team.members.length} de '
                            '${regulation.teamSize})',
                            style: text.titleMedium,
                          ),
                        ),
                        // En un Wrap: con letra grande el estado baja de línea.
                        Wrap(
                          spacing: 8,
                          children: [
                            Text(
                              '$name · ${teamFormatLabel(team.format)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelMedium,
                            ),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                unsaved ? 'Sin guardar' : 'Guardado',
                                style: text.labelMedium,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (teamIssues.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: Border.all(color: regi.onScreen, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        for (final issue in teamIssues)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              const Icon(Icons.error_outline, size: 18),
                              Expanded(
                                child: Text(
                                  issue.message,
                                  style: text.bodySmall,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            Expanded(
              child: team.members.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Aún no hay Pokémon en este equipo. '
                          'Usa «Agregar» para sumar el primero.',
                          textAlign: TextAlign.center,
                          style: text.bodyMedium,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      itemCount: team.members.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final member = team.members[index];
                        return _MemberCard(
                          member: member,
                          pokemon: pool[member.showdownId],
                          slot: index + 1,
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
                          onRemove: () => _draft.removeMember(index + 1),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta compacta de un miembro: imagen, nombre (apodo o especie), objeto (con
/// su sprite) y los problemas que tiene.
class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.pokemon,
    required this.slot,
    required this.problems,
    required this.cacheManager,
    required this.onOpen,
    required this.onRemove,
  });

  final TeamMember member;
  final ChampionsPokemon? pokemon;
  final int slot;
  final int problems;
  final BaseCacheManager cacheManager;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final species = pokemon?.name ?? member.showdownId;
    final name = member.nickname.isEmpty ? species : member.nickname;
    final item = member.item.isEmpty ? 'Sin objeto' : member.item;
    final problemText = problems == 0
        ? ''
        : '$problems ${problems == 1 ? 'problema' : 'problemas'}';
    final subtitle = [
      if (member.nickname.isNotEmpty) species,
      item,
      if (problemText.isNotEmpty) problemText,
    ].join(' · ');
    return Card(
      margin: EdgeInsets.zero,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: 'Miembro $slot, $name. $subtitle',
              onTap: onOpen,
              child: InkWell(
                onTap: onOpen,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      PokemonImage(
                        url: pokemon?.spriteUrl,
                        size: 44,
                        cacheManager: cacheManager,
                        label: species,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall,
                            ),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (member.item.isNotEmpty)
                        CachedSprite(
                          url: itemSpriteUrl(member.item),
                          size: 32,
                          cacheManager: cacheManager,
                          fallback: const Icon(Icons.circle_outlined, size: 16),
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
