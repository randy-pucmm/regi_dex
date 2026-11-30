import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/stat_bar.dart';
import 'package:regi_dex/ui/components/type_chip.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';

import '../../helpers/ui_test_helpers.dart';

void main() {
  group('TypeChip', () {
    testWidgets(
      'muestra la etiqueta en mayúsculas y la anuncia como «Tipo X»',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          regiHost(const TypeChip(typeKey: 'ice', label: 'Hielo')),
        );

        expect(find.text('HIELO'), findsOneWidget);
        expect(find.bySemanticsLabel('Tipo Hielo'), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('con onTap es un botón de al menos 48 dp', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        regiHost(
          TypeChip(typeKey: 'steel', label: 'Acero', onTap: () => taps++),
        ),
      );

      final size = tester.getSize(find.byType(InkWell));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byType(InkWell));
      expect(taps, 1);
    });

    testWidgets('no desborda con el texto al 200 %', (tester) async {
      await tester.pumpWidget(
        regiHost(
          const TypeChip(typeKey: 'fighting', label: 'Lucha'),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('lleva el icono de su tipo a la izquierda del nombre', (
      tester,
    ) async {
      await tester.pumpWidget(
        regiHost(const TypeChip(typeKey: 'ice', label: 'Hielo')),
      );

      final icon = findAssetImage('assets/icons/types/dark/ice.png');
      expect(icon, findsOneWidget);
      expect(
        tester.getTopLeft(icon).dx,
        lessThan(tester.getTopLeft(find.text('HIELO')).dx),
      );
      expect(tester.getSize(icon), const Size(20, 20));
    });

    testWidgets('es una cápsula del color del tipo', (tester) async {
      await tester.pumpWidget(
        regiHost(const TypeChip(typeKey: 'ice', label: 'Hielo')),
      );

      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(TypeChip),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect(decoration.color, RegiTypeColors.of('ice'));
      expect(decoration.borderRadius, BorderRadius.circular(999));
    });

    testWidgets('un tipo sin icono va solo con el nombre', (tester) async {
      await tester.pumpWidget(
        regiHost(const TypeChip(typeKey: 'shadow', label: 'Sombra')),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.text('SOMBRA'), findsOneWidget);
    });

    testWidgets('el icono crece con el texto sin pasar de 1,5 veces', (
      tester,
    ) async {
      await tester.pumpWidget(
        regiHost(const TypeChip(typeKey: 'ice', label: 'Hielo'), textScale: 2),
      );

      final icon = findAssetImage('assets/icons/types/dark/ice.png');
      expect(tester.getSize(icon), const Size(30, 30));
    });
  });

  group('StatBar', () {
    test('la fracción se acota entre 0 y 1', () {
      const hp = RegiStat.hp;
      expect(const StatBar(stat: hp, value: 0).fraction, 0);
      expect(const StatBar(stat: hp, value: 255).fraction, 1);
      expect(const StatBar(stat: hp, value: 400).fraction, 1);
      expect(const StatBar(stat: hp, value: -5).fraction, 0);
      expect(
        const StatBar(stat: hp, value: 80).fraction,
        closeTo(80 / 255, 1e-9),
      );
      expect(const StatBar(stat: hp, value: 10, max: 0).fraction, 0);
    });

    testWidgets('muestra etiqueta y valor y los describe juntos', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          const StatBar(stat: RegiStat.attack, value: 75),
          brightness: Brightness.dark,
        ),
      );

      expect(find.text('ATAQUE'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);
      expect(find.bySemanticsLabel('ATAQUE: 75 de 255, 29 %'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('las seis estadísticas se pintan sin desbordar', (
      tester,
    ) async {
      await tester.pumpWidget(
        regiHost(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final stat in RegiStat.values)
                SizedBox(width: 56, child: StatBar(stat: stat, value: 100)),
            ],
          ),
          brightness: Brightness.dark,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(StatBar), findsNWidgets(6));
    });
  });
}
