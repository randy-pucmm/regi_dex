import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';

import '../../helpers/ui_test_helpers.dart';

void main() {
  group('HexButton', () {
    testWidgets('muestra el nombre en mayúsculas y responde al toque', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        regiHost(
          HexButton(
            label: 'Favoritos',
            color: RegiHubColors.favorites,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.text('FAVORITOS'), findsOneWidget);
      expect(
        tester.getSize(find.byType(HexButton)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.byType(HexButton));
      expect(taps, 1);
    });

    testWidgets('se anuncia como botón con su nombre', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          HexButton(
            label: 'Trivia',
            color: RegiHubColors.trivia,
            onPressed: () {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(HexButton)),
        isSemantics(label: 'Trivia', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('no desborda estrecho y con el texto al 200 %', (tester) async {
      await tester.pumpWidget(
        regiHost(
          SizedBox(
            width: 96,
            child: HexButton(
              label: 'Favoritos',
              color: RegiHubColors.favorites,
              onPressed: () {},
            ),
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('sin onPressed queda deshabilitado y sin toque', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          const HexButton(
            label: 'Sincronizar ahora',
            color: RegiHubColors.trivia,
            onPressed: null,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(HexButton)),
        isSemantics(
          label: 'Sincronizar ahora',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      await tester.tap(find.byType(HexButton), warnIfMissed: false);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  });

  testWidgets('HexIconButton mide al menos 48 dp, se anuncia y responde', (
    tester,
  ) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      regiHost(
        HexIconButton(
          icon: Icons.tune,
          label: 'Ajustes',
          labelColor: Colors.white,
          onPressed: () => taps++,
        ),
      ),
    );

    final size = tester.getSize(find.byType(HexIconButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(find.byType(HexIconButton)),
      isSemantics(label: 'Ajustes', isButton: true, hasTapAction: true),
    );

    await tester.tap(find.byType(HexIconButton));
    expect(taps, 1);
    handle.dispose();
  });

  group('OctagonHubButton', () {
    testWidgets('muestra el nombre y el contenido, y responde al toque', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        regiHost(
          OctagonHubButton(
            label: 'Catálogo',
            onPressed: () => taps++,
            child: const Text('ojos'),
          ),
        ),
      );

      expect(find.text('CATÁLOGO'), findsOneWidget);
      expect(find.text('ojos'), findsOneWidget);
      await tester.tap(find.text('CATÁLOGO'));
      expect(taps, 1);
    });

    testWidgets('no lleva bordes: ni el octógono ni el nombre', (tester) async {
      await tester.pumpWidget(
        regiHost(
          OctagonHubButton(
            label: 'Pokémon',
            size: 200,
            onPressed: () {},
            child: const Text('ojos'),
          ),
        ),
      );

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(OctagonHubButton),
          matching: find.byType(Material),
        ),
      );
      expect((material.shape! as OutlinedBorder).side, BorderSide.none);
      // Sin placa del nombre ni marcos: solo el texto sobre el octógono.
      expect(
        find.descendant(
          of: find.byType(OctagonHubButton),
          matching: find.byType(DecoratedBox),
        ),
        findsNothing,
      );
      expect(find.text('POKÉMON'), findsOneWidget);
    });

    testWidgets('se anuncia como botón y no desborda a 150 de ancho al 200 %', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          OctagonHubButton(label: 'Catálogo', size: 150, onPressed: () {}),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.byType(OctagonHubButton)),
        isSemantics(label: 'Catálogo', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });
  });

  group('vibración leve al tocar', () {
    late List<Object?> haptics;

    setUp(() {
      haptics = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              haptics.add(call.arguments);
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('HexButton, HexIconButton y OctagonHubButton vibran una vez', (
      tester,
    ) async {
      await tester.pumpWidget(
        regiHost(
          Column(
            children: [
              HexButton(
                label: 'Favoritos',
                color: RegiHubColors.favorites,
                onPressed: () {},
              ),
              HexIconButton(
                icon: Icons.tune,
                label: 'Ajustes',
                labelColor: Colors.white,
                onPressed: () {},
              ),
              OctagonHubButton(label: 'Catálogo', size: 150, onPressed: () {}),
            ],
          ),
        ),
      );

      await tester.tap(find.byType(HexButton));
      expect(haptics, ['HapticFeedbackType.lightImpact']);
      await tester.tap(find.byType(HexIconButton));
      expect(haptics, hasLength(2));
      await tester.tap(find.byType(OctagonHubButton));
      expect(haptics, hasLength(3));
    });

    testWidgets('un botón deshabilitado no vibra', (tester) async {
      await tester.pumpWidget(
        regiHost(
          const HexButton(
            label: 'Sincronizar ahora',
            color: RegiHubColors.trivia,
            onPressed: null,
          ),
        ),
      );

      await tester.tap(find.byType(HexButton), warnIfMissed: false);
      expect(haptics, isEmpty);
    });
  });

  group('HexIconButton', () {
    testWidgets('muestra el icono y el nombre en mayúsculas', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        regiHost(
          HexIconButton(
            icon: Icons.straighten,
            label: 'Datos',
            labelColor: RegiInk.onShell,
            onPressed: () => taps++,
          ),
        ),
      );

      expect(find.text('DATOS'), findsOneWidget);
      expect(find.byIcon(Icons.straighten), findsOneWidget);
      await tester.tap(find.byType(HexIconButton));
      expect(taps, 1);
    });

    testWidgets('sin onPressed queda deshabilitado y muestra su nota', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          const HexIconButton(
            icon: Icons.account_tree_outlined,
            label: 'Evoluciones',
            labelColor: RegiInk.onShell,
            note: 'No evoluciona.',
            onPressed: null,
          ),
        ),
      );

      expect(find.text('No evoluciona.'), findsOneWidget);
      final icon = tester.widget<Icon>(
        find.byIcon(Icons.account_tree_outlined),
      );
      expect(icon.color, RegiInk.onShellMuted);
      expect(
        tester.getSemantics(find.byType(HexIconButton)),
        isSemantics(
          label: 'Evoluciones, No evoluciona.',
          isButton: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('con el texto al 200 % el nombre se reduce y no desborda', (
      tester,
    ) async {
      useScreen(tester, const Size(320, 600), textScale: 2);
      await tester.pumpWidget(
        regiHost(
          Row(
            children: [
              for (final label in ['Formas', 'Datos', 'Evoluciones'])
                Expanded(
                  child: HexIconButton(
                    icon: Icons.straighten,
                    label: label,
                    labelColor: RegiInk.onShell,
                    note: 'Normal',
                    onPressed: () {},
                  ),
                ),
            ],
          ),
          textScale: 2,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('EVOLUCIONES'), findsOneWidget);
    });
  });
}
