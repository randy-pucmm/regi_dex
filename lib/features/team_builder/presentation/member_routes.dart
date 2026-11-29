import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import 'member_editor_page.dart';
import 'member_pokemon_page.dart';
import 'member_scaffold.dart';
import 'member_train_pages.dart';

MemberArgs _args(GoRouterState state) => MemberArgs(
  teamId: state.pathParameters['id']!,
  slot: int.tryParse(state.pathParameters['slot']!) ?? 0,
  format: state.uri.queryParameters['format'],
);

/// La ruta de un miembro y las vistas que cuelgan de ella: el resumen, «Pokémon»
/// y «Entrenar» con sus cinco vistas. Va como hija de la ruta del editor de
/// equipo. [wrap] envuelve cada pantalla (la app la deja tal cual; las pruebas
/// le ponen la barra inferior).
GoRoute teamMemberRoute({Widget Function(Widget page)? wrap}) {
  Widget w(Widget page) => wrap == null ? page : wrap(page);
  GoRoute leaf(String path, Widget Function(MemberArgs args) page) =>
      GoRoute(path: path, builder: (context, state) => w(page(_args(state))));
  return GoRoute(
    path: AppRoutes.teamMemberChild,
    builder: (context, state) {
      final args = _args(state);
      return w(
        MemberEditorPage(
          teamId: args.teamId,
          slot: args.slot,
          format: args.format,
        ),
      );
    },
    routes: [
      leaf(AppRoutes.memberPokemonChild, (a) => MemberPokemonPage(args: a)),
      GoRoute(
        path: AppRoutes.memberTrainChild,
        builder: (context, state) => w(MemberTrainPage(args: _args(state))),
        routes: [
          leaf(AppRoutes.trainAbilityChild, (a) => TrainAbilityPage(args: a)),
          leaf(AppRoutes.trainItemChild, (a) => TrainItemPage(args: a)),
          leaf(AppRoutes.trainNatureChild, (a) => TrainNaturePage(args: a)),
          leaf(AppRoutes.trainMovesChild, (a) => TrainMovesPage(args: a)),
          leaf(AppRoutes.trainStatsChild, (a) => TrainStatsPage(args: a)),
        ],
      ),
    ],
  );
}
