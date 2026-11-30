import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  testWidgets('muestra el icono recortado de su tipo', (tester) async {
    await tester.pumpWidget(
      regiHost(
        const MoveTile(name: 'Surf', typeKey: 'water', typeLabel: 'Agua'),
      ),
    );

    expect(
      findAssetImage('assets/icons/types/light/water.png'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.help_outline), findsNothing);
  });

  testWidgets('un tipo sin icono usa la placa genérica', (tester) async {
    await tester.pumpWidget(
      regiHost(const MoveTile(name: 'Rara', typeKey: 'shadow')),
    );

    expect(find.byIcon(Icons.help_outline), findsOneWidget);
    expect(find.byType(Image), findsNothing);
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
    test('cada tipo con color tiene icono y viceversa', () {
      expect(RegiTypeIcons.keys, RegiTypeColors.byKey.keys.toSet());
    });

    test('las rutas distinguen la versión clara y la de contorno oscuro', () {
      expect(
        RegiTypeIcons.assetOf('fire'),
        'assets/icons/types/light/fire.png',
      );
      expect(
        RegiTypeIcons.assetOf('fire', dark: true),
        'assets/icons/types/dark/fire.png',
      );
    });

    test('un tipo desconocido o nulo no tiene icono', () {
      expect(RegiTypeIcons.assetOf('shadow'), isNull);
      expect(RegiTypeIcons.assetOf(null), isNull);
    });

    testWidgets('los 36 archivos existen y miden 144 × 144', (tester) async {
      for (final dark in [false, true]) {
        for (final key in RegiTypeIcons.keys) {
          final path = RegiTypeIcons.assetOf(key, dark: dark)!;
          final bytes = (await rootBundle.load(path)).buffer.asUint8List();
          final image = await tester.runAsync(() => decodeImageFromList(bytes));
          expect(image!.width, RegiTypeIcons.sourceSize, reason: path);
          expect(image.height, RegiTypeIcons.sourceSize, reason: path);
        }
      }
    });

    testWidgets('cada icono es distinto de los demás', (tester) async {
      final seen = <String>{};
      for (final key in RegiTypeIcons.keys) {
        final bytes = (await rootBundle.load(RegiTypeIcons.assetOf(key)!))
            .buffer
            .asUint8List();
        expect(seen.add(bytes.join(',')), isTrue, reason: key);
      }
    });
  });

  group('dense', () {
    testWidgets('junta el tipo y el resumen en una línea', (tester) async {
      await tester.pumpWidget(
        regiHost(
          const MoveTile(
            dense: true,
            name: 'Flame Charge',
            typeKey: 'fire',
            typeLabel: 'Fuego',
            detail: 'Físico · Pot. 50 · Prec. 100',
            pp: 20,
          ),
        ),
      );

      expect(find.text('Flame Charge'), findsOneWidget);
      expect(
        find.textContaining('FUEGO · Físico · Pot. 50 · Prec. 100'),
        findsOneWidget,
      );
      expect(find.text('FUEGO'), findsNothing);
      expect(find.text('20'), findsOneWidget);
    });

    testWidgets('es más baja que la normal pero mide 48 dp o más', (
      tester,
    ) async {
      const normal = MoveTile(
        name: 'Flame Charge',
        typeKey: 'fire',
        typeLabel: 'Fuego',
        detail: 'Físico · Pot. 50 · Prec. 100',
        pp: 20,
      );
      const dense = MoveTile(
        dense: true,
        name: 'Flame Charge',
        typeKey: 'fire',
        typeLabel: 'Fuego',
        detail: 'Físico · Pot. 50 · Prec. 100',
        pp: 20,
      );
      // En una columna el alto no está acotado, como en las listas de la app.
      await tester.pumpWidget(regiHost(const Column(children: [normal])));
      final tall = tester.getSize(find.byType(MoveTile)).height;
      await tester.pumpWidget(regiHost(const Column(children: [dense])));
      final low = tester.getSize(find.byType(MoveTile)).height;

      expect(low, lessThan(tall));
      expect(low, greaterThanOrEqualTo(48));
    });

    testWidgets('con el texto al 200 % el resumen se parte, no se corta', (
      tester,
    ) async {
      useScreen(tester, const Size(360, 700), textScale: 2);
      await tester.pumpWidget(
        regiHost(
          const MoveTile(
            dense: true,
            name: 'Flame Charge',
            typeKey: 'fire',
            typeLabel: 'Fuego',
            detail: 'Físico · Pot. 50 · Prec. 100',
            pp: 20,
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      final text = tester.widget<Text>(find.textContaining('FUEGO · '));
      expect(text.maxLines, isNull);
      // Los PP bajan al detalle.
      expect(find.text('PP 20'), findsOneWidget);
    });
  });
}
