import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/pokemon/domain/evolution_chain.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_detail.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_move.dart';
import 'package:regi_dex/features/pokemon/domain/type_chart.dart';
import 'package:regi_dex/features/pokemon/presentation/pokemon_detail_page.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';
import 'package:regi_dex/ui/components/move_tile.dart';
import 'package:regi_dex/ui/components/pokemon_image.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/components/regi_sheet.dart';
import 'package:regi_dex/ui/components/stat_bar.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../helpers/fake_image_cache.dart';
import '../../../helpers/shell_bar_host.dart';
import '../../../helpers/ui_test_helpers.dart';

import 'package:regi_dex/l10n/l10n.dart';

PokemonDetail _detail({
  Map<int, int> stats = const {},
  List<PokemonFormRef> forms = const [],
  GenderArt? genderArt,
  String? artworkUrl,
}) => PokemonDetail(
  pokemon: Pokemon(
    id: 1,
    name: 'bulbasaur',
    baseStatTotal: 318,
    artworkUrl: artworkUrl,
    types: const [PokemonTypeRef(id: 12, name: 'grass', nameEs: 'planta')],
  ),
  height: 7,
  weight: 69,
  shinyUrl: 'https://example.test/shiny.png',
  eggGroups: const ['monstruo', 'planta'],
  forms: forms,
  genderArt: genderArt,
  stats: stats,
  abilities: const [
    PokemonAbilityRef(name: 'overgrow', isHidden: false, shortEffect: 'Sube.'),
    PokemonAbilityRef(name: 'chlorophyll', isHidden: true),
  ],
);

Future<void> _open(
  WidgetTester tester,
  Stream<PokemonDetail?> detail, {
  List<(int, String, String)>? shared,
  PokemonDetail? form,
  MoveGames games = const MoveGames.empty(),
  EvolutionChain? evolutions,
  MovePage movesPage = const MovePage(moves: [], page: 0, totalPages: 0),
  Size size = const Size(390, 844),
  double textScale = 1,
}) async {
  useScreen(tester, size, textScale: textScale);
  final db = createTestDatabase();
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pokemonDetailProvider(1).overrideWith((ref) => detail),
        pokemonDetailRefreshProvider(1).overrideWith((ref) => true),
        pokemonEvolutionsProvider(1)
            .overrideWith((ref) => Stream.value(evolutions)),
        typeChartProvider.overrideWith(
          (ref) => Stream.value(const TypeChart.empty()),
        ),
        pokemonMoveGamesProvider(1).overrideWith((ref) => games),
        pokemonDetailProvider(2).overrideWith((ref) => Stream.value(form)),
        pokemonDetailRefreshProvider(2).overrideWith((ref) => form != null),
        pokemonEvolutionsProvider(2).overrideWith((ref) => Stream.value(null)),
        pokemonMoveGamesProvider(2)
            .overrideWith((ref) => const MoveGames.empty()),
        appDatabaseProvider.overrideWithValue(db),
        favoriteIdsProvider.overrideWith((ref) => Stream.value({1})),
        shareImageProvider.overrideWithValue(
          (png, fileName, text) async =>
              shared?.add((png.length, fileName, text)),
        ),
        pokemonMovesProvider.overrideWith((ref, request) => movesPage),
        imageCacheManagerProvider.overrideWithValue(FakeImageCache()),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        theme: RegiThemes.build(RegiVariant.regirock, Brightness.light),
        home: shellBarFrame(const PokemonDetailPage(id: 1), nested: true),
      ),
    ),
  );
  await tester.pump();
}

/// El botón [label] de la barra inferior.
Finder _barButton(String label) => find.widgetWithText(ShellBarButton, label);

/// Pasa a la pestaña [label] desde la barra inferior, cuando ya hay datos.
Future<void> _goTo(WidgetTester tester, String label) async {
  await tester.pumpAndSettle();
  await tester.tap(_barButton(label));
  await tester.pumpAndSettle();
}

const _oneGame = MoveGames(
  games: [MoveGame(id: 20, name: 'sword-shield')],
  defaultId: 20,
);

