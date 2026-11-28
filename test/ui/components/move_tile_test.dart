import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/move_tile.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';
import 'package:regi_dex/ui/tokens/regi_type_icons.dart';

import '../../helpers/ui_test_helpers.dart';

void main() {
  testWidgets('muestra el nombre, el tipo, el resumen y los PP', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(
        const MoveTile(
          name: 'Flame Charge',
          typeKey: 'fire',
          typeLabel: 'Fuego',
          detail: 'Físico · Pot. 50 · Prec. 100',
          pp: 20,
        ),
      ),
    );

    expect(find.text('Flame Charge'), findsOneWidget);
    expect(find.text('FUEGO'), findsOneWidget);
    expect(find.text('Físico · Pot. 50 · Prec. 100'), findsOneWidget);
    expect(find.text('PP'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
  });

  testWidgets('la placa lleva el icono y el color de su tipo', (tester) async {
    await tester.pumpWidget(
      regiHost(
        const MoveTile(name: 'Surf', typeKey: 'water', typeLabel: 'Agua'),
      ),
    );

    expect(find.byIcon(RegiTypeIcons.of('water')), findsOneWidget);
    final plate = tester
        .widgetList<DecoratedBox>(find.byType(DecoratedBox))
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .map((d) => d.color);
    expect(plate, contains(RegiTypeColors.of('water')));
  });

  testWidgets('sin tipo ni PP usa un icono genérico y no muestra la cápsula', (
    tester,
  ) async {
    await tester.pumpWidget(regiHost(const MoveTile(name: 'Rarísimo')));

    expect(find.byIcon(Icons.help_outline), findsOneWidget);
    expect(find.text('PP'), findsNothing);
    expect(find.text('Rarísimo'), findsOneWidget);
  });

  testWidgets('se anuncia entero con tipo, PP y resumen', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      regiHost(
        MoveTile(
          name: 'Fire Blast',
          typeKey: 'fire',
          typeLabel: 'Fuego',
          detail: 'Especial · Pot. 110',
          pp: 8,
          onTap: () {},
        ),
      ),
    );

    final spoken = find.bySemanticsLabel(
      'Fire Blast, tipo Fuego, PP 8, Especial · Pot. 110',
    );
    expect(spoken, findsOneWidget);
    expect(
      tester.getSemantics(spoken),
      isSemantics(
        label: 'Fire Blast, tipo Fuego, PP 8, Especial · Pot. 110',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('con onTap responde al toque y mide al menos 48 dp', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      regiHost(
        MoveTile(name: 'Protect', typeKey: 'normal', onTap: () => taps++),
      ),
    );

    await tester.tap(find.text('Protect'));

    expect(taps, 1);
    expect(
      tester.getSize(find.byType(MoveTile)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('el elemento final se coloca aparte y responde por su cuenta', (
    tester,
  ) async {
    var removed = 0;
    var taps = 0;
    await tester.pumpWidget(
      regiHost(
        MoveTile(
          name: 'Protect',
          onTap: () => taps++,
          trailing: IconButton(
            tooltip: 'Quitar Protect',
            onPressed: () => removed++,
            icon: const Icon(Icons.close),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Quitar Protect'));

    expect(removed, 1);
    expect(taps, 0);
  });

  testWidgets('cabe a 200 % de texto en una pantalla estrecha', (tester) async {
    // El tipo de letra de las pruebas es muy ancho: se da alto de sobra.
    useScreen(tester, const Size(400, 2400));
    await tester.pumpWidget(
      regiHost(
        const SizedBox(
          width: 280,
          child: MoveTile(
            name: 'Un movimiento con un nombre larguísimo',
            typeKey: 'dragon',
            typeLabel: 'Dragón',
            detail: 'Especial · Pot. 120 · Prec. 100',
            pp: 5,
          ),
        ),
        textScale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('con el texto al 200 % los PP pasan bajo el nombre', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(
        const MoveTile(name: 'Protect', typeKey: 'normal', pp: 16),
        textScale: 2,
      ),
    );

    expect(find.text('PP 16'), findsOneWidget);
    expect(find.text('PP'), findsNothing);
  });

  group('RegiTypeIcons', () {
    test('cada tipo con color tiene su propio icono', () {
      final icons = {
        for (final key in RegiTypeColors.byKey.keys) key: RegiTypeIcons.of(key),
      };

      expect(icons.keys, RegiTypeIcons.byKey.keys.toSet());
      expect(icons.values.toSet(), hasLength(RegiTypeColors.byKey.length));
    });

    test('un tipo desconocido o nulo usa el icono genérico', () {
      expect(RegiTypeIcons.of('shadow'), Icons.help_outline);
      expect(RegiTypeIcons.of(null), Icons.help_outline);
    });
  });
}
