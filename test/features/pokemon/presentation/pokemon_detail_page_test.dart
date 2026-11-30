import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_detail.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_move.dart';
import 'package:regi_dex/features/pokemon/domain/type_chart.dart';
import 'package:regi_dex/features/pokemon/presentation/pokemon_detail_page.dart';
import 'package:regi_dex/ui/components/pokemon_image.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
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
}) async {
  useScreen(tester, const Size(390, 844));
  final db = createTestDatabase();
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pokemonDetailProvider(1).overrideWith((ref) => detail),
        pokemonDetailRefreshProvider(1).overrideWith((ref) => true),
        pokemonEvolutionsProvider(1).overrideWith((ref) => Stream.value(null)),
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
        pokemonMovesProvider.overrideWith(
          (ref, request) => const MovePage(moves: [], page: 0, totalPages: 0),
        ),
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

      expect(find.text('0,7 m'), findsOneWidget);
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
    testWidgets('muestra identidad, tipos, perfil y evoluciones', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail(stats: {1: 45})));

      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.text('N.º 0001'), findsOneWidget);
      expect(find.text('PLANTA'), findsOneWidget);
      expect(find.text('Evoluciones'), findsOneWidget);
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

      expect(find.text('Bulbasaur'), findsOneWidget);
      expect(find.text('N.º 0001'), findsOneWidget);
      expect(find.text('PLANTA'), findsOneWidget);
    });
  });

  group('Movimientos', () {
    testWidgets('muestra la lista con su selector de juego y filtros', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail()), games: _oneGame);
      await _goTo(tester, 'Movimientos');

      expect(find.text('Sword Shield'), findsOneWidget);
      expect(find.text('MT'), findsOneWidget);
      expect(find.text('Bulbasaur'), findsOneWidget);
    });

    testWidgets('el filtro elegido sobrevive a cambiar de pestaña', (
      tester,
    ) async {
      await _open(tester, Stream.value(_detail()), games: _oneGame);
      await _goTo(tester, 'Movimientos');
      await tester.tap(find.text('MT'));
      await tester.pumpAndSettle();
      bool mtSelected() => tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'MT'))
          .selected;
      expect(mtSelected(), isTrue);

      await _goTo(tester, 'Combate');
      expect(find.text('MT'), findsNothing);
      await _goTo(tester, 'Movimientos');

      expect(mtSelected(), isTrue);
    });
  });

  testWidgets('muestra altura, peso y grupos huevo', (tester) async {
    await _open(tester, Stream.value(_detail()));

    expect(find.text('0,7 m'), findsOneWidget);
    expect(find.text('6,9 kg'), findsOneWidget);
    expect(find.text('Monstruo, Planta'), findsOneWidget);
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

    await tester.ensureVisible(find.text('Mega'));
    await tester.tap(find.text('Mega'));
    await tester.pumpAndSettle();

    expect(find.textContaining('forma se descarga'), findsOneWidget);
    expect(find.text('Monstruo, Planta'), findsOneWidget);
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

    expect(find.text('Alola'), findsNothing);
    await tester.ensureVisible(find.text('Normal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alola'));
    await tester.pumpAndSettle();

    expect(find.textContaining('forma se descarga'), findsOneWidget);
    expect(find.text('Mega'), findsNothing);

    await tester.tap(find.text('Alola'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();

    expect(find.text('Mega'), findsOneWidget);
  });

  testWidgets('los disfraces de Pikachu van en su propio selector', (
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

    expect(find.text('Gmax'), findsOneWidget);
    expect(find.text('Rock Star'), findsNothing);
    await tester.ensureVisible(find.text('Disfraces'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disfraces'));
    await tester.pumpAndSettle();

    expect(find.text('Alola Cap'), findsOneWidget);
    expect(find.text('Rock Star'), findsOneWidget);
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

    await tester.ensureVisible(find.text('Gmax'));
    await tester.tap(find.text('Gmax'));
    await tester.pumpAndSettle();
    await _goTo(tester, 'Movimientos');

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
