import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import 'champions_attribution.dart';
import 'showdown_dialogs.dart';
import 'team_tile.dart';

/// Lista de equipos del usuario (RF-TB-01): crear en Singles o Dobles,
/// importar texto de Showdown, y abrir, duplicar, exportar o borrar cada uno.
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

    void newTeam(TeamFormat format) =>
        context.push(AppRoutes.newTeam(format.apiName));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      children: [
        Semantics(
          header: true,
          child: Text('Equipos', style: text.headlineSmall),
        ),
        const SizedBox(height: 12),
        if (!hasData && refresh.isLoading)
          Semantics(
            liveRegion: true,
            child: const Text('Descargando los datos de Champions…'),
          )
        else if (!hasData)
          Semantics(
            liveRegion: true,
            child: Text(
              failed
                  ? 'No hay datos de Champions guardados y no se pudieron '
                        'descargar. Conéctate para poder armar equipos.'
                  : 'Aún no hay datos de Champions.',
            ),
          )
        else if (failed)
          Semantics(
            liveRegion: true,
            child: const Text(
              'No se pudieron actualizar los datos de Champions; se usan los '
              'guardados.',
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: 170,
              child: HexButton(
                label: 'Nuevo Singles',
                color: RegiHubColors.teams,
                onPressed: hasData ? () => newTeam(TeamFormat.singles) : null,
              ),
            ),
            SizedBox(
              width: 170,
              child: HexButton(
                label: 'Nuevo Dobles',
                color: RegiHubColors.teams,
                onPressed: hasData ? () => newTeam(TeamFormat.doubles) : null,
              ),
            ),
            SizedBox(
              width: 170,
              child: HexButton(
                label: 'Importar',
                color: RegiHubColors.teams,
                onPressed: hasData
                    ? () => showImportTeamDialog(
                        context,
                        defaultFormat: _filter ?? TeamFormat.doubles,
                        onOpen: (id) => context.push(AppRoutes.teamEditor(id)),
                      )
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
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
        const SizedBox(height: 16),
        if (teams == null)
          const SizedBox.shrink()
        else if (shown.isEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              teams.isEmpty
                  ? 'Aún no tienes equipos. Crea uno con «Nuevo Singles» o '
                        '«Nuevo Dobles», o importa uno de Showdown.'
                  : 'No hay equipos de este formato.',
              style: text.bodyMedium,
            ),
          )
        else
          for (final team in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TeamTile(
                team: team,
                pool: byId,
                cacheManager: ref.watch(imageCacheManagerProvider),
                maxMembers: (regulation?.teamSize) ?? 6,
                onOpen: () => context.push(AppRoutes.teamEditor(team.id!)),
                onAction: (action) => _onAction(team, action),
              ),
            ),
        const ChampionsAttribution(),
      ],
    );
  }
}
