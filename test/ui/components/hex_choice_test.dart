import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/hex_choice.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';

import '../../helpers/ui_test_helpers.dart';

Widget _host(Widget child, {double textScale = 1}) =>
    regiHost(child, textScale: textScale, background: RegiInk.panel);

void main() {
  testWidgets('la opción elegida lleva «✓»; la otra no', (tester) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HexChoice(label: 'Regice', selected: true, onPressed: () {}),
            HexChoice(label: 'Regirock', selected: false, onPressed: () {}),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(HexChoice, 'REGICE'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
  });

  testWidgets('mide al menos 48 dp y responde al toque', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 150,
          child: HexChoice(
            label: 'Regieleki',
            selected: false,
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(HexChoice)).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.byType(HexChoice));
    expect(taps, 1);
  });

  testWidgets('se anuncia como opción elegida o no, o como acción sin estado', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HexChoice(label: 'Regice', selected: true, onPressed: () {}),
            HexChoice(label: 'Regirock', selected: false, onPressed: () {}),
            HexChoice(label: 'Listo', onPressed: () {}),
          ],
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Regice')),
      isSemantics(label: 'Regice', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Regirock')),
      isSemantics(label: 'Regirock', isButton: true, isSelected: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Listo')),
      isSemantics(
        label: 'Listo',
        isButton: true,
        hasTapAction: true,
        hasSelectedState: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('no desborda estrecho y con el texto al 200 %', (tester) async {
    await tester.pumpWidget(
      _host(
        SizedBox(
          width: 110,
          child: HexChoice(
            label: 'Regigigas',
            selected: true,
            leading: const SizedBox.square(dimension: 18),
            onPressed: () {},
          ),
        ),
        textScale: 2,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('con acento y disposición vertical', () {
    BorderSide sideOf(WidgetTester tester) {
      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(HexChoice),
          matching: find.byType(Material),
        ),
      );
      return (material.shape! as OutlinedBorder).side;
    }

    testWidgets('el borde lleva el color pedido, más grueso si está elegida', (
      tester,
    ) async {
      const accent = Color(0xFFE0735F);
      await tester.pumpWidget(
        _host(
          HexChoice(
            label: 'Regirock',
            selected: true,
            accent: accent,
            onPressed: () {},
          ),
        ),
      );
      expect(sideOf(tester).color, accent);
      expect(sideOf(tester).width, 3);

      await tester.pumpWidget(
        _host(
          HexChoice(
            label: 'Regirock',
            selected: false,
            accent: accent,
            onPressed: () {},
          ),
        ),
      );
      expect(sideOf(tester).color, accent);
      expect(sideOf(tester).width, 1.5);
    });

    testWidgets('sin acento conserva el borde blanco y el gris de siempre', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(HexChoice(label: 'A', selected: true, onPressed: () {})),
      );
      expect(sideOf(tester).color, RegiInk.onShell);
      expect(sideOf(tester).width, 2);

      await tester.pumpWidget(
        _host(HexChoice(label: 'A', selected: false, onPressed: () {})),
      );
      expect(sideOf(tester).color, HexChoice.unselectedBorder);
    });

    testWidgets('vertical pone el adorno encima del nombre', (tester) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 150,
            height: 92,
            child: HexChoice(
              label: 'Regice',
              selected: true,
              vertical: true,
              leading: const SizedBox.square(key: Key('adorno'), dimension: 40),
              onPressed: () {},
            ),
          ),
        ),
      );

      final sprite = tester.getCenter(find.byKey(const Key('adorno')));
      final name = tester.getCenter(find.text('REGICE'));
      expect(sprite.dy, lessThan(name.dy));
      expect((sprite.dx - name.dx).abs(), lessThan(30));
      expect(tester.getSize(find.byType(HexChoice)), const Size(150, 92));
    });

    testWidgets('vertical no desborda a 150 de ancho con el texto al 200 %', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 150,
            height: 92,
            child: HexChoice(
              label: 'Regidrago',
              selected: true,
              vertical: true,
              leading: const SizedBox.square(dimension: 40),
              onPressed: () {},
            ),
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('se anuncia igual que una opción normal', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          HexChoice(
            label: 'Regice',
            selected: true,
            vertical: true,
            accent: Colors.blue,
            onPressed: () {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Regice')),
        isSemantics(
          label: 'Regice',
          isButton: true,
          hasTapAction: true,
          hasSelectedState: true,
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      handle.dispose();
    });
  });
}
