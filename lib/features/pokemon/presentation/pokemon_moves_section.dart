import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/move_tile.dart';
import '../../../ui/components/regi_sheet.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/move_info.dart';
import '../domain/pokemon_move.dart';
import '../../../l10n/l10n.dart';
import 'move_info_dialog.dart';

/// Los movimientos de un Pokémon, de [movesPageSize] en [movesPageSize]. El
/// título con el botón de filtros (el juego y el método se eligen en una hoja)
/// queda fijo arriba y el paginador fijo abajo; en medio van las tarjetas, que
/// caben sin desplazarse y solo ellas se desplazan si la pantalla es baja o el
/// texto muy grande.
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

  /// Cuántos filtros se apartan del predeterminado (todos los métodos y el juego
  /// por defecto).
  int _activeFilters(MoveGames games) =>
      (_method == MoveMethod.all ? 0 : 1) +
      (_versionGroup == null || _versionGroup == games.defaultId ? 0 : 1);

  /// Abre la hoja con el juego y el método. Los cambios se aplican al instante y
  /// se ven en la lista de detrás.
  void _openFilters(MoveGames games) => showRegiSheet<void>(
    context,
    title: context.l10n.filtersAction,
    builder: (context) => StatefulBuilder(
      builder: (context, setSheet) => _MoveFilterPanel(
        games: games.games,
        game: _versionGroup ?? games.defaultId,
        method: _method,
        onGame: (id) {
          _selectGame(id);
          setSheet(() {});
        },
        onMethod: (method) {
          _selectMethod(method);
          setSheet(() {});
        },
      ),
    ),
    footerBuilder: (context) => HexChoice(
      label: context.l10n.done,
      onPressed: () => Navigator.of(context).pop(),
    ),
  );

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

    final cards = switch ((games, page)) {
      (null, _) => const Center(child: CircularProgressIndicator()),
      (final games?, _) when games.games.isEmpty => Text(
        downloaded == false
            ? context.l10n.movesNeedConnection
            : context.l10n.noMoves,
        style: muted,
      ),
      (_, null) => const Center(child: CircularProgressIndicator()),
      (_, final page?) when page.moves.isEmpty => Text(
        context.l10n.noMovesOfKind,
        style: muted,
      ),
      (_, final page?) => ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: page.moves.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (context, i) => _MoveRow(
          move: page.moves[i],
          showLevel: _method == MoveMethod.levelUp,
          info: index?.of(page.moves[i].name),
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        // Fijo arriba.
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.moves,
                style: text.titleSmall?.copyWith(color: regi.onShell),
              ),
            ),
            if (games != null && games.games.isNotEmpty)
              _FiltersButton(
                active: _activeFilters(games),
                onPressed: () => _openFilters(games),
              ),
          ],
        ),
        // Lo único que se desplaza, y solo si no caben las tarjetas.
        Expanded(child: cards),
        // Fijo abajo, aunque la última página sea corta.
        if (page != null && page.totalPages > 1)
          _Pager(
            page: page,
            onPrevious: () => setState(() => _page--),
            onNext: () => setState(() => _page++),
          ),
      ],
    );
  }
}

/// Botón de la esquina de Movimientos: abre la hoja con el juego y el método.
/// Con filtros distintos del predeterminado lleva una insignia con cuántos son.
class _FiltersButton extends StatelessWidget {
  const _FiltersButton({required this.active, required this.onPressed});

  final int active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    return IconButton(
      tooltip: context.l10n.movesFiltersActive(active),
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      color: regi.onShell,
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: active > 0,
        label: Text('$active'),
        child: const Icon(Icons.tune),
      ),
    );
  }
}

/// Contenido de la hoja de filtros: el juego (la lista se pide por juego) y el
/// método con que el Pokémon aprende el movimiento.
class _MoveFilterPanel extends StatelessWidget {
  const _MoveFilterPanel({
    required this.games,
    required this.game,
    required this.method,
    required this.onGame,
    required this.onMethod,
  });

  final List<MoveGame> games;
  final int? game;
  final MoveMethod method;
  final ValueChanged<int> onGame;
  final ValueChanged<MoveMethod> onMethod;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget label(String text) => Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: RegiInk.onShellMuted, letterSpacing: 2),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label(l10n.game),
        const SizedBox(height: 10),
        _GamePicker(games: games, selected: game, onChanged: onGame),
        const SizedBox(height: 20),
        label(l10n.movesMethod),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final option in MoveMethod.values)
              SizedBox(
                width: 150,
                child: HexChoice(
                  label: switch (option) {
                    MoveMethod.all => l10n.methodAll,
                    MoveMethod.levelUp => l10n.methodLevel,
                    MoveMethod.machine => l10n.methodMachine,
                    MoveMethod.tutor => l10n.methodTutor,
                    MoveMethod.egg => l10n.methodEgg,
                  },
                  selected: option == method,
                  onPressed: () => onMethod(option),
                ),
              ),
          ],
        ),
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
          border: Border.all(color: RegiInk.onShellMuted),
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
        // Con el texto muy grande el número de página se reduce en vez de
        // desbordar la fila.
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              context.l10n.pageOf(page.page + 1, page.totalPages),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: regi.onShell),
            ),
          ),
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
/// PP, en su versión baja. Mantenerlo pulsado muestra su información completa.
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
      dense: true,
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
