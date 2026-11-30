import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/routes.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/features/team_builder/data/gender_rates_source.dart';
import 'package:regi_dex/features/team_builder/domain/champions_info.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/presentation/member_routes.dart';
import 'package:regi_dex/features/team_builder/presentation/team_builder_page.dart';
import 'package:regi_dex/features/team_builder/presentation/team_editor_page.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../helpers/fake_image_cache.dart';
import '../../../helpers/shell_bar_host.dart';
import '../../../helpers/ui_test_helpers.dart';
import '../fake_champions_repository.dart';

import 'package:regi_dex/l10n/l10n.dart';

/// Garchomp tal como lo publica Champions (nivel 50, 0 SP, naturaleza neutra).
const garchompStats = ChampionsStats(
  hp: 183,
  attack: 150,
  defense: 115,
  spAttack: 100,
  spDefense: 105,
  speed: 122,
);

ChampionsPokemon _pokemon(
  String id,
  String name, {
  String? showdownName,
  List<String> types = const ['Normal'],
  List<String> abilities = const ['Pressure'],
  String? hidden,
}) => ChampionsPokemon(
  showdownId: id,
  name: name,
  showdownName: showdownName ?? name,
  types: types,
  abilities: abilities,
  hiddenAbility: hidden,
  stats: garchompStats,
  spriteUrl: 'https://champions.test/$id.png',
);

/// Plantel de prueba.
final testPool = [
  _pokemon(
    'garchomp',
    'Garchomp',
    types: ['Dragon', 'Ground'],
    abilities: ['Sand Veil', 'Rough Skin'],
  ),
  _pokemon('mimikyu', 'Mimikyu', abilities: ['Disguise']),
  _pokemon(
    'raichualola',
    'Raichu',
    showdownName: 'Raichu-Alola',
    types: ['Electric', 'Psychic'],
    abilities: ['Surge Surfer'],
  ),
];

/// Datos de Champions guardados el 27-nov-2026.
final testInfo = ChampionsInfo(
  dataVersion: '20261127113551736',
  generatedAt: DateTime.utc(2026, 11, 27, 11, 35),
  fetchedAt: DateTime.utc(2026, 11, 27, 12),
  defaultSeason: 'Current',
);

/// Repositorio de Champions con el plantel de prueba y movimientos de Garchomp.
FakeChampionsRepository testChampions() => FakeChampionsRepository(
  pool: testPool,
  info: testInfo,
  learnsets: {
    'garchomp': [
      'Earthquake',
      'Protect',
      'Rock Slide',
      'Dragon Claw',
      'Double-Edge',
    ],
    'mimikyu': ['Shadow Claw', 'Play Rough'],
  },
);

/// Lo que devuelve [pumpTeamBuilder].
class TeamBuilderHost {
  TeamBuilderHost({
    required this.db,
    required this.champions,
    required this.container,
    required this.router,
  });

  final AppDatabase db;
  final FakeChampionsRepository champions;
  final ProviderContainer container;
  final GoRouter router;
}

/// Monta el Team Builder con sus rutas reales sobre una base en memoria y un
/// repositorio de Champions falso, sin red. [genderRates] son las tasas de
/// género; sin ellas, todos los Pokémon son mitad y mitad.
Future<TeamBuilderHost> pumpTeamBuilder(
  WidgetTester tester, {
  String location = AppRoutes.teamBuilder,
  FakeChampionsRepository? champions,
  GenderRates genderRates = GenderRates.empty,
  Size size = const Size(390, 1000),
  double textScale = 1,
}) async {
  useScreen(tester, size, textScale: textScale);
  final db = createTestDatabase();
  addTearDown(db.close);
  final repository = champions ?? testChampions();
  final router = GoRouter(
    initialLocation: location,
    routes: [
      GoRoute(
        path: AppRoutes.teamBuilder,
        builder: (context, state) => _frame(const TeamBuilderPage()),
        routes: [
          GoRoute(
            path: AppRoutes.teamEditorChild,
            builder: (context, state) => _frame(
              TeamEditorPage(
                teamId: state.pathParameters['id']!,
                format: state.uri.queryParameters['format'],
              ),
            ),
            routes: [teamMemberRoute(wrap: _frame)],
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  final scope = ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(db),
      championsRepositoryProvider.overrideWithValue(repository),
      regulationProvider.overrideWith((ref) => Regulation.standard),
      genderRatesProvider.overrideWith((ref) => genderRates),
      imageCacheManagerProvider.overrideWithValue(FakeImageCache()),
      shareTextProvider.overrideWithValue(
        (text) async => sharedTexts.add(text),
      ),
    ],
    child: MaterialApp.router(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('es'),
      routerConfig: router,
      theme: RegiThemes.build(RegiVariant.regirock, Brightness.light),
    ),
  );
  sharedTexts.clear();
  await tester.pumpWidget(scope);
  await tester.pumpAndSettle();
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  return TeamBuilderHost(
    db: db,
    champions: repository,
    container: container,
    router: router,
  );
}

/// Textos que la app mandó compartir.
final sharedTexts = <String>[];

/// Desmonta la app y deja pasar el cierre de los flujos de Drift, para que no
/// quede ningún temporizador pendiente.
Future<void> disposeTeamBuilder(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
}

/// La pantalla con la barra inferior de la carcasa; «Inicio» vuelve a la lista
/// de equipos.
Widget _frame(Widget page) =>
    shellBarFrame(page, homeLocation: AppRoutes.teamBuilder);
