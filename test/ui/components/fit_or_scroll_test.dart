import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/fit_or_scroll.dart';

import '../../helpers/ui_test_helpers.dart';

/// Un contenido de [height] dp que anota si se le dio el alto acotado.
Widget _content(double height, List<bool> bounded) => FitOrScroll(
  minHeight: height,
  builder: (context, isBounded) {
    bounded.add(isBounded);
    return Column(
      children: [
        const Text('arriba'),
        if (isBounded) const Spacer() else const SizedBox(height: 20),
        const Text('abajo'),
      ],
    );
  },
);

void main() {
  testWidgets('con alto de sobra llena el espacio y no se desplaza', (
    tester,
  ) async {
    useScreen(tester, const Size(390, 600));
    final bounded = <bool>[];
    await tester.pumpWidget(regiHost(_content(300, bounded)));

    expect(bounded.last, isTrue);
    expect(find.byType(SingleChildScrollView), findsNothing);
    // El Spacer lleva «abajo» al fondo del espacio disponible.
    expect(
      tester.getBottomLeft(find.text('abajo')).dy,
      greaterThan(tester.getTopLeft(find.text('arriba')).dy + 200),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('si el alto no alcanza se desplaza en vez de desbordar', (
    tester,
  ) async {
    useScreen(tester, const Size(390, 200));
    final bounded = <bool>[];
    await tester.pumpWidget(regiHost(_content(300, bounded)));

    expect(bounded.last, isFalse);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el alto mínimo crece con el texto del sistema', (tester) async {
    // 300 dp caben en 390×500 a escala normal, pero no al 200 %.
    useScreen(tester, const Size(390, 500));
    final normal = <bool>[];
    await tester.pumpWidget(regiHost(_content(300, normal)));
    expect(normal.last, isTrue);

    useScreen(tester, const Size(390, 500), textScale: 2);
    final large = <bool>[];
    await tester.pumpWidget(regiHost(_content(300, large), textScale: 2));
    expect(large.last, isFalse);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('sin alto acotado se desplaza', (tester) async {
    useScreen(tester, const Size(390, 600));
    final bounded = <bool>[];
    await tester.pumpWidget(
      regiHost(SingleChildScrollView(child: _content(100, bounded))),
    );

    expect(bounded.last, isFalse);
    expect(tester.takeException(), isNull);
  });
}