void main() {
  group('barra inferior', () {
    testWidgets('abre en Información, con Combate y Movimientos a los lados', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();

      expect(_barButton('Combate'), findsOneWidget);
      expect(_barButton('Movimientos'), findsOneWidget);
      expect(_barButton('Información'), findsNothing);
      // Combate a la izquierda de «Inicio» y Movimientos a la derecha.
      final home = tester.getCenter(find.byType(ShellHomeButton)).dx;
      expect(tester.getCenter(_barButton('Combate')).dx, lessThan(home));
      expect(tester.getCenter(_barButton('Movimientos')).dx, greaterThan(home));
      expect(find.text('N.º 0001'), findsOneWidget);
    });

    testWidgets('en Combate su botón se reemplaza por Información', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();

      await _goTo(tester, 'Combate');

      expect(_barButton('Combate'), findsNothing);
      expect(_barButton('Información'), findsOneWidget);
      expect(_barButton('Movimientos'), findsOneWidget);
      final home = tester.getCenter(find.byType(ShellHomeButton)).dx;
      expect(tester.getCenter(_barButton('Información')).dx, lessThan(home));
    });

    testWidgets('en Movimientos queda Combate y, al otro lado, Información', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();

      await _goTo(tester, 'Movimientos');

      expect(_barButton('Movimientos'), findsNothing);
      final home = tester.getCenter(find.byType(ShellHomeButton)).dx;
      expect(tester.getCenter(_barButton('Combate')).dx, lessThan(home));
      expect(tester.getCenter(_barButton('Información')).dx, greaterThan(home));
    });

    testWidgets('Información vuelve al resumen', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();
      await _goTo(tester, 'Combate');
      expect(find.text('Chlorophyll · Oculta'), findsOneWidget);

      await _goTo(tester, 'Información');

      expect(find.text('DATOS'), findsOneWidget);
      expect(find.text('Chlorophyll · Oculta'), findsNothing);
      expect(_barButton('Combate'), findsOneWidget);
    });

    testWidgets('sin datos del Pokémon los botones están deshabilitados', (
      tester,
    ) async {
      await _open(tester, Stream.value(null));
      await tester.pumpAndSettle();

      for (final label in ['Combate', 'Movimientos']) {
        final button = tester.widget<ShellBarButton>(_barButton(label));
        expect(button.onPressed, isNull, reason: label);
      }
    });
  });

  group('Información', () {
    testWidgets(
      'muestra identidad, tipos y los botones de Datos y Evoluciones',
      (tester) async {
        await _open(tester, Stream.value(_detail(stats: {1: 45})));

        expect(find.text('Bulbasaur'), findsOneWidget);
        expect(find.text('N.º 0001'), findsOneWidget);
        expect(find.text('PLANTA'), findsOneWidget);
        expect(find.text('DATOS'), findsOneWidget);
        expect(find.text('EVOLUCIONES'), findsOneWidget);
        // El perfil y las evoluciones ya no van sueltos en la pantalla.
        expect(find.text('0,7 m'), findsNothing);
      },
    );

    testWidgets('no se desplaza: cabe en un teléfono', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(PokemonDetailPage),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
      expect(find.byType(ListView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la imagen toma el alto que queda, hasta 220', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await tester.pumpAndSettle();

      final image = tester.widget<PokemonImage>(find.byType(PokemonImage));
      expect(image.size, 220);
    });

    testWidgets('en una pantalla baja la imagen se reduce y no se desplaza', (
      tester,
    ) async {
      await _open(
        tester,
        Stream.value(_detail(stats: {1: 45})),
        size: const Size(390, 540),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<PokemonImage>(find.byType(PokemonImage));
      expect(image.size, lessThan(220));
      expect(image.size, greaterThan(0));
      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('con el texto al 200 % se desplaza en vez de desbordar', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})), textScale: 2);
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(find.text('DATOS'), findsOneWidget);
    });

    testWidgets('sin formas solo hay Datos y Evoluciones', (tester) async {
      await _open(tester, Stream.value(_detail()));

      expect(find.text('FORMAS'), findsNothing);
      expect(find.text('DATOS'), findsOneWidget);
      expect(find.text('EVOLUCIONES'), findsOneWidget);
    });

    testWidgets('con formas aparece el botón Formas con la forma elegida', (
      tester,
    ) async {
      await _open(
        tester,
        Stream.value(
          _detail(
            forms: const [
              PokemonFormRef(id: 1, label: 'Normal'),
              PokemonFormRef(id: 2, label: 'Mega'),
            ],
          ),
        ),
      );

      expect(find.text('FORMAS'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('DATOS'), findsOneWidget);
      expect(find.text('EVOLUCIONES'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(PokemonDetailPage),
          matching: find.byType(SingleChildScrollView),
        ),
        findsNothing,
      );
    });

    testWidgets('con formas la imagen es algo menor', (tester) async {
      await _open(
        tester,
        Stream.value(
          _detail(
            forms: const [
              PokemonFormRef(id: 1, label: 'Normal'),
              PokemonFormRef(id: 2, label: 'Mega'),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final image = tester.widget<PokemonImage>(find.byType(PokemonImage));
      expect(image.size, 190);
    });

    testWidgets(
      'Datos abre una hoja con la altura, el peso y los grupos huevo',
      (tester) async {
        await _open(tester, Stream.value(_detail()));

        await tester.tap(find.text('DATOS'));
        await tester.pumpAndSettle();

        expect(find.text('0,7 m'), findsOneWidget);
        expect(find.text('6,9 kg'), findsOneWidget);
        expect(find.text('Monstruo, Planta'), findsOneWidget);
      },
    );

    testWidgets('Evoluciones abre una hoja con la línea evolutiva', (
      tester,
    ) async {
      await _open(
        tester,
        Stream.value(_detail()),
        evolutions: const EvolutionChain(
          currentSpeciesId: 1,
          roots: [
            EvolutionNode(
              species: EvolutionSpecies(id: 1, name: 'bulbasaur'),
              steps: [],
              children: [
                EvolutionNode(
                  species: EvolutionSpecies(id: 2, name: 'ivysaur'),
                  steps: [EvolutionStep(minLevel: 16)],
                  children: [],
                ),
              ],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('EVOLUCIONES'));
      await tester.pumpAndSettle();

      expect(find.text('Ivysaur'), findsOneWidget);
      expect(find.text('Nv. 16'), findsOneWidget);
      // El título de la hoja es el único «Evoluciones».
      expect(find.text('EVOLUCIONES'), findsNWidgets(2));
    });

    testWidgets('sin evoluciones el botón se deshabilita y lo dice', (
      tester,
    ) async {
      await _open(
        tester,
        Stream.value(_detail()),
        evolutions: const EvolutionChain(
          currentSpeciesId: 1,
          roots: [
            EvolutionNode(
              species: EvolutionSpecies(id: 1, name: 'bulbasaur'),
              steps: [],
              children: [],
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No evoluciona.'), findsOneWidget);
      await tester.tap(find.text('EVOLUCIONES'));
      await tester.pumpAndSettle();
      // No abre ninguna hoja.
      expect(find.byType(RegiSheet), findsNothing);
      final button = tester.widget<HexIconButton>(
        find.widgetWithText(HexIconButton, 'EVOLUCIONES'),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('con evoluciones el botón está habilitado y sin nota', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail()));
      await tester.pumpAndSettle();

      final button = tester.widget<HexIconButton>(
        find.widgetWithText(HexIconButton, 'EVOLUCIONES'),
      );
      expect(button.onPressed, isNotNull);
      expect(find.text('No evoluciona.'), findsNothing);
    });

    testWidgets('no trae lo de Combate ni los movimientos', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));

      expect(find.text('Chlorophyll · Oculta'), findsNothing);
      expect(find.text('Estadísticas de combate'), findsNothing);
      expect(find.text('Resistencias y debilidades'), findsNothing);
      // «Movimientos» solo aparece en la barra.
      expect(find.text('Movimientos'), findsOneWidget);
    });
  });

  group('Combate', () {
    testWidgets(
      'muestra estadísticas, resistencias y habilidades en ese orden',
      (tester) async {
        await _open(tester, Stream.value(_detail(stats: {1: 45})));
        await _goTo(tester, 'Combate');

        final stats = tester
            .getTopLeft(find.text('Estadísticas de combate'))
            .dy;
        final matchups = tester
            .getTopLeft(find.text('Resistencias y debilidades'))
            .dy;
        final abilities = tester.getTopLeft(find.text('Habilidades')).dy;
        expect(stats, lessThan(matchups));
        expect(matchups, lessThan(abilities));
      },
    );

    testWidgets('las dos columnas de estadísticas no se tocan', (tester) async {
      await _open(
        tester,
        Stream.value(
          _detail(stats: {1: 45, 2: 49, 3: 49, 4: 65, 5: 65, 6: 45}),
        ),
      );
      await _goTo(tester, 'Combate');

      final bars = find.byType(StatBar);
      expect(bars, findsNWidgets(6));
      // PS | Ataque, Defensa | At. esp., Def. esp. | Velocidad.
      for (final left in [0, 2, 4]) {
        final a = tester.getRect(bars.at(left));
        final b = tester.getRect(bars.at(left + 1));
        expect(a.top, b.top, reason: 'van en la misma fila');
        expect(b.left - a.right, greaterThanOrEqualTo(16));
      }
      // Las dos columnas miden lo mismo y llenan el ancho disponible.
      expect(
        tester.getSize(bars.at(0)).width,
        tester.getSize(bars.at(1)).width,
      );
    });

    testWidgets('marca la habilidad oculta y trae su efecto', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await _goTo(tester, 'Combate');

      expect(find.text('Chlorophyll · Oculta'), findsOneWidget);
      expect(find.text('Sube.'), findsOneWidget);
    });

    testWidgets('sin stats guardados avisa que se descargan con conexión', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail()));
      await _goTo(tester, 'Combate');

      expect(find.textContaining('estadísticas se descargan'), findsOneWidget);
    });

    testWidgets('conserva el nombre y los tipos en un encabezado reducido', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await _goTo(tester, 'Combate');

      expect(find.textContaining('Bulbasaur'), findsOneWidget);
      expect(find.textContaining('N.º 0001'), findsOneWidget);
      expect(find.text('PLANTA'), findsOneWidget);
    });

    testWidgets('el encabezado es bajo: la imagen mide 52 dp', (tester) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await _goTo(tester, 'Combate');

      final image = tester.widget<PokemonImage>(find.byType(PokemonImage));
      expect(image.size, 52);
    });

    testWidgets('el encabezado queda fijo mientras se desplaza el cuerpo', (
      tester,
    ) async {
      // Una pantalla baja para que Combate no quepa y tenga que desplazarse.
      await _open(
        tester,
        Stream.value(
          _detail(stats: {1: 45, 2: 49, 3: 49, 4: 65, 5: 65, 6: 45}),
        ),
        size: const Size(390, 520),
      );
      await _goTo(tester, 'Combate');
      final header = find.textContaining('Bulbasaur');
      final before = tester.getTopLeft(header);

      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();

      expect(header, findsOneWidget);
      expect(tester.getTopLeft(header), before);
      // El cuerpo sí se movió.
      expect(
        tester.getTopLeft(find.text('Estadísticas de combate')).dy,
        lessThan(before.dy + 200),
      );
    });

    testWidgets('el cuerpo de Combate empieza bajo el encabezado', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));
      await _goTo(tester, 'Combate');

      final header = tester.getBottomLeft(find.text('PLANTA')).dy;
      final stats = tester.getTopLeft(find.text('Estadísticas de combate')).dy;
      expect(stats, greaterThan(header));
    });
  });

  group('Movimientos', () {
    testWidgets(
      'muestra el botón de filtros, que agrupa el juego y el método',
      (tester) async {
        await _open(tester, Stream.value(_detail()), games: _oneGame);
        await _goTo(tester, 'Movimientos');

        expect(find.byTooltip('Filtros de movimientos'), findsOneWidget);
        expect(find.textContaining('Bulbasaur'), findsOneWidget);
        // El juego y el método solo salen en la hoja.
        expect(find.text('Sword Shield'), findsNothing);
        expect(find.text('MT'), findsNothing);

        await tester.tap(find.byTooltip('Filtros de movimientos'));
        await tester.pumpAndSettle();

        expect(find.text('Sword Shield'), findsOneWidget);
        for (final method in ['TODOS', 'NIVEL', 'MT', 'TUTOR', 'HUEVO']) {
          expect(find.text(method), findsOneWidget, reason: method);
        }
      },
    );

    testWidgets(
      'el encabezado, el título, los filtros y el paginador quedan fijos y las '
      'cinco tarjetas no se desplazan',
      (tester) async {
        await _open(
          tester,
          Stream.value(_detail()),
          games: _oneGame,
          movesPage: MovePage(
            moves: [
              for (var i = 1; i <= movesPageSize; i++)
                PokemonMove(
                  id: i,
                  name: 'move-$i',
                  level: i,
                  typeName: 'grass',
                ),
            ],
            page: 0,
            totalPages: 4,
          ),
        );
        await _goTo(tester, 'Movimientos');

        // Ni la pantalla ni la lista se desplazan: caben las cinco tarjetas.
        expect(
          find.descendant(
            of: find.byType(PokemonDetailPage),
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
        );
        final list = tester.state<ScrollableState>(find.byType(Scrollable));
        expect(list.position.maxScrollExtent, 0);
        expect(tester.takeException(), isNull);
        // Encabezado, título, botón de filtros y paginador a la vista.
        expect(find.text('PLANTA'), findsOneWidget);
        expect(find.text('Movimientos'), findsWidgets);
        expect(find.byTooltip('Filtros de movimientos'), findsOneWidget);
        expect(find.text('Página 1 de 4'), findsOneWidget);
        expect(find.byType(MoveTile), findsNWidgets(movesPageSize));
      },
    );

    testWidgets('en una pantalla baja solo se desplazan las tarjetas', (
      tester,
    ) async {
      await _open(
        tester,
        Stream.value(_detail()),
        games: _oneGame,
        size: const Size(390, 520),
        movesPage: MovePage(
          moves: [
            for (var i = 1; i <= movesPageSize; i++)
              PokemonMove(id: i, name: 'move-$i', level: i, typeName: 'grass'),
          ],
          page: 0,
          totalPages: 4,
        ),
      );
      await _goTo(tester, 'Movimientos');
      final header = tester.getTopLeft(find.text('PLANTA'));
      final pager = tester.getTopLeft(find.text('Página 1 de 4'));

      await tester.drag(find.byType(MoveTile).first, const Offset(0, -300));
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('PLANTA')), header);
      expect(tester.getTopLeft(find.text('Página 1 de 4')), pager);
      expect(find.byTooltip('Filtros de movimientos'), findsOneWidget);
    });

    testWidgets('el filtro elegido sobrevive a cambiar de pestaña', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail()), games: _oneGame);
      await _goTo(tester, 'Movimientos');
      await tester.tap(find.byTooltip('Filtros de movimientos'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('MT'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LISTO'));
      await tester.pumpAndSettle();
      final active = find.byTooltip('Filtros de movimientos, 1 activo');
      expect(active, findsOneWidget);

      await _goTo(tester, 'Combate');
      expect(active, findsNothing);
      await _goTo(tester, 'Movimientos');

      expect(active, findsOneWidget);
    });
  });

  testWidgets('alterna shiny y refleja el favorito', (tester) async {
    await _open(tester, Stream.value(_detail()));
    await tester.pump();

    expect(find.byTooltip('Quitar de favoritos'), findsOneWidget);
    await tester.tap(find.byTooltip('Ver shiny'));
    await tester.pump();

    expect(find.byTooltip('Ver color normal'), findsOneWidget);
  });

  testWidgets('el botón de género solo sale si cambia el aspecto', (
    tester,
  ) async {
    await _open(tester, Stream.value(_detail()));

    expect(find.byTooltip('Ver hembra'), findsNothing);
  });

  testWidgets('alterna entre macho y hembra', (tester) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          genderArt: (female: 'https://example.test/f.png', femaleShiny: null),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Ver hembra'));
    await tester.pump();

    expect(find.byTooltip('Ver macho'), findsOneWidget);
  });

  group('imagen de las especies con aspecto por género', () {
    const artwork = 'https://example.test/artwork.png';
    const gender = (
      female: 'https://example.test/f.png',
      femaleShiny: 'https://example.test/fs.png',
    );

    String? shown(WidgetTester tester) =>
        tester.widget<PokemonImage>(find.byType(PokemonImage).first).url;

    Future<void> open(WidgetTester tester) => _open(
      tester,
      Stream.value(_detail(artworkUrl: artwork, genderArt: gender)),
    );

    testWidgets('el macho muestra el artwork, no el modelo 3D de HOME', (
      tester,
    ) async {
      await open(tester);

      expect(shown(tester), artwork);
    });

    testWidgets('el macho shiny muestra el artwork shiny', (tester) async {
      await open(tester);

      await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
      await tester.pump();

      expect(shown(tester), 'https://example.test/shiny.png');
    });

    testWidgets('la hembra usa su imagen, y la shiny la suya', (tester) async {
      await open(tester);

      await tester.tap(find.byTooltip('Ver hembra'));
      await tester.pump();
      expect(shown(tester), gender.female);

      await tester.tap(find.byIcon(Icons.auto_awesome_outlined));
      await tester.pump();
      expect(shown(tester), gender.femaleShiny);

      await tester.tap(find.byTooltip('Ver macho'));
      await tester.pump();
      expect(shown(tester), 'https://example.test/shiny.png');
    });
  });

  testWidgets('compartir genera la Pokémon Card como PNG con su texto', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 1200));
    final shared = <(int, String, String)>[];
    await _open(tester, Stream.value(_detail(stats: {1: 45})), shared: shared);

    await tester.tap(find.byTooltip('Compartir'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('COMPARTIR'));
      // Codificar el PNG tarda lo que tarde la máquina.
      while (shared.isEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });

    final (bytes, fileName, text) = shared.single;
    expect(bytes, greaterThan(0));
    expect(fileName, 'regidex-bulbasaur.png');
    expect(text, 'Bulbasaur (N.º 0001) · Tipo: Planta · RegiDex');
  });

  testWidgets('una forma sin descargar conserva la base y avisa', (
    tester,
  ) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Mega'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mega'));
    await tester.pumpAndSettle();

    // La hoja se cierra al elegir y la pantalla avisa que falta descargarla.
    expect(find.byType(RegiSheet), findsNothing);
    expect(find.textContaining('forma se descarga'), findsOneWidget);
    await tester.tap(find.text('DATOS'));
    await tester.pumpAndSettle();
    expect(find.text('Monstruo, Planta'), findsOneWidget);
  });

  testWidgets('la hoja de formas agrupa Megas, Gigamax y otras formas', (
    tester,
  ) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Mega X'),
            PokemonFormRef(id: 3, label: 'Mega Y'),
            PokemonFormRef(id: 4, label: 'Gmax'),
            PokemonFormRef(id: 5, label: 'Origin'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();

    expect(find.text('MEGAEVOLUCIONES'), findsOneWidget);
    expect(find.text('GIGAMAX'), findsOneWidget);
    expect(find.text('OTRAS FORMAS'), findsOneWidget);
    expect(find.text('DISFRACES'), findsNothing);
    for (final label in ['Normal', 'Mega X', 'Mega Y', 'Gmax', 'Origin']) {
      // «Normal» sale también en la nota del botón de Formas.
      expect(
        find.text(label),
        label == 'Normal' ? findsNWidgets(2) : findsOneWidget,
      );
    }
    // Los grupos van en ese orden.
    double top(String text) => tester.getTopLeft(find.text(text)).dy;
    expect(top('OTRAS FORMAS'), lessThan(top('MEGAEVOLUCIONES')));
    expect(top('MEGAEVOLUCIONES'), lessThan(top('GIGAMAX')));
  });

  testWidgets('la forma elegida lleva el «✓» y se ve en el botón', (
    tester,
  ) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Mega'),
          ],
        ),
      ),
      form: PokemonDetail.preview(
        const Pokemon(id: 2, name: 'x-mega', baseStatTotal: 0, types: []),
      ),
    );

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mega'));
    await tester.pumpAndSettle();

    // La nota del botón dice la forma que se ve.
    expect(find.text('Mega'), findsOneWidget);
    expect(find.text('Normal'), findsNothing);
    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(RegiSheet),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('cada región muestra solo sus formas', (tester) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Alola'),
            PokemonFormRef(id: 3, label: 'Mega'),
          ],
        ),
      ),
    );

    // En la forma base se ven la regional y la Mega.
    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    expect(find.text('Alola'), findsOneWidget);
    expect(find.text('Mega'), findsOneWidget);
    await tester.tap(find.text('Alola'));
    await tester.pumpAndSettle();
    expect(find.textContaining('forma se descarga'), findsOneWidget);

    // En la regional ya no está la Mega, que es de la forma base.
    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    expect(find.text('Mega'), findsNothing);
    expect(find.text('MEGAEVOLUCIONES'), findsNothing);
    await tester.tap(find.text('Normal').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    expect(find.text('Mega'), findsOneWidget);
  });

  testWidgets('los disfraces de Pikachu van en su propio grupo', (
    tester,
  ) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Alola Cap'),
            PokemonFormRef(id: 3, label: 'Rock Star'),
            PokemonFormRef(id: 4, label: 'Gmax'),
          ],
        ),
      ),
    );

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();

    expect(find.text('GIGAMAX'), findsOneWidget);
    expect(find.text('Gmax'), findsOneWidget);
    expect(find.text('DISFRACES'), findsOneWidget);
    expect(find.text('Alola Cap'), findsOneWidget);
    expect(find.text('Rock Star'), findsOneWidget);
    expect(find.text('MEGAEVOLUCIONES'), findsNothing);
    expect(find.text('OTRAS FORMAS'), findsNothing);
  });

  group('PokemonFormRef', () {
    test('reconoce Megas, Gigamax, regiones y disfraces', () {
      const mega = PokemonFormRef(id: 1, label: 'Mega X');
      const gmax = PokemonFormRef(id: 2, label: 'Gmax');
      const alola = PokemonFormRef(id: 3, label: 'Alola');
      const cap = PokemonFormRef(id: 4, label: 'Alola Cap');
      const normal = PokemonFormRef(id: 5, label: 'Normal');

      expect([mega.isMega, gmax.isMega, alola.isMega], [true, false, false]);
      expect([gmax.isGmax, mega.isGmax, normal.isGmax], [true, false, false]);
      expect(alola.region, 'Alola');
      expect(cap.region, isNull);
      expect(cap.isCostume, isTrue);
      expect(normal.region, isNull);
    });
  });

  testWidgets('una forma sin movimientos muestra los de la base', (
    tester,
  ) async {
    await _open(
      tester,
      Stream.value(
        _detail(
          forms: const [
            PokemonFormRef(id: 1, label: 'Normal'),
            PokemonFormRef(id: 2, label: 'Gmax'),
          ],
        ),
      ),
      form: PokemonDetail.preview(
        const Pokemon(id: 2, name: 'x-gmax', baseStatTotal: 0, types: []),
      ),
      games: const MoveGames(
        games: [MoveGame(id: 20, name: 'sword-shield')],
        defaultId: 20,
      ),
    );

    await tester.tap(find.text('FORMAS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gmax'));
    await tester.pumpAndSettle();
    await _goTo(tester, 'Movimientos');
    await tester.tap(find.byTooltip('Filtros de movimientos'));
    await tester.pumpAndSettle();

    expect(find.text('Sword Shield'), findsOneWidget);
  });

  test('el efecto largo se recorta a 160 caracteres como máximo', () {
    final ability = PokemonAbilityRef(
      name: 'x',
      isHidden: false,
      shortEffect: 'palabra ' * 40,
    );

    expect(ability.summary!.length, lessThanOrEqualTo(160));
    expect(ability.summary, endsWith('palabra…'));
  });

  testWidgets('un Pokémon que no está en el catálogo lo dice', (tester) async {
    await _open(tester, Stream.value(null));

    expect(find.textContaining('no está en el catálogo'), findsOneWidget);
  });
}
