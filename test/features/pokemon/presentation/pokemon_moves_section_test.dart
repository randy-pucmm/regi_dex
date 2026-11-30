import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/pokemon/domain/move_info.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_move.dart';
import 'package:regi_dex/features/pokemon/presentation/pokemon_moves_section.dart';
import 'package:regi_dex/features/team_builder/domain/move_info.dart';
import 'package:regi_dex/ui/components/move_tile.dart';

import '../../../helpers/ui_test_helpers.dart';

const _total = 25;

const _games = MoveGames(
  games: [
    MoveGame(id: 20, name: 'sword-shield'),
    MoveGame(id: 10, name: 'heartgold-soulsilver'),
  ],
  defaultId: 20,
);

List<Override> _overrides(
  List<MovesRequest> requests, {
  bool? downloaded,
  MoveInfoIndex? index,
}) => [
  pokemonDetailRefreshProvider(1).overrideWith((ref) => downloaded ?? true),
  if (index != null)
    championsMoveInfoProvider.overrideWith((ref) async => index),
  pokemonMoveGamesProvider(1).overrideWith((ref) => _games),
  pokemonMovesProvider.overrideWith((ref, request) async {
    requests.add(request);
    final all = [
      for (var i = 1; i <= _total; i++)
        PokemonMove(
          id: i,
          name: 'move-$i',
          level: i,
          category: MoveCategory.values[i % 3],
          typeName: 'fire',
          typeNameEs: 'Fuego',
          power: 50,
          accuracy: 100,
          pp: 10,
        ),
    ];
    return MovePage(
      moves: all
          .skip(request.page * movesPageSize)
          .take(movesPageSize)
          .toList(),
      page: request.page,
      totalPages: (_total / movesPageSize).ceil(),
    );
  }),
];

