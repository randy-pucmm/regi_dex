import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/move_card.dart';

import '../../helpers/ui_test_helpers.dart';

void main() {
  testWidgets('muestra el icono de su tipo, el nombre y solo los PP', (
    tester,
  ) async {
    await tester.pumpWidget(
      regiHost(
        const MoveCard(
          name: 'Flame Charge',
          typeKey: 'fire',
          typeLabel: 'Fuego',
          pp: 20,
        ),
      ),
    );

    expect(find.text('Flame Charge'), findsOneWidget);
    expect(find.text('PP 20'), findsOneWidget);
    expect(findAssetImage('assets/icons/types/light/fire.png'), findsOneWidget);
    // Nada más: ni el nombre del tipo ni un resumen.
    expect(find.text('FUEGO'), findsNothing);
    expect(find.text('Fuego'), findsNothing);
  });

  testWidgets('el icono llena la altura de la tarjeta', (tester) async {
    await tester.pumpWidget(
      regiHost(const MoveCard(name: 'Surf', typeKey: 'water', pp: 15)),
    );

    final icon = tester.getSize(
      find.descendant(of: find.byType(MoveCard), matching: find.byType(Image)),
    );
    final card = tester.getSize(find.byType(MoveCard));
    expect(icon.height, greaterThanOrEqualTo(card.height - 6));
  });

  testWidgets('sin datos del movimiento no muestra PP y no falla', (
    tester,
  ) async {
    await tester.pumpWidget(regiHost(const MoveCard(name: 'Protect')));

    expect(find.text('Protect'), findsOneWidget);
    expect(find.textContaining('PP'), findsNothing);
    expect(find.byIcon(Icons.help_outline), findsOneWidget);
  });

  testWidgets('una casilla vacía lo dice y se puede tocar', (tester) async {
    var taps = 0;
    await tester.pumpWidget(regiHost(MoveCard(onTap: () => taps++)));

    expect(find.text('Vacío'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    await tester.tap(find.byType(MoveCard));
    expect(taps, 1);
  });

  testWidgets('tocar y mantener pulsado llaman a cada acción', (tester) async {
    var taps = 0;
    var longs = 0;
    await tester.pumpWidget(
      regiHost(
        MoveCard(
          name: 'Surf',
          typeKey: 'water',
          pp: 15,
          onTap: () => taps++,
          onLongPress: () => longs++,
        ),
      ),
    );

    await tester.tap(find.byType(MoveCard));
    await tester.longPress(find.byType(MoveCard));

    expect(taps, 1);
    expect(longs, 1);
  });

  testWidgets('mide al menos 48 dp de alto y se anuncia entera', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      regiHost(
        MoveCard(
          name: 'Earthquake',
          typeKey: 'ground',
          typeLabel: 'Tierra',
          pp: 10,
          onTap: () {},
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(MoveCard)).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      find.bySemanticsLabel('Earthquake, tipo Tierra, PP 10'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('con un nombre largo y el texto al 200 % no desborda', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 568), textScale: 2);
    await tester.pumpWidget(
      regiHost(
        const SizedBox(
          width: 150,
          child: MoveCard(
            name: 'Un movimiento de nombre larguísimo',
            typeKey: 'dragon',
            pp: 5,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
