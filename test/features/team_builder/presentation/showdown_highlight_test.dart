import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/presentation/showdown_highlight.dart';
import 'package:regi_dex/ui/tokens/contrast.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';

const _palette = ShowdownPalette.regi;

const _team = '''
=== [Doubles] Mi equipo ===

Rocky (Garchomp) (M) @ Life Orb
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

String _plain(List<TextSpan> spans) => spans.map((s) => s.text).join();

/// Color con el que quedó [fragment], buscándolo como un fragmento completo.
Color? _colorOf(List<TextSpan> spans, String fragment) {
  final matches = spans.where((s) => s.text == fragment).toList();
  expect(matches, isNotEmpty, reason: 'no hay un fragmento «$fragment»');
  return matches.first.style?.color;
}

FontWeight? _weightOf(List<TextSpan> spans, String fragment) =>
    spans.firstWhere((s) => s.text == fragment).style?.fontWeight;

void main() {
  group('highlightShowdown conserva el texto', () {
    const samples = [
      '',
      '\n',
      '\n\n\n',
      _team,
      'Garchomp',
      'Garchomp\n',
      'Garchomp @ Life Orb\r\nAbility: Rough Skin\r\n- Protect\r\n',
      '   Garchomp   \n  Ability:   Rough Skin  \n   - Protect  \n',
      '=== [Singles] x ===',
      'EVs: 1 HP / 2 Atk / abc / / 3',
      'Hace cosas raras: sí\nTímida Nature\n- \n-\n',
      'Ñandú ★ [prueba] = 1 @ Objeto raro\n',
      'Ability:\nLevel:\nEVs:\n',
      '(M) (F) @ @ @',
    ];

    for (final text in samples) {
      test('«${text.replaceAll('\n', '⏎').replaceAll('\r', '␍')}»', () {
        expect(_plain(highlightShowdown(text)), text);
      });
    }
  });

  group('cada parte con su color', () {
    final spans = highlightShowdown(_team);

    test('la cabecera', () {
      expect(_colorOf(spans, '=== [Doubles] Mi equipo ==='), _palette.header);
    });

    test('la especie en negrita y el objeto dorado tras la arroba', () {
      expect(_colorOf(spans, 'Rocky (Garchomp)'), _palette.species);
      expect(_weightOf(spans, 'Rocky (Garchomp)'), FontWeight.w700);
      expect(_colorOf(spans, ' (M)'), _palette.punctuation);
      expect(_colorOf(spans, ' @ '), _palette.punctuation);
      expect(_colorOf(spans, 'Life Orb'), _palette.item);
    });

    test('las etiquetas y la habilidad', () {
      expect(_colorOf(spans, 'Ability'), _palette.keyword);
      expect(_colorOf(spans, ' Rough Skin'), _palette.ability);
      expect(_colorOf(spans, 'Level'), _palette.keyword);
      expect(_colorOf(spans, ' 50'), _palette.number);
      expect(_colorOf(spans, 'EVs'), _palette.keyword);
    });

    test('el reparto: cantidades y cada estadística con su color', () {
      expect(_colorOf(spans, '2'), _palette.number);
      expect(_colorOf(spans, '32'), _palette.number);
      expect(_colorOf(spans, 'HP'), RegiStat.hp.color);
      expect(_colorOf(spans, 'Atk'), RegiStat.attack.color);
      expect(_colorOf(spans, 'Spe'), RegiStat.speed.color);
      expect(_colorOf(spans, '/'), _palette.punctuation);
    });

    test('la naturaleza', () {
      expect(_colorOf(spans, 'Jolly'), _palette.nature);
      expect(_colorOf(spans, ' Nature'), _palette.keyword);
    });

    test('los movimientos con su guion apagado', () {
      expect(_colorOf(spans, '-'), _palette.punctuation);
      expect(_colorOf(spans, ' Protect'), _palette.move);
      expect(_colorOf(spans, ' Earthquake'), _palette.move);
    });

    test('el segundo miembro vuelve a empezar por la especie', () {
      expect(_colorOf(spans, 'Mimikyu'), _palette.species);
      expect(_colorOf(spans, 'Hardy'), _palette.nature);
    });
  });

  group('casos particulares', () {
    test('todas las abreviaturas de estadística tienen su color', () {
      final spans = highlightShowdown(
        'X\nEVs: 1 HP / 2 Atk / 3 Def / 4 SpA / 5 SpD / 6 Spe\n',
      );

      expect(_colorOf(spans, 'HP'), RegiStat.hp.color);
      expect(_colorOf(spans, 'Atk'), RegiStat.attack.color);
      expect(_colorOf(spans, 'Def'), RegiStat.defense.color);
      expect(_colorOf(spans, 'SpA'), RegiStat.specialAttack.color);
      expect(_colorOf(spans, 'SpD'), RegiStat.specialDefense.color);
      expect(_colorOf(spans, 'Spe'), RegiStat.speed.color);
    });

    test('también acepta SPs e IVs y nombres largos', () {
      final spans = highlightShowdown(
        'X\nSPs: 3 Speed\nIVs: 0 Attack / 5 Sp. Atk\n',
      );

      expect(_colorOf(spans, 'Speed'), RegiStat.speed.color);
      expect(_colorOf(spans, 'Attack'), RegiStat.attack.color);
      expect(_colorOf(spans, 'SPs'), _palette.keyword);
      expect(_colorOf(spans, 'IVs'), _palette.keyword);
    });

    test('una palabra que no es estadística queda sin color', () {
      final spans = highlightShowdown('X\nEVs: 4 Cosa\n');

      expect(_colorOf(spans, 'Cosa'), isNull);
    });

    test('«Type: Null» es una especie, no una etiqueta', () {
      final spans = highlightShowdown('Type: Null @ Leftovers\n');

      expect(_colorOf(spans, 'Type: Null'), _palette.species);
      expect(_colorOf(spans, 'Leftovers'), _palette.item);
    });

    test('un miembro sin especie sigue resaltando sus etiquetas', () {
      final spans = highlightShowdown('Ability: Pressure\n');

      expect(_colorOf(spans, 'Ability'), _palette.keyword);
    });

    test('una línea que no se entiende queda sin color', () {
      final spans = highlightShowdown('Garchomp\nHace cosas raras\n');

      final odd = spans.firstWhere((s) => s.text == 'Hace cosas raras');
      expect(odd.style, isNull);
    });

    test('las etiquetas se reconocen sin distinguir mayúsculas', () {
      final spans = highlightShowdown('X\nability: Static\nTERA TYPE: Fire\n');

      expect(_colorOf(spans, 'ability'), _palette.keyword);
      expect(_colorOf(spans, 'TERA TYPE'), _palette.keyword);
    });

    test('con finales de línea de Windows no pierde el retorno', () {
      final spans = highlightShowdown('Garchomp\r\n- Protect\r\n');

      expect(_plain(spans), 'Garchomp\r\n- Protect\r\n');
    });
  });

  group('paleta', () {
    test('todos sus colores contrastan al menos 4,5:1 con la ventana', () {
      for (final color in _palette.all) {
        expect(
          contrastRatio(color, RegiInk.panel),
          greaterThanOrEqualTo(4.5),
          reason: '$color',
        );
      }
    });

    test('las estadísticas también se leen sobre la ventana', () {
      for (final stat in RegiStat.values) {
        expect(
          contrastRatio(stat.color, RegiInk.panel),
          greaterThanOrEqualTo(4.5),
          reason: stat.label,
        );
      }
    });
  });

  group('ShowdownTextController', () {
    Future<TextSpan> build(
      WidgetTester tester,
      ShowdownTextController c,
    ) async {
      late TextSpan span;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              span = c.buildTextSpan(
                context: context,
                style: const TextStyle(fontSize: 14),
                withComposing: true,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      return span;
    }

    testWidgets('pinta el texto resaltado sin cambiarlo', (tester) async {
      final controller = ShowdownTextController(text: _team);
      addTearDown(controller.dispose);

      final span = await build(tester, controller);

      expect(span.toPlainText(), _team);
      expect(span.style?.fontSize, 14);
      expect(span.children, isNotEmpty);
      expect(span.children!.length, greaterThan(10));
    });

    testWidgets('un cambio de texto se resalta de inmediato', (tester) async {
      final controller = ShowdownTextController(text: 'Garchomp');
      addTearDown(controller.dispose);
      controller.text = 'Mimikyu @ Focus Sash';

      final span = await build(tester, controller);

      expect(span.toPlainText(), 'Mimikyu @ Focus Sash');
    });

    testWidgets('mientras se compone un carácter no se toca el texto', (
      tester,
    ) async {
      final controller = ShowdownTextController();
      addTearDown(controller.dispose);
      controller.value = const TextEditingValue(
        text: 'Garchom',
        composing: TextRange(start: 6, end: 7),
      );

      final span = await build(tester, controller);

      expect(span.toPlainText(), 'Garchom');
    });

    testWidgets('mantiene la selección del cursor', (tester) async {
      final controller = ShowdownTextController(text: _team);
      addTearDown(controller.dispose);
      controller.selection = const TextSelection.collapsed(offset: 12);

      await build(tester, controller);

      expect(controller.selection.baseOffset, 12);
      expect(controller.text, _team);
    });
  });
}
