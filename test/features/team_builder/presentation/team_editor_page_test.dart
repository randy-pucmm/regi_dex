import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/routes.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/presentation/team_builder_page.dart';
import 'package:regi_dex/features/team_builder/presentation/team_draft.dart';
import 'package:regi_dex/ui/components/cached_sprite.dart';
import 'package:regi_dex/ui/components/hex_choice.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';

import 'team_builder_test_host.dart';

/// Botón de la barra inferior con esa etiqueta.
Finder _bar(String label) => find.widgetWithText(ShellBarButton, label);

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<ShellBarButton>(_bar(label)).onPressed != null;

/// Opción de una ventana (los botones hexagonales muestran el texto en
/// mayúsculas).
Finder _option(String label) =>
    find.widgetWithText(HexChoice, label.toUpperCase());

Future<int> _save(TeamBuilderHost host, Team team) =>
    host.container.read(teamRepositoryProvider).save(team);

Team _team(
  String name, {
  List<TeamMember> members = const [],
  TeamFormat format = TeamFormat.doubles,
}) => Team(name: name, format: format, regulationId: 'M-B', members: members);

const _newKey = (id: null, format: TeamFormat.doubles);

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

Future<void> _openSaved(
  WidgetTester tester,
  TeamBuilderHost host,
  int id,
) async {
  host.router.push(AppRoutes.teamEditor(id));
  await tester.pumpAndSettle();
}

