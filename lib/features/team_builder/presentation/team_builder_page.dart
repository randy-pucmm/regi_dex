import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../app/shell_bar.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import 'create_team_dialog.dart';
import 'showdown_dialogs.dart';
import 'team_tile.dart';

/// Lista de equipos del usuario (RF-TB-01): filtros fijos arriba y, debajo, solo
/// los equipos se desplazan. Crear (Singles o Dobles) e importar texto de
/// Showdown son acciones de la barra inferior; cada equipo se abre, duplica,
/// exporta o borra.
class TeamBuilderPage extends ConsumerStatefulWidget {
  const TeamBuilderPage({super.key});

  @override
  ConsumerState<TeamBuilderPage> createState() => _TeamBuilderPageState();
}

class _TeamBuilderPageState extends ConsumerState<TeamBuilderPage> {
  /// null muestra todos los equipos.
  TeamFormat? _filter;

  Future<void> _onAction(Team team, TeamAction action) async {
    final id = team.id;
    if (id == null) return;
    switch (action) {
      case TeamAction.duplicate:
        await ref.read(teamRepositoryProvider).duplicate(id);
      case TeamAction.export:
        await showExportTeamDialog(context, ref, team);
      case TeamAction.delete:
        final confirmed = await _confirmDelete(team);
        if (confirmed) await ref.read(teamRepositoryProvider).delete(id);
    }
  }

  Future<bool> _confirmDelete(Team team) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => RegiDialog(
        title: 'Eliminar equipo',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              '¿Eliminar «${team.name.isEmpty ? 'Sin nombre' : team.name}»? '
              'No se puede deshacer.',
              style: const TextStyle(color: RegiInk.onShell),
            ),
            HexChoice(
              label: 'Eliminar',
              filled: true,
              selected: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            HexChoice(
              label: 'Cancelar',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _create() async {
    final format = await showCreateTeamDialog(context);
    if (format != null && mounted) {
      unawaited(context.push(AppRoutes.newTeam(format.apiName)));
    }
  }

  Future<void> _import() => showImportTeamDialog(
    context,
    defaultFormat: _filter ?? TeamFormat.doubles,
    onOpen: (id) => context.push(AppRoutes.teamEditor(id)),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final refresh = ref.watch(championsRefreshProvider);
    final pool = ref.watch(championsPoolProvider).value ?? const [];
    final teams = ref.watch(teamsProvider).value;
    final regulation = ref.watch(regulationProvider).value;
    final byId = {for (final p in pool) p.showdownId: p};
    final shown = [
      for (final team in teams ?? const <Team>[])
        if (_filter == null || team.format == _filter) team,
    ];
    final hasData = pool.isNotEmpty;
    final failed = refresh.value != null;
    final notice = !hasData && refresh.isLoading
        ? 'Descargando los datos de Champions…'
        : !hasData
        ? (failed
              ? 'No hay datos de Champions guardados y no se pudieron '
                    'descargar. Conéctate para poder armar equipos.'
              : 'Aún no hay datos de Champions.')
        : failed
        ? 'No se pudieron actualizar los datos de Champions; se usan los '
              'guardados.'
        : null;

    // Las acciones van en la barra inferior, a los lados de «Inicio».
    return ShellBarScope(
      left: [
        ShellBarAction(
          icon: Icons.add,
          label: 'Crear',
          onPressed: hasData ? _create : null,
        ),
      ],
      right: [
        ShellBarAction(
          icon: Icons.download_outlined,
          label: 'Importar',
          onPressed: hasData ? _import : null,
        ),
      ],
      child: Column(
        children: [
          // Fijo arriba: solo se desplazan los equipos.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (label, format) in [
                    ('Todos', null),
                    ('Singles', TeamFormat.singles),
                    ('Dobles', TeamFormat.doubles),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == format,
                      onSelected: (_) => setState(() => _filter = format),
                    ),
                ],
              ),
            ),
          ),
          if (notice != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Semantics(
                liveRegion: true,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(notice, style: text.bodySmall),
                ),
              ),
            ),
          Expanded(
            child: teams == null
                ? const SizedBox.shrink()
                : shown.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        teams.isEmpty
                            ? 'Aún no tienes equipos. Toca «Crear» en la '
                                  'barra inferior para armar uno, o '
                                  '«Importar» para pegar uno de Showdown.'
                            : 'No hay equipos de este formato.',
                        style: text.bodyMedium,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    itemCount: shown.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final team = shown[index];
                      return TeamTile(
                        team: team,
                        pool: byId,
                        cacheManager: ref.watch(imageCacheManagerProvider),
                        maxMembers: regulation?.teamSize ?? 6,
                        onOpen: () =>
                            context.push(AppRoutes.teamEditor(team.id!)),
                        onAction: (action) => _onAction(team, action),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
