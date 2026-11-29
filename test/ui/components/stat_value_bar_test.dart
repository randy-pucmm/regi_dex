import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/stat_value_bar.dart';
import 'package:regi_dex/ui/tokens/stat_value_color.dart';

import '../../helpers/ui_test_helpers.dart';

/// Color y ancho relativo del relleno de la barra.
({Color color, double fraction}) _fill(WidgetTester tester) {
  final box = tester.widget<FractionallySizedBox>(
    find.byType(FractionallySizedBox),
  );
  final color = (box.child! as ColoredBox).color;
  return (color: color, fraction: box.widthFactor!);
}

void main() {
  testWidgets('muestra la etiqueta y el valor', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'Ataque', value: 150)),
    );

    expect(find.text('Ataque'), findsOneWidget);
    expect(find.text('150'), findsOneWidget);
  });

  testWidgets('el relleno es proporcional y de su color', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'PS', value: 51)),
    );

    final fill = _fill(tester);
    expect(fill.fraction, closeTo(.2, 1e-9));
    expect(fill.color, statValueColor(51));
  });

  testWidgets('un valor alto llena la barra y va en verde', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'PS', value: 255)),
    );

    expect(_fill(tester).fraction, 1);
    expect(_fill(tester).color, statValueColor(255));
  });

  testWidgets('un valor mayor que el máximo no se sale de la barra', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'PS', value: 400)),
    );

    expect(_fill(tester).fraction, 1);
  });

  testWidgets('lo ganado sobre la base se pinta de otro color', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'Velocidad', value: 169, base: 122)),
    );

    final box = tester.widget<FractionallySizedBox>(
      find.byType(FractionallySizedBox),
    );
    final parts = (box.child! as Row).children.cast<Expanded>();
    expect(parts.map((p) => p.flex), [122, 47]);
    expect((parts[0].child as ColoredBox).color, statValueColor(169));
    expect((parts[1].child as ColoredBox).color, statGainColor);
  });

  testWidgets('los dos tramos se dibujan con altura y ancho proporcionales', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'Velocidad', value: 169, base: 122)),
    );

    final boxes = find.descendant(
      of: find.byType(FractionallySizedBox),
      matching: find.byType(ColoredBox),
    );
    final base = tester.getSize(boxes.at(0));
    final gain = tester.getSize(boxes.at(1));
    expect(base.height, greaterThan(0));
    expect(gain.height, base.height);
    expect(gain.width / base.width, closeTo(47 / 122, .01));
  });

  testWidgets('sin ganancia la barra es de un solo color', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'Ataque', value: 150, base: 150)),
    );

    expect(_fill(tester).color, statValueColor(150));
  });

  testWidgets('la naturaleza marca la estadística que sube o baja', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(
        const Column(
          children: [
            StatValueBar(label: 'Velocidad', value: 169, trend: 1),
            StatValueBar(label: 'At. Esp.', value: 90, trend: -1),
            StatValueBar(label: 'Ataque', value: 150),
          ],
        ),
      ),
    );

    expect(find.byIcon(Icons.arrow_drop_up), findsOneWidget);
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
  });

  testWidgets('con una nota la muestra junto al valor', (tester) async {
    await tester.pumpWidget(
      regiHost(const StatValueBar(label: 'PS', value: 185, note: 'SP 2')),
    );

    expect(find.text('185 · SP 2'), findsOneWidget);
  });

  testWidgets('sin onTap no es un botón; con onTap mide al menos 48 dp', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      regiHost(
        Column(
          children: [
            const StatValueBar(label: 'PS', value: 10),
            StatValueBar(label: 'Ataque', value: 10, onTap: () => taps++),
          ],
        ),
      ),
    );

    expect(find.byType(InkWell), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(StatValueBar, 'Ataque')).height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(find.text('Ataque'));
    expect(taps, 1);
  });

  testWidgets('se lee con su etiqueta, valor, nota y pista', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      regiHost(
        StatValueBar(
          label: 'Ataque',
          value: 182,
          note: 'SP 32',
          semanticHint: 'Toca para repartir SP',
          onTap: () {},
        ),
      ),
    );

    expect(
      find.bySemanticsLabel('Ataque: 182, SP 32. Toca para repartir SP'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('cabe a 320 de ancho con el texto al 200 %', (tester) async {
    useScreen(tester, const Size(320, 568), textScale: 2);
    await tester.pumpWidget(
      regiHost(
        const StatValueBar(label: 'Velocidad', value: 255, note: 'SP 32'),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