Future<List<MovesRequest>> _open(
  WidgetTester tester, {
  MoveInfoIndex? index,
  Size size = const Size(390, 900),
  double textScale = 1,
}) async {
  useScreen(tester, size, textScale: textScale);
  final requests = <MovesRequest>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(requests, index: index),
      child: regiHost(
        const PokemonMovesSection(pokemonId: 1),
        textScale: textScale,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return requests;
}

Future<void> _tap(WidgetTester tester, String tooltip) async {
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

/// Abre la hoja de filtros desde el botón de la esquina; [active] es cuántos
/// filtros lleva ya, que cambia su etiqueta.
Future<void> _openFilters(WidgetTester tester, [int active = 0]) =>
    _tap(tester, switch (active) {
      0 => 'Filtros de movimientos',
      1 => 'Filtros de movimientos, 1 activo',
      _ => 'Filtros de movimientos, $active activos',
    });

Future<void> _closeFilters(WidgetTester tester) async {
  await tester.tap(find.text('LISTO'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('abre en el juego por defecto con 5 movimientos', (tester) async {
    final requests = await _open(tester);

    expect(requests.last.versionGroupId, 20);
    expect(find.text('Move 5'), findsOneWidget);
    expect(find.text('Move 6'), findsNothing);
    expect(find.text('Página 1 de 5'), findsOneWidget);
  });

  testWidgets('el juego y el método no están en pantalla, sino en la hoja', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('Sword Shield'), findsNothing);
    expect(find.text('MT'), findsNothing);

    await _openFilters(tester);

    expect(find.text('Sword Shield'), findsOneWidget);
    for (final method in ['TODOS', 'NIVEL', 'MT', 'TUTOR', 'HUEVO']) {
      expect(find.text(method), findsOneWidget, reason: method);
    }
  });

  testWidgets('cambiar de juego pide ese juego desde la primera página', (
    tester,
  ) async {
    final requests = await _open(tester);
    await _tap(tester, 'Página siguiente');

    await _openFilters(tester);
    await tester.tap(find.text('Sword Shield'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Heartgold Soulsilver').last);
    await tester.pumpAndSettle();
    // Se aplica con la hoja abierta.
    expect(requests.last.versionGroupId, 10);
    expect(requests.last.page, 0);

    await _closeFilters(tester);
    expect(find.text('Página 1 de 5'), findsOneWidget);
  });

  testWidgets('siguiente y anterior cambian de página', (tester) async {
    await _open(tester);

    await _tap(tester, 'Página siguiente');
    expect(find.text('Move 6'), findsOneWidget);
    expect(find.text('Move 5'), findsNothing);
    expect(find.text('Página 2 de 5'), findsOneWidget);

    await _tap(tester, 'Página anterior');
    expect(find.text('Move 1'), findsOneWidget);
  });

  testWidgets('en los extremos el botón correspondiente se desactiva', (
    tester,
  ) async {
    await _open(tester);
    IconButton button(IconData icon) =>
        tester.widget(find.widgetWithIcon(IconButton, icon));

    expect(button(Icons.chevron_left).onPressed, isNull);
    for (var i = 0; i < 4; i++) {
      await _tap(tester, 'Página siguiente');
    }
    expect(find.text('Página 5 de 5'), findsOneWidget);
    expect(find.text('Move 25'), findsOneWidget);
    expect(button(Icons.chevron_right).onPressed, isNull);
  });

  testWidgets('cambiar de método conserva el juego y vuelve a la página 1', (
    tester,
  ) async {
    final requests = await _open(tester);

    await _tap(tester, 'Página siguiente');
    await _openFilters(tester);
    await tester.tap(find.text('MT'));
    await tester.pumpAndSettle();

    expect(requests.last.method, MoveMethod.machine);
    expect(requests.last.versionGroupId, 20);
    expect(requests.last.page, 0);

    await _closeFilters(tester);
    expect(find.text('Página 1 de 5'), findsOneWidget);
  });

  testWidgets('el botón de filtros lleva una insignia con los activos', (
    tester,
  ) async {
    await _open(tester);
    bool badgeShown() =>
        tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

    expect(badgeShown(), isFalse);

    await _openFilters(tester);
    await tester.tap(find.text('MT'));
    await tester.pumpAndSettle();
    await _closeFilters(tester);
    expect(badgeShown(), isTrue);
    expect(find.text('1'), findsOneWidget);

    await _openFilters(tester, 1);
    await tester.tap(find.text('Sword Shield'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Heartgold Soulsilver').last);
    await tester.pumpAndSettle();
    await _closeFilters(tester);
    expect(find.text('2'), findsOneWidget);
    expect(find.byTooltip('Filtros de movimientos, 2 activos'), findsOneWidget);

    // Volver a los valores por defecto la apaga.
    await _openFilters(tester, 2);
    await tester.tap(find.text('TODOS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Heartgold Soulsilver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sword Shield').last);
    await tester.pumpAndSettle();
    await _closeFilters(tester);
    expect(badgeShown(), isFalse);
  });

  testWidgets('cada movimiento muestra el icono de su tipo y sus PP', (
    tester,
  ) async {
    await _open(tester);

    expect(find.byType(MoveTile), findsNWidgets(5));
    expect(
      findAssetImage('assets/icons/types/light/fire.png'),
      findsNWidgets(5),
    );
    // En la versión baja el tipo comparte línea con el resumen.
    expect(find.textContaining('FUEGO · '), findsNWidgets(5));
    expect(find.text('10'), findsNWidgets(5));
  });

  testWidgets('las tarjetas son bajas y miden al menos 48 dp', (tester) async {
    await _open(tester);

    for (final tile in tester.widgetList<MoveTile>(find.byType(MoveTile))) {
      expect(tile.dense, isTrue);
    }
    final height = tester.getSize(find.byType(MoveTile).first).height;
    expect(height, greaterThanOrEqualTo(48));
    expect(height, lessThan(70));
  });

  testWidgets('el resumen lleva su clase de daño, potencia y precisión', (
    tester,
  ) async {
    await _open(tester);

    expect(find.textContaining('Físico · Pot. 50 · Prec. 100'), findsWidgets);
    expect(find.textContaining('Especial · Pot. 50'), findsWidgets);
    expect(find.textContaining('Estado · Pot. 50'), findsWidgets);
  });

  testWidgets('por nivel antepone el nivel al resumen', (tester) async {
    await _open(tester);

    await _openFilters(tester);
    await tester.tap(find.text('NIVEL'));
    await tester.pumpAndSettle();
    await _closeFilters(tester);

    expect(find.textContaining('Nv. 1 · '), findsWidgets);
  });

  testWidgets('mantener pulsado un movimiento muestra su información', (
    tester,
  ) async {
    await _open(tester);

    await tester.longPress(find.text('Move 1'));
    await tester.pumpAndSettle();

    expect(find.text('MOVE 1'), findsOneWidget);
    expect(find.text('Potencia'), findsOneWidget);
    expect(find.text('50'), findsWidgets);
    expect(find.text('Fuego'), findsWidgets);
    // Sin el índice de PokéAPI no se conoce la prioridad.
    expect(find.text('Prioridad'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('con el índice de movimientos muestra también la prioridad', (
    tester,
  ) async {
    await _open(
      tester,
      index: const MoveInfoIndex({
        'move1': MoveInfo(
          typeKey: 'fire',
          typeLabel: 'Fuego',
          category: MoveCategory.physical,
          power: 50,
          accuracy: 100,
          pp: 10,
          priority: 1,
        ),
      }),
    );

    await tester.longPress(find.text('Move 1'));
    await tester.pumpAndSettle();

    expect(find.text('+1'), findsOneWidget);
    expect(find.text('—'), findsNothing);
  });

  group('sin desplazamiento', () {
    /// La lista de tarjetas: lo único que puede desplazarse.
    ScrollPosition list(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position;

    testWidgets('en un teléfono las cinco tarjetas caben y no hay scroll', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 600));

      expect(list(tester).maxScrollExtent, 0);
      expect(tester.takeException(), isNull);
      // El título arriba, las cinco tarjetas en medio y el paginador abajo.
      final title = tester.getBottomLeft(find.text('Movimientos')).dy;
      final firstTile = tester.getTopLeft(find.byType(MoveTile).first).dy;
      final lastTile = tester.getBottomLeft(find.byType(MoveTile).last).dy;
      final pager = tester.getTopLeft(find.text('Página 1 de 5')).dy;
      expect(title, lessThan(firstTile));
      expect(lastTile, lessThan(pager));
    });

    testWidgets('la última página, más corta, no mueve el paginador', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 600));
      final before = tester.getTopLeft(find.text('Página 1 de 5')).dy;

      for (var i = 0; i < 4; i++) {
        await _tap(tester, 'Página siguiente');
      }

      expect(tester.getTopLeft(find.text('Página 5 de 5')).dy, before);
    });

    testWidgets('en una pantalla baja solo se desplazan las tarjetas', (
      tester,
    ) async {
      await _open(tester, size: const Size(390, 300));
      final title = tester.getTopLeft(find.text('Movimientos'));
      final filters = tester.getCenter(
        find.byTooltip('Filtros de movimientos'),
      );
      final pager = tester.getTopLeft(find.text('Página 1 de 5'));

      expect(list(tester).maxScrollExtent, greaterThan(0));
      await tester.drag(find.byType(MoveTile).first, const Offset(0, -200));
      await tester.pumpAndSettle();

      // Las tarjetas se movieron...
      expect(list(tester).pixels, greaterThan(0));
      // ...y el título, el botón de filtros y el paginador no.
      expect(tester.getTopLeft(find.text('Movimientos')), title);
      expect(
        tester.getCenter(find.byTooltip('Filtros de movimientos')),
        filters,
      );
      expect(tester.getTopLeft(find.text('Página 1 de 5')), pager);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'con el texto al 200 % no desborda y el paginador sigue visible',
      (tester) async {
        await _open(tester, size: const Size(390, 700), textScale: 2);

        expect(tester.takeException(), isNull);
        expect(find.byTooltip('Filtros de movimientos'), findsOneWidget);
        expect(find.text('Página 1 de 5'), findsOneWidget);
        final pager = tester.getBottomLeft(find.text('Página 1 de 5')).dy;
        expect(pager, lessThanOrEqualTo(700));
      },
    );
  });

  testWidgets('sin juegos y sin poder descargar avisa de la conexión', (
    tester,
  ) async {
    useScreen(tester, const Size(390, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          pokemonDetailRefreshProvider(1).overrideWith((ref) => false),
          pokemonMoveGamesProvider(1)
              .overrideWith((ref) => const MoveGames.empty()),
        ],
        child: regiHost(const PokemonMovesSection(pokemonId: 1)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('se descargan con conexión'), findsOneWidget);
    // Sin juegos no hay nada que filtrar.
    expect(find.byType(Badge), findsNothing);
  });
}
