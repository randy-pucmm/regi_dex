import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/favorites/presentation/favorites_page.dart';
import '../features/pokemon/domain/pokemon.dart';
import '../features/pokemon/presentation/catalog_page.dart';
import '../features/pokemon/presentation/pokemon_detail_page.dart';
import '../features/team_builder/presentation/member_routes.dart';
import '../features/team_builder/presentation/team_builder_page.dart';
import '../features/team_builder/presentation/team_editor_page.dart';
import '../features/trivia/presentation/trivia_page.dart';
import '../ui/themes/regi_theme.dart';
import 'app_shell.dart';
import 'home_page.dart';
import 'routes.dart';
import 'unfocus_on_navigate.dart';

/// go_router 18 no reconoce el MaterialApp de Flutter y usa páginas sin
/// transición, con las que además el Hero no se anima. El fondo va dentro de la
/// página para que entre junto con el contenido.
Page<void> _page(GoRouterState state, Widget child) => MaterialPage<void>(
  key: state.pageKey,
  child: Builder(
    builder: (context) =>
        ColoredBox(color: RegiTheme.of(context).screen, child: child),
  ),
);

/// Router raíz: un shell común y Inicio como pantalla de entrada.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [UnfocusOnNavigate()],
    routes: [
      ShellRoute(
        observers: [UnfocusOnNavigate()],
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.catalog,
            pageBuilder: (context, state) => _page(state, const CatalogPage()),
          ),
          GoRoute(
            path: AppRoutes.pokemonPattern,
            pageBuilder: (context, state) => _page(
              state,
              PokemonDetailPage(
                id: int.parse(state.pathParameters['id']!),
                preview: state.extra as Pokemon?,
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.favorites,
            pageBuilder: (context, state) =>
                _page(state, const FavoritesPage()),
          ),
          GoRoute(
            path: AppRoutes.teamBuilder,
            builder: (context, state) => const TeamBuilderPage(),
            routes: [
              GoRoute(
                path: AppRoutes.teamEditorChild,
                builder: (context, state) => TeamEditorPage(
                  teamId: state.pathParameters['id']!,
                  format: state.uri.queryParameters['format'],
                ),
                routes: [teamMemberRoute()],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.trivia,
            pageBuilder: (context, state) => _page(state, const TriviaPage()),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
