import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';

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

Finder _hex(String label) =>
    find.widgetWithText(HexButton, label.toUpperCase());

bool _enabled(WidgetTester tester, String label) =>
    tester
        .widget<HexButton>(find.widgetWithText(HexButton, label.toUpperCase()))
        .onPressed !=
    null;

void main() {
  testWidgets('sin equipos explica cómo crear uno y ofrece los tres botones', (
    tester,
  ) async {
    await pumpTeamBuilder(tester);

    expect(find.textContaining('Aún no tienes equipos'), findsOneWidget);
    for (final label in ['Nuevo Singles', 'Nuevo Dobles', 'Importar']) {
      expect(_hex(label), findsOneWidget);
      expect(_enabled(tester, label), isTrue, reason: label);
    }
    await disposeTeamBuilder(tester);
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
    await disposeTeamBuilder(tester);
  });

  testWidgets('«Nuevo Dobles» abre el editor de un equipo nuevo', (
    tester,
  ) async {
    await pumpTeamBuilder(tester);

    await tester.tap(_hex('Nuevo Dobles'));
    await tester.pumpAndSettle();

    expect(find.text('Nuevo equipo'), findsOneWidget);
    final selected = tester
        .widget<SegmentedButton<TeamFormat>>(
          find.byType(SegmentedButton<TeamFormat>),
        )
        .selected;
    expect(selected, {TeamFormat.doubles});
    await disposeTeamBuilder(tester);
  });

  testWidgets('«Nuevo Singles» abre el editor en Singles', (tester) async {
    await pumpTeamBuilder(tester);

    await tester.tap(_hex('Nuevo Singles'));
    await tester.pumpAndSettle();

    final selected = tester
        .widget<SegmentedButton<TeamFormat>>(
          find.byType(SegmentedButton<TeamFormat>),
        )
        .selected;
    expect(selected, {TeamFormat.singles});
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
    testWidgets(
      'el pie trae la atribución, el enlace y la fecha de los datos',
      (tester) async {
        await pumpTeamBuilder(tester);

        expect(
          find.text('Battle data provided by Pokémon Champions Battle Data'),
          findsOneWidget,
        );
        expect(find.text('https://championsbattledata.com/'), findsOneWidget);
        expect(find.textContaining('Datos del '), findsOneWidget);
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('al abrir pide actualizar los datos', (tester) async {
      final host = await pumpTeamBuilder(tester);

      expect(host.champions.refreshCalls, 1);
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      'sin datos guardados y sin red no deja crear equipos y lo explica',
      (tester) async {
        final champions = FakeChampionsRepository(
          refreshFailure: const NetworkFailure(),
        );
        await pumpTeamBuilder(tester, champions: champions);

        expect(
          find.textContaining('No hay datos de Champions guardados'),
          findsOneWidget,
        );
        expect(find.text('Aún no hay datos descargados.'), findsOneWidget);
        for (final label in ['Nuevo Singles', 'Nuevo Dobles', 'Importar']) {
          expect(_enabled(tester, label), isFalse, reason: label);
        }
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
      expect(_enabled(tester, 'Nuevo Dobles'), isTrue);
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
    await tester.scrollUntilVisible(
      find.textContaining('Battle data provided'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    await disposeTeamBuilder(tester);
  });

  testWidgets('los botones y el menú miden al menos 48 dp', (tester) async {
    final host = await pumpTeamBuilder(tester);
    await _save(host, 'Uno');
    await tester.pumpAndSettle();

    for (final label in ['Nuevo Singles', 'Nuevo Dobles', 'Importar']) {
      expect(tester.getSize(_hex(label)).height, greaterThanOrEqualTo(48));
    }
    final menu = tester.getSize(find.byTooltip('Acciones de Uno'));
    expect(menu.width, greaterThanOrEqualTo(48));
    expect(menu.height, greaterThanOrEqualTo(48));
    await disposeTeamBuilder(tester);
  });
}