Future<void> _addFromPicker(WidgetTester tester, String name) async {
  await tester.tap(_bar('Agregar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name).last);
  await tester.pumpAndSettle();
}

/// Pone el nombre desde la ventana «Editar».
Future<void> _rename(WidgetTester tester, String name) async {
  await tester.tap(_bar('Editar'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.widgetWithText(TextField, 'Nombre del equipo'),
    name,
  );
  await tester.tap(_option('Aceptar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('un equipo nuevo empieza vacío y solo muestra a los miembros', (
    tester,
  ) async {
    await _openNew(tester);

    expect(find.text('Miembros (0 de 6)'), findsOneWidget);
    expect(find.textContaining('Aún no hay Pokémon'), findsOneWidget);
    // Sin título, campo de nombre ni selector de formato en la página.
    expect(find.text('Nuevo equipo'), findsNothing);
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(SegmentedButton<TeamFormat>), findsNothing);
    expect(find.text('Sin guardar'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets(
    'las acciones están en la barra: Agregar y Guardar | Inicio | Editar y Exportar',
    (tester) async {
      await _openNew(tester);

      final add = tester.getCenter(_bar('Agregar')).dx;
      final save = tester.getCenter(_bar('Guardar')).dx;
      final home = tester.getCenter(find.byType(ShellHomeButton)).dx;
      final edit = tester.getCenter(_bar('Editar')).dx;
      final export = tester.getCenter(_bar('Exportar')).dx;
      expect(add, lessThan(save));
      expect(save, lessThan(home));
      expect(home, lessThan(edit));
      expect(edit, lessThan(export));
      expect(_enabled(tester, 'Agregar'), isTrue);
      expect(_enabled(tester, 'Guardar'), isTrue);
      expect(_enabled(tester, 'Editar'), isTrue);
      expect(_enabled(tester, 'Exportar'), isFalse);
      await disposeTeamBuilder(tester);
    },
  );

  testWidgets(
    'agregar un Pokémon lo pone en el equipo con su primera habilidad',
    (tester) async {
      final host = await _openNew(tester);

      await _addFromPicker(tester, 'Garchomp');

      expect(find.text('Miembros (1 de 6)'), findsOneWidget);
      expect(find.text('Garchomp'), findsOneWidget);
      expect(find.text('Sin objeto'), findsOneWidget);
      final draft = host.container.read(teamDraftProvider(_newKey));
      expect(draft.value?.team.members.single.ability, 'Sand Veil');
      expect(_enabled(tester, 'Exportar'), isTrue);
      await disposeTeamBuilder(tester);
    },
  );

  testWidgets('el buscador del selector filtra por nombre', (tester) async {
    await _openNew(tester);
    await tester.tap(_bar('Agregar'));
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

  group('Editar', () {
    testWidgets('cambia el nombre y se ve en el encabezado', (tester) async {
      final host = await _openNew(tester);
      expect(find.textContaining('Sin nombre · Dobles'), findsOneWidget);

      await _rename(tester, 'Mi equipo');

      expect(find.textContaining('Mi equipo · Dobles'), findsOneWidget);
      expect(
        host.container.read(teamDraftProvider(_newKey)).value?.team.name,
        'Mi equipo',
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('cambia el formato a Singles', (tester) async {
      final host = await _openNew(tester);

      await tester.tap(_bar('Editar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SINGLES'));
      await tester.pumpAndSettle();
      await tester.tap(_option('Aceptar'));
      await tester.pumpAndSettle();

      expect(
        host.container.read(teamDraftProvider(_newKey)).value?.team.format,
        TeamFormat.singles,
      );
      expect(find.textContaining('Singles'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Cancelar» no cambia nada', (tester) async {
      final host = await _openNew(tester);

      await tester.tap(_bar('Editar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre del equipo'),
        'No debe quedar',
      );
      await tester.tap(_option('Cancelar'));
      await tester.pumpAndSettle();

      expect(
        host.container.read(teamDraftProvider(_newKey)).value?.team.name,
        isEmpty,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('no abre el teclado por sí sola', (tester) async {
      await _openNew(tester);

      await tester.tap(_bar('Editar'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isFalse);
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      await disposeTeamBuilder(tester);
    });
  });

  group('Guardar', () {
    testWidgets('con nombre y un equipo válido se guarda en la base', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _rename(tester, 'Mi equipo');
      await _addFromPicker(tester, 'Garchomp');
      await _addFromPicker(tester, 'Mimikyu');
      expect(_enabled(tester, 'Guardar'), isTrue);

      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Guardado'), findsOneWidget);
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

    testWidgets('sin nombre abre «Editar» y no guarda hasta tenerlo', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Mimikyu');

      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('EDITAR EQUIPO'), findsOneWidget);
      await tester.tap(_option('Cancelar'));
      await tester.pumpAndSettle();

      expect(
        await host.container.read(teamRepositoryProvider).watchTeams().first,
        isEmpty,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('sin nombre: al poner uno en «Editar» continúa y guarda', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Mimikyu');

      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Nombre del equipo'),
        'Ahora sí',
      );
      await tester.tap(_option('Aceptar'));
      await tester.pumpAndSettle();

      final saved = await host.container
          .read(teamRepositoryProvider)
          .watchTeams()
          .first;
      expect(saved.single.name, 'Ahora sí');
      await disposeTeamBuilder(tester);
    });

    testWidgets('guardar dos veces actualiza el mismo equipo', (tester) async {
      final host = await _openNew(tester);
      await _rename(tester, 'Uno');
      await _addFromPicker(tester, 'Garchomp');
      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();

      await _addFromPicker(tester, 'Mimikyu');
      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();

      final saved = await host.container
          .read(teamRepositoryProvider)
          .watchTeams()
          .first;
      expect(saved, hasLength(1));
      expect(saved.single.members, hasLength(2));
      await disposeTeamBuilder(tester);
    });

    testWidgets('un equipo guardado solo se puede guardar si cambió', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(
        host,
        _team(
          'Existente',
          members: const [
            TeamMember(showdownId: 'mimikyu', ability: 'Disguise'),
          ],
        ),
      );
      await _openSaved(tester, host, id);
      expect(_enabled(tester, 'Guardar'), isFalse);
      expect(find.text('Guardado'), findsOneWidget);

      await _rename(tester, 'Renombrado');

      expect(_enabled(tester, 'Guardar'), isTrue);
      expect(find.text('Sin guardar'), findsOneWidget);
      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();
      final saved = await host.container
          .read(teamRepositoryProvider)
          .getTeam(id);
      expect(saved?.name, 'Renombrado');
      await disposeTeamBuilder(tester);
    });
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

  testWidgets('con 6 miembros «Agregar» queda deshabilitado', (tester) async {
    final host = await pumpTeamBuilder(tester);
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
    await _openSaved(tester, host, id);

    expect(find.text('Miembros (6 de 6)'), findsOneWidget);
    expect(_enabled(tester, 'Agregar'), isFalse);
    await disposeTeamBuilder(tester);
  });

  testWidgets('la tarjeta muestra el apodo y la especie debajo', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    final id = await _save(
      host,
      _team(
        'Con apodo',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            nickname: 'Rocky',
            ability: 'Rough Skin',
            item: 'Life Orb',
          ),
        ],
      ),
    );
    await _openSaved(tester, host, id);

    expect(find.text('Rocky'), findsOneWidget);
    expect(find.text('Garchomp · Life Orb'), findsOneWidget);
    // El sprite del objeto sale en la tarjeta; sin objeto no hay sprite.
    expect(
      tester.widget<CachedSprite>(find.byType(CachedSprite)).url,
      endsWith('/items/life-orb.png'),
    );
    await disposeTeamBuilder(tester);
  });

  testWidgets('un miembro sin objeto no muestra sprite de objeto', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    final id = await _save(
      host,
      _team('Sin objeto', members: const [TeamMember(showdownId: 'mimikyu')]),
    );
    await _openSaved(tester, host, id);

    expect(find.byType(CachedSprite), findsNothing);
    await disposeTeamBuilder(tester);
  });

  testWidgets('solo se desplazan los miembros; el encabezado queda fijo', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester, size: const Size(390, 420));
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
    await _openSaved(tester, host, id);
    final header = find.text('Miembros (6 de 6)');
    final before = tester.getTopLeft(header);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(header), before);
    expect(find.byType(ListView), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  group('problemas del equipo (RF-TB-06)', () {
    testWidgets(
      'Guardar y Exportar con SP de más listan los problemas en una ventana',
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
        await _openSaved(tester, host, id);
        // La tarjeta cuenta los problemas del miembro.
        expect(find.textContaining('2 problemas'), findsOneWidget);
        await tester.tap(_bar('Exportar'));
        await tester.pumpAndSettle();

        expect(find.text('PROBLEMAS DEL EQUIPO'), findsOneWidget);
        expect(find.textContaining('para poder exportar'), findsOneWidget);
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
        expect(find.text('Exportar equipo'), findsNothing);
        await tester.tap(_option('Entendido'));
        await tester.pumpAndSettle();

        // Guardar tampoco guarda: solo cambia lo sin guardar.
        await _rename(tester, 'Roto 2');
        await tester.tap(_bar('Guardar'));
        await tester.pumpAndSettle();
        expect(find.textContaining('para poder guardar'), findsOneWidget);
        await tester.tap(_option('Entendido'));
        await tester.pumpAndSettle();
        expect(
          (await host.container.read(teamRepositoryProvider).getTeam(id))?.name,
          'Roto',
        );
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
      await _openSaved(tester, host, id);
      await tester.tap(_bar('Exportar'));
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
      await _openSaved(tester, host, id);
      await tester.tap(_bar('Exportar'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Miembro 1 (missingno): No está en el plantel de la regulación.',
        ),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('un equipo válido exporta sin ventana de problemas', (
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
      await _openSaved(tester, host, id);

      await tester.tap(_bar('Exportar'));
      await tester.pumpAndSettle();

      expect(find.text('PROBLEMAS DEL EQUIPO'), findsNothing);
      expect(find.textContaining('=== [Doubles] Bien ==='), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('Exportar sin nombre abre «Editar» primero', (tester) async {
    final host = await pumpTeamBuilder(tester);
    final id = await _save(
      host,
      _team(
        '',
        members: const [TeamMember(showdownId: 'mimikyu', ability: 'Disguise')],
      ),
    );
    await _openSaved(tester, host, id);

    await tester.tap(_bar('Exportar'));
    await tester.pumpAndSettle();

    expect(find.text('EDITAR EQUIPO'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('un equipo que no existe muestra un aviso y permite volver', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    host.router.push(AppRoutes.teamEditor(999));
    await tester.pumpAndSettle();

    expect(find.text('No se encontró el equipo.'), findsOneWidget);
    await tester.tap(find.text('VOLVER'));
    await tester.pumpAndSettle();
    expect(find.byType(TeamBuilderPage), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  group('salir con cambios sin guardar', () {
    testWidgets('sin cambios se sale directamente', (tester) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(host, _team('Quieto'));
      await _openSaved(tester, host, id);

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

      expect(find.text('Miembros (1 de 6)'), findsOneWidget);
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

    testWidgets('la flecha de volver con cambios también pregunta', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Garchomp');

      // «Seguir editando» se queda en el equipo, con sus cambios.
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      expect(find.text('CAMBIOS SIN GUARDAR'), findsOneWidget);
      await tester.tap(find.text('SEGUIR EDITANDO'));
      await tester.pumpAndSettle();
      expect(find.text('CAMBIOS SIN GUARDAR'), findsNothing);
      expect(find.text('Miembros (1 de 6)'), findsOneWidget);
      expect(host.router.state.uri.path, '/team-builder/new');

      // «Descartar cambios» vuelve a la lista sin guardar.
      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DESCARTAR CAMBIOS'));
      await tester.pumpAndSettle();
      expect(find.byType(TeamBuilderPage), findsOneWidget);
      expect(host.router.state.uri.path, AppRoutes.teamBuilder);
      expect(
        await host.container.read(teamRepositoryProvider).watchTeams().first,
        isEmpty,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('la flecha de volver pregunta también en un equipo guardado', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(host, _team('Quieto'));
      await _openSaved(tester, host, id);
      await _addFromPicker(tester, 'Garchomp');

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      expect(find.text('CAMBIOS SIN GUARDAR'), findsOneWidget);
      expect(host.router.state.uri.path, AppRoutes.teamEditor(id));
      await tester.tap(find.text('SEGUIR EDITANDO'));
      await tester.pumpAndSettle();
      await disposeTeamBuilder(tester);
    });

    testWidgets('con todo guardado, la flecha de volver ya no pregunta', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _rename(tester, 'Mi equipo');
      await _addFromPicker(tester, 'Garchomp');
      await _addFromPicker(tester, 'Mimikyu');
      await tester.tap(_bar('Guardar'));
      await tester.pumpAndSettle();
      expect(find.text('Guardado'), findsOneWidget);

      await tester.tap(find.byTooltip('Volver'));
      await tester.pumpAndSettle();

      expect(find.text('CAMBIOS SIN GUARDAR'), findsNothing);
      expect(host.router.state.uri.path, AppRoutes.teamBuilder);
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Inicio» con cambios también pregunta antes de salir', (
      tester,
    ) async {
      final host = await _openNew(tester);
      await _addFromPicker(tester, 'Garchomp');

      await tester.tap(find.byType(ShellHomeButton));
      await tester.pumpAndSettle();
      expect(find.text('CAMBIOS SIN GUARDAR'), findsOneWidget);
      await tester.tap(find.text('SEGUIR EDITANDO'));
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, '/team-builder/new');

      await tester.tap(find.byType(ShellHomeButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DESCARTAR CAMBIOS'));
      await tester.pumpAndSettle();
      expect(host.router.state.uri.path, AppRoutes.teamBuilder);
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Inicio» sin cambios sale directamente', (tester) async {
      final host = await pumpTeamBuilder(tester);
      final id = await _save(host, _team('Quieto'));
      await _openSaved(tester, host, id);

      await tester.tap(find.byType(ShellHomeButton));
      await tester.pumpAndSettle();

      expect(find.text('CAMBIOS SIN GUARDAR'), findsNothing);
      expect(host.router.state.uri.path, AppRoutes.teamBuilder);
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('cabe a 320 de ancho con el texto al 200 % sin desbordar', (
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
            nickname: 'Un apodo largo',
            item: 'Un objeto con un nombre larguísimo',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
            points: StatPoints(attack: 40),
          ),
        ],
      ),
    );
    await _openSaved(tester, host, id);

    expect(tester.takeException(), isNull);
    expect(find.text('Un apodo largo'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });
}
