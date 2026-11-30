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
}) async {
  useScreen(tester, const Size(390, 2000));
  final requests = <MovesRequest>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: _overrides(requests, index: index),
      child: regiHost(
        const SingleChildScrollView(child: PokemonMovesSection(pokemonId: 1)),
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

void main() {
  testWidgets('abre en el juego por defecto con 10 movimientos', (
    tester,
  ) async {
    final requests = await _open(tester);

    expect(requests.last.versionGroupId, 20);
    expect(find.text('Sword Shield'), findsOneWidget);
    expect(find.text('Move 10'), findsOneWidget);
    expect(find.text('Move 11'), findsNothing);
    expect(find.text('Página 1 de 3'), findsOneWidget);
  });

  testWidgets('cambiar de juego pide ese juego desde la primera página', (
    tester,
  ) async {
    final requests = await _open(tester);
    await _tap(tester, 'Página siguiente');

    await tester.tap(find.text('Sword Shield'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Heartgold Soulsilver').last);
    await tester.pumpAndSettle();

    expect(requests.last.versionGroupId, 10);
    expect(requests.last.page, 0);
    expect(find.text('Página 1 de 3'), findsOneWidget);
  });

  testWidgets('siguiente y anterior cambian de página', (tester) async {
    await _open(tester);

    await _tap(tester, 'Página siguiente');
    expect(find.text('Move 11'), findsOneWidget);
    expect(find.text('Move 10'), findsNothing);
    expect(find.text('Página 2 de 3'), findsOneWidget);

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
    await _tap(tester, 'Página siguiente');
    await _tap(tester, 'Página siguiente');
    expect(find.text('Página 3 de 3'), findsOneWidget);
    expect(find.text('Move 25'), findsOneWidget);
    expect(button(Icons.chevron_right).onPressed, isNull);
  });

  testWidgets('cambiar de método conserva el juego y vuelve a la página 1', (
    tester,
  ) async {
    final requests = await _open(tester);

    await _tap(tester, 'Página siguiente');
    await tester.tap(find.text('MT'));
    await tester.pumpAndSettle();

    expect(requests.last.method, MoveMethod.machine);
    expect(requests.last.versionGroupId, 20);
    expect(requests.last.page, 0);
    expect(find.text('Página 1 de 3'), findsOneWidget);
  });

  testWidgets('cada movimiento muestra el icono de su tipo y sus PP', (
    tester,
  ) async {
    await _open(tester);

    expect(find.byType(MoveTile), findsNWidgets(10));
    expect(
      findAssetImage('assets/icons/types/light/fire.png'),
      findsNWidgets(10),
    );
    expect(find.text('FUEGO'), findsNWidgets(10));
    expect(find.text('10'), findsNWidgets(10));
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

    await tester.tap(find.text('Nivel'));
    await tester.pumpAndSettle();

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
  });
}
