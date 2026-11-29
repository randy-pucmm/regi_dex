import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/presentation/team_tile.dart';
import 'package:regi_dex/ui/components/pokemon_image.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';

import '../fake_champions_repository.dart';
import 'team_builder_test_host.dart';

Future<int> _save(
  TeamBuilderHost host,
  String name, {
  TeamFormat format = TeamFormat.doubles,
  List<TeamMember> members = const [],
}) => host.container
    .read(teamRepositoryProvider)
    .save(
      Team(name: name, format: format, regulationId: 'M-B', members: members),
    );

Finder _bar(String label) => find.widgetWithText(ShellBarButton, label);

bool _enabled(WidgetTester tester, String label) =>
    tester.widget<ShellBarButton>(_bar(label)).onPressed != null;

void main() {
  group('sin equipos', () {
    testWidgets('explica cómo crear uno y no repite el título «Equipos»', (
      tester,
    ) async {
      await pumpTeamBuilder(tester);

      expect(find.textContaining('Aún no tienes equipos'), findsOneWidget);
      expect(find.textContaining('«Crear»'), findsOneWidget);
      expect(find.text('Equipos'), findsNothing);
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      '«Crear» e «Importar» están en la barra inferior, a los lados de Inicio',
      (tester) async {
        await pumpTeamBuilder(tester);

        final create = tester.getCenter(_bar('Crear')).dx;
        final home = tester.getCenter(find.text('Inicio')).dx;
        final import = tester.getCenter(_bar('Importar')).dx;
        expect(create, lessThan(home));
        expect(home, lessThan(import));
        expect(_enabled(tester, 'Crear'), isTrue);
        expect(_enabled(tester, 'Importar'), isTrue);
        // Ya no hay botones «Nuevo…» dentro de la pantalla.
        expect(find.text('NUEVO SINGLES'), findsNothing);
        expect(find.text('NUEVO DOBLES'), findsNothing);
        await disposeTeamBuilder(tester);
      },
    );
  });

  testWidgets('lista los equipos con su formato, su cuenta y sus miembros', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    await _save(
      host,
      'Equipo uno',
      members: const [
        TeamMember(showdownId: 'garchomp'),
        TeamMember(showdownId: 'mimikyu'),
      ],
    );
    await _save(host, 'Solo uno', format: TeamFormat.singles);
    await tester.pumpAndSettle();

    expect(find.text('Equipo uno'), findsOneWidget);
    expect(find.text('Dobles · 2 de 6 Pokémon'), findsOneWidget);
    expect(find.text('Solo uno'), findsOneWidget);
    expect(find.text('Singles · 0 de 6 Pokémon'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Equipo uno, Dobles · 2 de 6 Pokémon: Garchomp, Mimikyu',
      ),
      findsOneWidget,
    );
    await disposeTeamBuilder(tester);
  });

  group('tarjeta de cada equipo', () {
    testWidgets('ocupa todo el ancho de la lista', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Uno');
      await _save(
        host,
        'Dos',
        members: const [TeamMember(showdownId: 'garchomp')],
      );
      await tester.pumpAndSettle();

      final list = tester.getRect(find.byType(ListView));
      for (final tile in tester.widgetList(find.byType(TeamTile)).indexed) {
        final rect = tester.getRect(find.byType(TeamTile).at(tile.$1));
        expect(rect.left, list.left + 16, reason: 'tarjeta ${tile.$1}');
        expect(rect.right, list.right - 16, reason: 'tarjeta ${tile.$1}');
      }
      await disposeTeamBuilder(tester);
    });

    testWidgets('siempre muestra las 6 casillas, aunque estén vacías', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Vacío', members: const []);
      await _save(
        host,
        'Con dos',
        members: const [
          TeamMember(showdownId: 'garchomp'),
          TeamMember(showdownId: 'mimikyu'),
        ],
      );
      await _save(
        host,
        'Lleno',
        members: [
          for (final id in ['garchomp', 'mimikyu', 'raichualola'])
            TeamMember(showdownId: id),
          for (final id in ['garchomp', 'mimikyu', 'raichualola'])
            TeamMember(showdownId: id),
        ],
      );
      await tester.pumpAndSettle();

      for (final (name, filled) in [
        ('Vacío', 0),
        ('Con dos', 2),
        ('Lleno', 6),
      ]) {
        final tile = find.ancestor(
          of: find.text(name),
          matching: find.byType(TeamTile),
        );
        expect(
          find.descendant(of: tile, matching: find.byType(PokemonImage)),
          findsNWidgets(filled),
          reason: '$name: casillas con Pokémon',
        );
        expect(
          find.descendant(of: tile, matching: find.byType(EmptyTeamSlot)),
          findsNWidgets(6 - filled),
          reason: '$name: casillas vacías',
        );
      }
      await disposeTeamBuilder(tester);
    });

    testWidgets('todas las tarjetas miden lo mismo de alto y de ancho', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'A', members: const []);
      await _save(
        host,
        'Un equipo con un nombre larguísimo que no cabe en una sola línea',
        members: [
          for (final id in ['garchomp', 'mimikyu', 'raichualola'])
            TeamMember(showdownId: id),
        ],
      );
      await _save(
        host,
        'Singles lleno',
        format: TeamFormat.singles,
        members: [
          for (var i = 0; i < 6; i++) const TeamMember(showdownId: 'garchomp'),
        ],
      );
      await tester.pumpAndSettle();

      final sizes = {
        for (final i in List.generate(3, (i) => i))
          tester.getSize(find.byType(TeamTile).at(i)),
      };
      expect(sizes, hasLength(1), reason: '$sizes');
      expect(sizes.single.width, 358);
      await disposeTeamBuilder(tester);
    });

    testWidgets('con texto al 200 % siguen midiendo lo mismo entre sí', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(
        tester,
        size: const Size(320, 568),
        textScale: 2,
      );
      await _save(host, 'A', members: const []);
      await _save(
        host,
        'Un equipo con un nombre larguísimo que no cabe',
        members: [
          for (final id in ['garchomp', 'mimikyu']) TeamMember(showdownId: id),
        ],
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(TeamTile).at(0)),
        tester.getSize(find.byType(TeamTile).at(1)),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      'es compacta: no pasa de 96 dp de alto a tamaño de texto normal',
      (tester) async {
        final host = await pumpTeamBuilder(tester);
        await _save(
          host,
          'Uno',
          members: const [TeamMember(showdownId: 'garchomp')],
        );
        await tester.pumpAndSettle();

        expect(
          tester.getSize(find.byType(TeamTile)).height,
          lessThanOrEqualTo(96),
        );
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('el menú «⋮» queda dentro de la tarjeta', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Uno');
      await _save(
        host,
        'Dos',
        members: const [TeamMember(showdownId: 'garchomp')],
      );
      await tester.pumpAndSettle();

      for (final name in ['Uno', 'Dos']) {
        final tile = tester.getRect(
          find.ancestor(of: find.text(name), matching: find.byType(TeamTile)),
        );
        final menu = tester.getRect(find.byTooltip('Acciones de $name'));
        expect(tile.contains(menu.center), isTrue, reason: name);
        expect(menu.right, lessThanOrEqualTo(tile.right), reason: name);
        // Pegado al borde derecho de la tarjeta, no flotando en medio.
        expect(tile.right - menu.right, lessThan(24), reason: name);
        // Y no encima del texto.
        expect(menu.left, greaterThan(tester.getRect(find.text(name)).right));
      }
      await disposeTeamBuilder(tester);
    });

    testWidgets('con texto al 200 % la tarjeta y el menú siguen ordenados', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(
        tester,
        size: const Size(320, 568),
        textScale: 2,
      );
      await _save(host, 'Un equipo con nombre largo');
      await tester.pumpAndSettle();

      final tile = tester.getRect(find.byType(TeamTile));
      final menu = tester.getRect(
        find.byTooltip('Acciones de Un equipo con nombre largo'),
      );
      expect(tile.contains(menu.center), isTrue);
      expect(tester.takeException(), isNull);
      await disposeTeamBuilder(tester);
    });

    testWidgets('tocar cualquier punto de la tarjeta la abre', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Uno');
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.byType(TeamTile));

      // Cerca del borde izquierdo, donde antes no había nada tocable.
      await tester.tapAt(Offset(rect.left + 40, rect.center.dy));
      await tester.pumpAndSettle();

      expect(find.text('Editar equipo'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('filtros fijos arriba', () {
    testWidgets('al desplazar la lista los filtros no se mueven', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester, size: const Size(390, 600));
      for (var i = 1; i <= 14; i++) {
        await _save(host, 'Equipo $i');
      }
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(
        find.widgetWithText(ChoiceChip, 'Todos'),
      );
      final shownBefore = {
        for (final w in tester.widgetList<Text>(find.textContaining('Equipo ')))
          w.data,
      };

      await tester.drag(find.byType(ListView), const Offset(0, -800));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.widgetWithText(ChoiceChip, 'Todos')),
        before,
      );
      expect(find.widgetWithText(ChoiceChip, 'Dobles'), findsOneWidget);
      // La lista sí se movió: ya no se ven los mismos equipos.
      final after = {
        for (final w in tester.widgetList<Text>(find.textContaining('Equipo ')))
          w.data,
      };
      expect(after, isNot(equals(shownBefore)));
      await disposeTeamBuilder(tester);
    });

    testWidgets('lo único desplazable son los equipos', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Uno');
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(ChoiceChip),
          matching: find.byType(Scrollable),
        ),
        findsNothing,
      );
      expect(find.byType(ListView), findsOneWidget);
      expect(
        tester.getBottomLeft(find.widgetWithText(ChoiceChip, 'Todos')).dy,
        lessThan(tester.getTopLeft(find.text('Uno')).dy),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('el filtro muestra solo los equipos del formato elegido', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'De dobles');
      await _save(host, 'De singles', format: TeamFormat.singles);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Singles'));
      await tester.pumpAndSettle();
      expect(find.text('De singles'), findsOneWidget);
      expect(find.text('De dobles'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Dobles'));
      await tester.pumpAndSettle();
      expect(find.text('De dobles'), findsOneWidget);
      expect(find.text('De singles'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Todos'));
      await tester.pumpAndSettle();
      expect(find.text('De dobles'), findsOneWidget);
      expect(find.text('De singles'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('un formato sin equipos lo dice', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'De dobles');
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ChoiceChip, 'Singles'));
      await tester.pumpAndSettle();

      expect(find.text('No hay equipos de este formato.'), findsOneWidget);
      // Los filtros siguen a la vista aunque no haya equipos.
      expect(find.widgetWithText(ChoiceChip, 'Todos'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('«Crear»', () {
    testWidgets(
      'abre una ventana con Singles y Dobles, cada uno con icono y título',
      (tester) async {
        await pumpTeamBuilder(tester);

        await tester.tap(_bar('Crear'));
        await tester.pumpAndSettle();

        expect(find.text('NUEVO EQUIPO'), findsOneWidget);
        for (final (title, icon) in [
          ('SINGLES', Icons.person),
          ('DOBLES', Icons.people),
        ]) {
          final option = find.ancestor(
            of: find.text(title),
            matching: find.byType(InkWell),
          );
          expect(option, findsOneWidget, reason: title);
          expect(
            find.descendant(of: option, matching: find.byIcon(icon)),
            findsOneWidget,
            reason: title,
          );
        }
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('elegir Dobles abre el editor de un equipo nuevo de Dobles', (
      tester,
    ) async {
      await pumpTeamBuilder(tester);
      await tester.tap(_bar('Crear'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('DOBLES'));
      await tester.pumpAndSettle();

      expect(find.text('NUEVO EQUIPO'), findsNothing);
      expect(find.text('Nuevo equipo'), findsOneWidget);
      final selected = tester
          .widget<SegmentedButton<TeamFormat>>(
            find.byType(SegmentedButton<TeamFormat>),
          )
          .selected;
      expect(selected, {TeamFormat.doubles});
      await disposeTeamBuilder(tester);
    });

    testWidgets('elegir Singles abre el editor en Singles', (tester) async {
      await pumpTeamBuilder(tester);
      await tester.tap(_bar('Crear'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('SINGLES'));
      await tester.pumpAndSettle();

      final selected = tester
          .widget<SegmentedButton<TeamFormat>>(
            find.byType(SegmentedButton<TeamFormat>),
          )
          .selected;
      expect(selected, {TeamFormat.singles});
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Cancelar» cierra la ventana sin abrir nada', (tester) async {
      await pumpTeamBuilder(tester);
      await tester.tap(_bar('Crear'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('CANCELAR'));
      await tester.pumpAndSettle();

      expect(find.text('NUEVO EQUIPO'), findsNothing);
      expect(find.text('Nuevo equipo'), findsNothing);
      expect(find.textContaining('Aún no tienes equipos'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('la ventana cabe a 320 de ancho con el texto al 200 %', (
      tester,
    ) async {
      await pumpTeamBuilder(tester, size: const Size(320, 568), textScale: 2);

      await tester.tap(_bar('Crear'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('SINGLES'), findsOneWidget);
      expect(find.text('DOBLES'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('«Importar» abre la ventana para pegar el equipo', (
    tester,
  ) async {
    await pumpTeamBuilder(tester);

    await tester.tap(_bar('Importar'));
    await tester.pumpAndSettle();

    expect(find.text('IMPORTAR EQUIPO'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('tocar un equipo abre su editor con sus miembros', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    await _save(
      host,
      'Mi equipo',
      members: const [
        TeamMember(showdownId: 'garchomp', ability: 'Rough Skin'),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mi equipo'));
    await tester.pumpAndSettle();

    expect(find.text('Editar equipo'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Mi equipo'), findsOneWidget);
    expect(find.text('Garchomp'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  group('menú de cada equipo', () {
    Future<void> openMenu(WidgetTester tester, String team) async {
      await tester.tap(find.byTooltip('Acciones de $team'));
      await tester.pumpAndSettle();
    }

    testWidgets('Duplicar crea una copia', (tester) async {
      final host = await pumpTeamBuilder(tester);
      await _save(
        host,
        'Original',
        members: const [TeamMember(showdownId: 'garchomp')],
      );
      await tester.pumpAndSettle();

      await openMenu(tester, 'Original');
      await tester.tap(find.text('Duplicar'));
      await tester.pumpAndSettle();

      expect(find.text('Original'), findsOneWidget);
      expect(find.text('Original (copia)'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('Eliminar pide confirmación y borra solo si se acepta', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      await _save(host, 'Se va');
      await tester.pumpAndSettle();

      await openMenu(tester, 'Se va');
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No se puede deshacer'), findsOneWidget);
      await tester.tap(find.text('CANCELAR'));
      await tester.pumpAndSettle();
      expect(find.text('Se va'), findsOneWidget);

      await openMenu(tester, 'Se va');
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('ELIMINAR'));
      await tester.pumpAndSettle();

      expect(find.text('Se va'), findsNothing);
      expect(find.textContaining('Aún no tienes equipos'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('Exportar muestra el texto de Showdown y permite compartirlo', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester);
      await _save(
        host,
        'Mi equipo',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Rough Skin',
            item: 'Life Orb',
            nature: Nature.jolly,
            points: StatPoints(attack: 32, speed: 32),
            moves: ['Protect'],
          ),
        ],
      );
      await tester.pumpAndSettle();

      await openMenu(tester, 'Mi equipo');
      await tester.tap(find.text('Exportar'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Garchomp @ Life Orb'), findsOneWidget);
      expect(find.textContaining('EVs: 32 Atk / 32 Spe'), findsOneWidget);
      await tester.tap(find.text('COMPARTIR'));
      await tester.pump();
      expect(sharedTexts.single, contains('=== [Doubles] Mi equipo ==='));
      await disposeTeamBuilder(tester);
    });
  });

  group('datos de Champions', () {
    testWidgets('al abrir pide actualizar los datos', (tester) async {
      final host = await pumpTeamBuilder(tester);

      expect(host.champions.refreshCalls, 1);
      await disposeTeamBuilder(tester);
    });

    testWidgets('la atribución ya no está en esta pantalla', (tester) async {
      await pumpTeamBuilder(tester);

      expect(
        find.text('Battle data provided by Pokémon Champions Battle Data'),
        findsNothing,
      );
      expect(find.textContaining('Datos del '), findsNothing);
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      'sin datos ni red, «Crear» e «Importar» quedan deshabilitados y se explica',
      (tester) async {
        final champions = FakeChampionsRepository(
          refreshFailure: const NetworkFailure(),
        );
        await pumpTeamBuilder(tester, champions: champions);

        expect(
          find.textContaining('No hay datos de Champions guardados'),
          findsOneWidget,
        );
        expect(_enabled(tester, 'Crear'), isFalse);
        expect(_enabled(tester, 'Importar'), isFalse);
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('con datos guardados y sin red sigue funcionando y avisa', (
      tester,
    ) async {
      final champions = testChampions()
        ..refreshFailure = const ServiceUnavailableFailure('caído');
      await pumpTeamBuilder(tester, champions: champions);

      expect(find.textContaining('se usan los guardados'), findsOneWidget);
      expect(_enabled(tester, 'Crear'), isTrue);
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
    await _save(
      host,
      'Un equipo con un nombre bastante largo para probar',
      members: const [
        TeamMember(showdownId: 'garchomp'),
        TeamMember(showdownId: 'mimikyu'),
        TeamMember(showdownId: 'raichualola'),
      ],
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await disposeTeamBuilder(tester);
  });

  testWidgets('los botones de la barra y el menú miden al menos 48 dp', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    await _save(host, 'Uno');
    await tester.pumpAndSettle();

    for (final label in ['Crear', 'Importar']) {
      final size = tester.getSize(_bar(label));
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
    final menu = tester.getSize(find.byTooltip('Acciones de Uno'));
    expect(menu.width, greaterThanOrEqualTo(48));
    expect(menu.height, greaterThanOrEqualTo(48));
    await disposeTeamBuilder(tester);
  });
}
