import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/favorites/presentation/favorites_page.dart';
import '../features/pokemon/domain/pokemon.dart';
import '../features/pokemon/presentation/catalog_page.dart';
import '../features/pokemon/presentation/pokemon_detail_page.dart';
import '../features/team_builder/presentation/member_editor_page.dart';
import '../features/team_builder/presentation/team_builder_page.dart';
import '../features/team_builder/presentation/team_editor_page.dart';
import '../features/trivia/presentation/trivia_page.dart';
import 'app_shell.dart';
import 'home_page.dart';
import 'routes.dart';
import 'unfocus_on_navigate.dart';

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
            builder: (context, state) => const CatalogPage(),
          ),
          GoRoute(
            path: AppRoutes.pokemonPattern,
            // go_router 18 no reconoce el MaterialApp de Flutter y usa páginas
            // sin transición, con las que el Hero no se anima.
            pageBuilder: (context, state) => MaterialPage<void>(
              key: state.pageKey,
              child: PokemonDetailPage(
                id: int.parse(state.pathParameters['id']!),
                preview: state.extra as Pokemon?,
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.favorites,
            builder: (context, state) => const FavoritesPage(),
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
                routes: [
                  GoRoute(
                    path: AppRoutes.teamMemberChild,
                    builder: (context, state) => MemberEditorPage(
                      teamId: state.pathParameters['id']!,
                      slot: int.tryParse(state.pathParameters['slot']!) ?? 0,
                      format: state.uri.queryParameters['format'],
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.trivia,
            builder: (context, state) => const TriviaPage(),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
