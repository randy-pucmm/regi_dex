import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/presentation/showdown_highlight.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';

import 'team_builder_test_host.dart';

const _text = '''
=== [Singles] Importado ===

Garchomp @ Life Orb
Ability: Rough Skin
Level: 50
EVs: 2 HP / 32 Atk / 32 Spe
Jolly Nature
- Protect
- Earthquake

Mimikyu
Ability: Disguise
Hardy Nature
''';

Finder _field() => find.widgetWithText(TextField, 'Texto del equipo');

Future<TeamBuilderHost> _openImport(
  WidgetTester tester, {
  Size size = const Size(390, 1000),
  double textScale = 1,
}) async {
  final host = await pumpTeamBuilder(tester, size: size, textScale: textScale);
  await tester.tap(find.widgetWithText(ShellBarButton, 'Importar'));
  await tester.pumpAndSettle();
  return host;
}

Future<List<Team>> _teams(TeamBuilderHost host) =>
    host.container.read(teamRepositoryProvider).watchTeams().first;

void main() {
  testWidgets('pide pegar el texto de Showdown', (tester) async {
    await _openImport(tester);

    expect(find.text('IMPORTAR EQUIPO'), findsOneWidget);
    expect(find.textContaining('formato de Pokémon Showdown'), findsOneWidget);
    expect(_field(), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('el campo resalta la sintaxis de Showdown al escribir', (
    tester,
  ) async {
    await _openImport(tester);

    await tester.enterText(_field(), _text);
    await tester.pump();

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.controller, isA<ShowdownTextController>());
    final span = editable.controller.buildTextSpan(
      context: tester.element(find.byType(EditableText)),
      style: editable.style,
      withComposing: false,
    );
    expect(span.toPlainText(), _text);
    Color? colorOf(String fragment) => span.children!
        .whereType<TextSpan>()
        .firstWhere((s) => s.text == fragment)
        .style
        ?.color;
    expect(colorOf('Life Orb'), ShowdownPalette.regi.item);
    expect(colorOf('Jolly'), ShowdownPalette.regi.nature);
    expect(colorOf(' Protect'), ShowdownPalette.regi.move);
    await disposeTeamBuilder(tester);
  });

  testWidgets('el campo no abre el teclado solo al mostrar la ventana', (
    tester,
  ) async {
    await _openImport(tester);

    final editable = tester.widget<EditableText>(find.byType(EditableText));
    expect(editable.autofocus, isFalse);
    expect(editable.focusNode.hasFocus, isFalse);
    await disposeTeamBuilder(tester);
  });

  testWidgets('importar guarda el equipo y permite abrirlo', (tester) async {
    final host = await _openImport(tester);

    await tester.enterText(_field(), _text);
    await tester.tap(find.text('IMPORTAR').last);
    await tester.pumpAndSettle();

    expect(find.text('Se importaron 2 Pokémon.'), findsOneWidget);
    final team = (await _teams(host)).single;
    expect(team.name, 'Importado');
    expect(team.format, TeamFormat.singles);
    expect(team.members.first.showdownId, 'garchomp');
    expect(team.members.first.item, 'Life Orb');
    expect(team.members.first.nature, Nature.jolly);
    expect(
      team.members.first.points,
      const StatPoints(hp: 2, attack: 32, speed: 32),
    );
    expect(team.members.first.moves, ['Protect', 'Earthquake']);

    await tester.tap(find.text('ABRIR EQUIPO'));
    await tester.pumpAndSettle();
    expect(find.text('Editar equipo'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Importado'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets(
    'sin cabecera usa el formato del filtro y un nombre por defecto',
    (tester) async {
      final host = await pumpTeamBuilder(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Singles'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ShellBarButton, 'Importar'));
      await tester.pumpAndSettle();

      await tester.enterText(_field(), 'Mimikyu\nAbility: Disguise\n');
      await tester.tap(find.text('IMPORTAR').last);
      await tester.pumpAndSettle();

      final team = (await _teams(host)).single;
      expect(team.name, 'Equipo importado');
      expect(team.format, TeamFormat.singles);
      expect(find.text('Se importó 1 Pokémon.'), findsOneWidget);
      await disposeTeamBuilder(tester);
    },
  );

  testWidgets('avisa de lo que no reconoce y guarda lo demás', (tester) async {
    final host = await _openImport(tester);

    await tester.enterText(
      _field(),
      'Garchomp\nTímida Nature\n\nMissingno @ Leftovers\n',
    );
    await tester.tap(find.text('IMPORTAR').last);
    await tester.pumpAndSettle();

    expect(find.text('Se importó 1 Pokémon.'), findsOneWidget);
    expect(
      find.textContaining('naturaleza desconocida «Tímida»'),
      findsOneWidget,
    );
    expect(
      find.text(
        'Miembro 2: no se reconoce al Pokémon «Missingno» y se omitió.',
      ),
      findsOneWidget,
    );
    expect((await _teams(host)).single.members, hasLength(1));
    await disposeTeamBuilder(tester);
  });

  testWidgets('un texto sin ningún Pokémon conocido no guarda nada y lo dice', (
    tester,
  ) async {
    final host = await _openImport(tester);

    await tester.enterText(_field(), 'Missingno\nAbility: Nada\n');
    await tester.tap(find.text('IMPORTAR').last);
    await tester.pumpAndSettle();

    expect(
      find.text('No se encontró ningún Pokémon en el texto.'),
      findsOneWidget,
    );
    expect(find.text('ABRIR EQUIPO'), findsNothing);
    expect(await _teams(host), isEmpty);
    await disposeTeamBuilder(tester);
  });

  testWidgets('un texto vacío tampoco guarda nada', (tester) async {
    final host = await _openImport(tester);

    await tester.tap(find.text('IMPORTAR').last);
    await tester.pumpAndSettle();

    expect(
      find.text('No se encontró ningún Pokémon en el texto.'),
      findsOneWidget,
    );
    expect(await _teams(host), isEmpty);
    await disposeTeamBuilder(tester);
  });

  testWidgets('«Pegar» trae el texto del portapapeles', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => call.method == 'Clipboard.getData'
          ? <String, dynamic>{'text': 'Mimikyu\n'}
          : null,
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _openImport(tester);

    await tester.tap(find.text('PEGAR'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'Mimikyu\n'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('«Cancelar» cierra la ventana sin importar', (tester) async {
    final host = await _openImport(tester);
    await tester.enterText(_field(), _text);

    await tester.tap(find.text('CANCELAR'));
    await tester.pumpAndSettle();

    expect(find.text('IMPORTAR EQUIPO'), findsNothing);
    expect(await _teams(host), isEmpty);
    await disposeTeamBuilder(tester);
  });

  testWidgets('exportar e importar desde la interfaz da el mismo equipo', (
    tester,
  ) async {
    final host = await pumpTeamBuilder(tester);
    const original = Team(
      name: 'Ida y vuelta',
      format: TeamFormat.doubles,
      regulationId: 'M-B',
      members: [
        TeamMember(
          showdownId: 'garchomp',
          ability: 'Rough Skin',
          item: 'Life Orb',
          nature: Nature.adamant,
          points: StatPoints(hp: 2, attack: 32, speed: 32),
          moves: ['Protect', 'Earthquake'],
        ),
        TeamMember(showdownId: 'raichualola', ability: 'Surge Surfer'),
      ],
    );
    await host.container.read(teamRepositoryProvider).save(original);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Acciones de Ida y vuelta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Exportar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('COMPARTIR'));
    await tester.pump();
    final text = sharedTexts.single;
    await tester.tap(find.text('CERRAR'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ShellBarButton, 'Importar'));
    await tester.pumpAndSettle();
    await tester.enterText(_field(), text);
    await tester.tap(find.text('IMPORTAR').last);
    await tester.pumpAndSettle();

    final teams = await _teams(host);
    expect(teams, hasLength(2));
    final copy = teams.firstWhere((t) => t.id != 1 && t.members.length == 2);
    expect(copy.name, original.name);
    expect(copy.format, original.format);
    expect(copy.members, original.members);
    await disposeTeamBuilder(tester);
  });

  testWidgets('las ventanas caben a 320 de ancho con el texto al 200 %', (
    tester,
  ) async {
    await _openImport(tester, size: const Size(320, 568), textScale: 2);
    expect(tester.takeException(), isNull);
    await tester.enterText(_field(), _text);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await disposeTeamBuilder(tester);
  });
}
