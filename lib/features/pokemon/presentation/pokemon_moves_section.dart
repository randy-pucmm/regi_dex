import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/move_tile.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/contrast.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/move_info.dart';
import '../domain/pokemon_move.dart';
import '../../../l10n/l10n.dart';
import 'move_info_dialog.dart';

class PokemonMovesSection extends ConsumerStatefulWidget {
  const PokemonMovesSection({super.key, required this.pokemonId});

  final int pokemonId;

  @override
  ConsumerState<PokemonMovesSection> createState() =>
      _PokemonMovesSectionState();
}

class _PokemonMovesSectionState extends ConsumerState<PokemonMovesSection> {
  var _method = MoveMethod.all;
  var _page = 0;
  int? _versionGroup;

  void _selectMethod(MoveMethod method) => setState(() {
    _method = method;
    _page = 0;
  });

  void _selectGame(int versionGroup) => setState(() {
    _versionGroup = versionGroup;
    _page = 0;
  });

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final downloaded = ref
        .watch(pokemonDetailRefreshProvider(widget.pokemonId))
        .value;
    final games = ref.watch(pokemonMoveGamesProvider(widget.pokemonId)).value;
    final versionGroup = _versionGroup ?? games?.defaultId;
    final page = versionGroup == null
        ? null
        : ref
              .watch(
                pokemonMovesProvider((
                  pokemonId: widget.pokemonId,
                  method: _method,
                  versionGroupId: versionGroup,
                  page: _page,
                )),
              )
              .value;
    final muted = text.bodySmall?.copyWith(color: regi.onShellMuted);
    // Prioridad y demás datos completos, si la referencia de PokéAPI está
    // descargada; si no, lo que ya trae el movimiento.
    final index = ref.watch(championsMoveInfoProvider).value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          context.l10n.moves,
          style: text.titleSmall?.copyWith(color: regi.onShell),
        ),
        if (games == null)
          const Center(child: CircularProgressIndicator())
        else if (games.games.isEmpty)
          Text(
            downloaded == false
                ? context.l10n.movesNeedConnection
                : context.l10n.noMoves,
            style: muted,
          )
        else ...[
          _GamePicker(
            games: games.games,
            selected: versionGroup,
            onChanged: _selectGame,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final method in MoveMethod.values)
                ChoiceChip(
                  label: Text(switch (method) {
                    MoveMethod.all => context.l10n.methodAll,
                    MoveMethod.levelUp => context.l10n.methodLevel,
                    MoveMethod.machine => context.l10n.methodMachine,
                    MoveMethod.tutor => context.l10n.methodTutor,
                    MoveMethod.egg => context.l10n.methodEgg,
                  }),
                  selected: method == _method,
                  onSelected: (_) => _selectMethod(method),
                  showCheckmark: false,
                  color: WidgetStatePropertyAll(
                    method == _method ? regi.accent : RegiInk.shell,
                  ),
                  side: BorderSide(color: regi.onShellMuted),
                  labelStyle: TextStyle(
                    color: method == _method
                        ? readableOn(regi.accent)
                        : regi.onShell,
                  ),
                ),
            ],
          ),
          if (page == null)
            const Center(child: CircularProgressIndicator())
          else if (page.moves.isEmpty)
            Text(context.l10n.noMovesOfKind, style: muted)
          else ...[
            for (final move in page.moves)
              _MoveRow(
                move: move,
                showLevel: _method == MoveMethod.levelUp,
                info: index?.of(move.name),
              ),
            if (page.totalPages > 1)
              _Pager(
                page: page,
                onPrevious: () => setState(() => _page--),
                onNext: () => setState(() => _page++),
              ),
          ],
        ],
      ],
    );
  }
}

class _GamePicker extends StatelessWidget {
  const _GamePicker({
    required this.games,
    required this.selected,
    required this.onChanged,
  });

  final List<MoveGame> games;
  final int? selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    return Semantics(
      label: context.l10n.game,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: regi.onShellMuted),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: selected,
              dropdownColor: RegiInk.shell,
              iconEnabledColor: regi.onShell,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: regi.onShell),
              onChanged: (id) {
                if (id != null) onChanged(id);
              },
              items: [
                for (final game in games)
                  DropdownMenuItem(value: game.id, child: Text(game.label)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });

  final MovePage page;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        IconButton(
          tooltip: context.l10n.previousPage,
          color: regi.onShell,
          onPressed: page.hasPrevious ? onPrevious : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          context.l10n.pageOf(page.page + 1, page.totalPages),
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: regi.onShell),
        ),
        IconButton(
          tooltip: context.l10n.nextPage,
          color: regi.onShell,
          onPressed: page.hasNext ? onNext : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// Un movimiento como en el Team Builder: icono de su tipo, nombre, resumen y
/// PP. Mantenerlo pulsado muestra su información completa.
class _MoveRow extends StatelessWidget {
  const _MoveRow({
    required this.move,
    required this.showLevel,
    required this.info,
  });

  final PokemonMove move;
  final bool showLevel;

  /// Datos completos del índice de movimientos, o null si no se conocen.
  final MoveInfo? info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = _label(move.name);
    final data = info ?? _fromMove(move);
    final summary = moveSummary(data, l10n);
    final detail = [
      if (showLevel) l10n.evolutionLevel(move.level),
      if (summary.isNotEmpty) summary,
    ].join(' · ');
    return MoveTile(
      name: name,
      typeKey: move.typeName,
      typeLabel: moveTypeLabel(data, l10n),
      detail: detail,
      pp: move.pp,
      onLongPress: () => showMoveInfoDialog(context, name: name, info: data),
    );
  }

  /// Lo que se sabe del movimiento sin el índice: no incluye la prioridad.
  static MoveInfo _fromMove(PokemonMove move) => MoveInfo(
    typeKey: move.typeName,
    typeLabel: move.typeNameEs ?? move.typeName,
    category: move.category,
    power: move.power,
    accuracy: move.accuracy,
    pp: move.pp,
  );

  static String _label(String name) {
    final spaced = name.replaceAll('-', ' ');
    return spaced.isEmpty
        ? spaced
        : '${spaced[0].toUpperCase()}${spaced.substring(1)}';
  }
}
