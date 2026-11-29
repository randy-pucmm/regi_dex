import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/routes.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/presentation/team_draft.dart';
import 'package:regi_dex/features/team_builder/presentation/team_builder_page.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';

import 'team_builder_test_host.dart';

Finder _hex(String label) =>
    find.widgetWithText(HexButton, label.toUpperCase());

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<HexButton>(_hex(label)).onPressed != null;

Future<int> _save(TeamBuilderHost host, Team team) =>
    host.container.read(teamRepositoryProvider).save(team);

Team _team(
  String name, {
  List<TeamMember> members = const [],
  TeamFormat format = TeamFormat.doubles,
}) => Team(name: name, format: format, regulationId: 'M-B', members: members);

/// Abre el editor de un equipo nuevo desde la lista.
Future<TeamBuilderHost> _openNew(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
  double textScale = 1,
}) async {
  final host = await pumpTeamBuilder(tester, size: size, textScale: textScale);
  host.router.push(AppRoutes.newTeam('Doubles'));
  await tester.pumpAndSettle();
  return host;
}

Future<void> _addFromPicker(WidgetTester tester, String name) async {
  await tester.tap(_hex('Agregar Pokémon'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('un equipo nuevo empieza vacío y no se puede guardar', (
    tester,
  ) async {
    await _openNew(tester);

    expect(find.text('Nuevo equipo'), findsOneWidget);
    expect(find.text('Aún no hay Pokémon en este equipo.'), findsOneWidget);
    expect(find.text('Miembros (0 de 6)'), findsOneWidget);
    expect(_enabled(tester, 'Guardar'), isFalse);
    expect(_enabled(tester, 'Exportar'), isFalse);
    expect(
      find.text('Ponle un nombre al equipo para guardarlo.'),
      findsOneWidget,
    );
    await disposeTeamBuilder(tester);
  });

  testWidgets(
    'agregar un Pokémon lo pone en el equipo con su primera habilidad',
    (tester) async {
      final host = await _openNew(tester);

      await _addFromPicker(tester, 'Garchomp');

      expect(find.text('Miembros (1 de 6)'), findsOneWidget);
      expect(find.text('Garchomp'), findsOneWidget);
      expect(find.textContaining('Sand Veil · Sin objeto'), findsOneWidget);
      final draft = host.container.read(
        teamDraftProvider((id: null, format: TeamFormat.doubles)),
      );
      expect(draft.value?.team.members.single.ability, 'Sand Veil');
      await disposeTeamBuilder(tester);
    },
  );

  testWidgets('el buscador del selector filtra por nombre', (tester) async {
    await _openNew(tester);
    await tester.tap(_hex('Agregar Pokémon'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Buscar Pokémon'),
      'mim',
    );
    await tester.pumpAndSettle();
    expect(find.text('Mimikyu'), findsOneWidget);
    expect(find.text('Garchomp'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Buscar Pokémon'),
      'zzz',
    );
    await tester.pumpAndSettle();
    expect(find.text('Ningún Pokémon coincide.'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('con nombre y un equipo válido se guarda en la base', (
    tester,
  ) async {
    final host = await _openNew(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del equipo'),
      'Mi equipo',
    );
    await _addFromPicker(tester, 'Garchomp');
    await _addFromPicker(tester, 'Mimikyu');
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'Guardar'), isTrue);

    await tester.tap(_hex('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Equipo guardado.'), findsOneWidget);
    final saved = await host.container
        .read(teamRepositoryProvider)
        .watchTeams()
        .first;
    expect(saved.single.name, 'Mi equipo');
    expect(saved.single.format, TeamFormat.doubles);
    expect(saved.single.members.map((m) => m.showdownId), [
      'garchomp',
      'mimikyu',
    ]);
    // Ya sin cambios pendientes.
    expect(_enabled(tester, 'Guardar'), isFalse);
    await disposeTeamBuilder(tester);
  });

  testWidgets('guardar dos veces actualiza el mismo equipo', (tester) async {
    final host = await _openNew(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del equipo'),
      'Uno',
    );
    await _addFromPicker(tester, 'Garchomp');
    await tester.tap(_hex('Guardar'));
    await tester.pumpAndSettle();

    await _addFromPicker(tester, 'Mimikyu');
    await tester.tap(_hex('Guardar'));
    await tester.pumpAndSettle();

    final saved = await host.container
        .read(teamRepositoryProvider)
        .watchTeams()
        .first;
    expect(saved, hasLength(1));
    expect(saved.single.members, hasLength(2));
    await disposeTeamBuilder(tester);
  });

  testWidgets('un equipo guardado solo se puede guardar de nuevo si cambió', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    final id = await _save(
      host,
      _team(
        'Existente',
        members: const [TeamMember(showdownId: 'mimikyu', ability: 'Disguise')],
      ),
    );
    host.router.push(AppRoutes.teamEditor(id));
    await tester.pumpAndSettle();
    expect(_enabled(tester, 'Guardar'), isFalse);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del equipo'),
      'Renombrado',
    );
    await tester.pumpAndSettle();

    expect(_enabled(tester, 'Guardar'), isTrue);
    await tester.tap(_hex('Guardar'));
    await tester.pumpAndSettle();
    final saved = await host.container.read(teamRepositoryProvider).getTeam(id);
    expect(saved?.name, 'Renombrado');
    await disposeTeamBuilder(tester);
  });

  testWidgets('quitar un miembro lo saca del equipo', (tester) async {
    await _openNew(tester);
    await _addFromPicker(tester, 'Garchomp');
    await _addFromPicker(tester, 'Mimikyu');

    await tester.tap(find.byTooltip('Quitar a Garchomp'));
    await tester.pumpAndSettle();

    expect(find.text('Miembros (1 de 6)'), findsOneWidget);
    expect(find.text('Garchomp'), findsNothing);
    expect(find.text('Mimikyu'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('con 6 miembros no deja agregar más y lo explica', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester, size: const Size(390, 2400));
    final id = await _save(
      host,
      _team(
        'Lleno',
        members: [
          for (var i = 0; i < 6; i++)
            TeamMember(showdownId: i.isEven ? 'garchomp' : 'mimikyu'),
        ],
      ),
    );
    host.router.push(AppRoutes.teamEditor(id));
    await tester.pumpAndSettle();

    expect(find.text('Miembros (6 de 6)'), findsOneWidget);
    expect(_enabled(tester, 'Agregar Pokémon'), isFalse);
    expect(
      find.text('El equipo ya tiene el máximo de 6 Pokémon.'),
      findsOneWidget,
    );
    await disposeTeamBuilder(tester);
  });

  group('problemas del equipo (RF-TB-06)', () {
    testWidgets(
      'un equipo con SP de más lista el problema y bloquea guardar y exportar',
      (tester) async {
        final host = await pumpTeamBuilder(tester);
        final id = await _save(
          host,
          _team(
            'Roto',
            members: const [
              TeamMember(
                showdownId: 'garchomp',
                ability: 'Rough Skin',
                points: StatPoints(attack: 33, hp: 32, speed: 32),
              ),
            ],
          ),
        );
        host.router.push(AppRoutes.teamEditor(id));
        await tester.pumpAndSettle();

        expect(find.text('Problemas del equipo'), findsOneWidget);
        expect(
          find.text(
            'Miembro 1 (Garchomp): 33 SP en Ataque: cada estadística admite de 0 a 32.',
          ),
          findsOneWidget,
        );
        expect(
          find.text(
            'Miembro 1 (Garchomp): Reparte 97 SP y el máximo en total es 66.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('2 problemas'), findsWidgets);
        expect(_enabled(tester, 'Guardar'), isFalse);
        expect(_enabled(tester, 'Exportar'), isFalse);
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('dos miembros de la misma especie incumplen la cláusula', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(
        host,
        _team(
          'Repetido',
          members: const [
            TeamMember(showdownId: 'mimikyu', ability: 'Disguise'),
            TeamMember(showdownId: 'mimikyu', ability: 'Disguise'),
          ],
        ),
      );
      host.router.push(AppRoutes.teamEditor(id));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Miembro 2 (Mimikyu): Cláusula de especie: ya hay uno en el miembro 1.',
        ),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('un Pokémon que ya no está en el plantel se señala', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(
        host,
        _team('Viejo', members: const [TeamMember(showdownId: 'missingno')]),
      );
      host.router.push(AppRoutes.teamEditor(id));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Miembro 1 (missingno): No está en el plantel de la regulación.',
        ),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('un equipo válido no muestra el recuadro de problemas', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(
        host,
        _team(
          'Bien',
          members: const [
            TeamMember(showdownId: 'mimikyu', ability: 'Disguise'),
          ],
        ),
      );
      host.router.push(AppRoutes.teamEditor(id));
      await tester.pumpAndSettle();

      expect(find.text('Problemas del equipo'), findsNothing);
      expect(_enabled(tester, 'Exportar'), isTrue);
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('el formato se puede cambiar y queda en el borrador', (
    tester,
  ) async {
    final host = await _openNew(tester);

    await tester.tap(find.text('Singles'));
    await tester.pumpAndSettle();

    final draft = host.container.read(
      teamDraftProvider((id: null, format: TeamFormat.doubles)),
    );
    expect(draft.value?.team.format, TeamFormat.singles);
    await disposeTeamBuilder(tester);
  });

  testWidgets('Exportar abre el texto de Showdown del equipo en edición', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    final id = await _save(
      host,
      _team(
        'Bien',
        members: const [TeamMember(showdownId: 'mimikyu', ability: 'Disguise')],
      ),
    );
    host.router.push(AppRoutes.teamEditor(id));
    await tester.pumpAndSettle();

    await tester.tap(_hex('Exportar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('=== [Doubles] Bien ==='), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('un equipo que no existe muestra un aviso y permite volver', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    host.router.push(AppRoutes.teamEditor(999));
    await tester.pumpAndSettle();

    expect(find.text('No se encontró el equipo.'), findsOneWidget);
    await tester.tap(_hex('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(TeamBuilderPage), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  group('salir con cambios sin guardar', () {
    testWidgets('sin cambios se sale directamente', (tester) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(host, _team('Quieto'));
      host.router.push(AppRoutes.teamEditor(id));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      expect(find.text('CAMBIOS SIN GUARDAR'), findsNothing);
      expect(find.byType(TeamBuilderPage), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('con cambios pregunta y «Seguir editando» se queda', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Garchomp');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('CAMBIOS SIN GUARDAR'), findsOneWidget);
      await tester.tap(find.text('SEGUIR EDITANDO'));
      await tester.pumpAndSettle();

      expect(find.text('Nuevo equipo'), findsOneWidget);
      expect(host.router.state.uri.path, '/team-builder/new');
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Descartar cambios» sale sin guardar', (tester) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Garchomp');

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('DESCARTAR CAMBIOS'));
      await tester.pumpAndSettle();

      expect(find.byType(TeamBuilderPage), findsOneWidget);
      expect(
        await host.container.read(teamRepositoryProvider).watchTeams().first,
        isEmpty,
      );
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('cabe a 320 de ancho con el texto al 200 % y se desplaza', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(
      tester,
      size: const Size(320, 568),
      textScale: 2,
    );
    final id = await _save(
      host,
      _team(
        'Un equipo con un nombre largo',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Rough Skin',
            item: 'Un objeto con un nombre larguísimo',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
            points: StatPoints(attack: 40),
          ),
        ],
      ),
    );
    host.router.push(AppRoutes.teamEditor(id));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('EXPORTAR'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    await disposeTeamBuilder(tester);
  });
}
