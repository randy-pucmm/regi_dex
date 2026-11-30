import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/hexagon_border.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/components/shell_status_band.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../helpers/ui_test_helpers.dart';

import 'package:regi_dex/l10n/l10n.dart';

const _indicators = [
  ShellIndicator(
    label: 'RED',
    color: RegiLedColors.online,
    semanticsLabel: 'Red: conectada',
  ),
  ShellIndicator(
    label: 'API',
    color: RegiLedColors.online,
    semanticsLabel: 'API: disponible',
  ),
  ShellIndicator(
    label: 'DATOS',
    color: RegiLedColors.online,
    semanticsLabel: 'Datos: remotos',
  ),
];

Widget _shell({
  Brightness brightness = Brightness.dark,
  RegiVariant variant = RegiVariant.regirock,
  double textScale = 1,
  VoidCallback? onHome,
  bool withBand = true,
  Widget child = const Text('contenido'),
}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    theme: RegiThemes.build(variant, brightness),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: app!,
    ),
    home: PokedexShell(
      statusLabel: 'Sin conexión',
      statusColor: RegiLedColors.offline,
      updatedLabel: 'ACT. 10:42',
      indicators: _indicators,
      lens: const ShellLens(ringColor: RegiLedColors.online, child: SizedBox()),
      statusBand: withBand
          ? const ShellStatusBand(
              color: RegiLedColors.online,
              title: 'En línea',
              subtitle: 'Datos remotos · actualizado 10:42',
            )
          : null,
      bottomBar: onHome == null ? null : ShellHomeButton(onPressed: onHome),
      child: child,
    ),
  );
}

void main() {
  group('HexagonBorder', () {
    const rect = Rect.fromLTWH(0, 0, 100, 40);

    test('vertical: los vértices están arriba y abajo', () {
      final path = const HexagonBorder().getOuterPath(rect);
      expect(path.contains(const Offset(50, 20)), isTrue);
      expect(path.contains(const Offset(2, 2)), isFalse);
      expect(path.contains(const Offset(98, 38)), isFalse);
      expect(path.getBounds(), rect);
    });

    test('horizontal: los vértices están a los lados', () {
      final path = const HexagonBorder(
        pointAxis: Axis.horizontal,
        depth: 15,
      ).getOuterPath(rect);
      expect(path.contains(const Offset(50, 2)), isTrue);
      expect(path.contains(const Offset(2, 2)), isFalse);
      expect(path.contains(const Offset(1, 20)), isTrue);
      expect(path.getBounds(), rect);
    });

    test('el camino interior se reduce con el grosor del borde', () {
      const border = HexagonBorder(side: BorderSide(width: 4));
      expect(border.getInnerPath(rect).getBounds().width, lessThan(100));
      expect(border.dimensions, const EdgeInsets.all(4));
    });
  });

  group('PokedexShell', () {
    testWidgets('muestra cabecera, título, banda y contenido', (tester) async {
      useScreen(tester, const Size(390, 844));
      await tester.pumpWidget(_shell());

      expect(find.text('ACT. 10:42'), findsOneWidget);
      for (final label in ['RED', 'API', 'DATOS']) {
        expect(find.text(label), findsOneWidget);
      }
      for (final letter in ['R', 'E', 'G', 'I', 'D', 'X']) {
        expect(find.text(letter), findsWidgets);
      }
      expect(find.text('SIN CONEXIÓN'), findsOneWidget);
      expect(find.text('EN LÍNEA'), findsOneWidget);
      expect(find.text('Datos remotos · actualizado 10:42'), findsOneWidget);
      expect(find.text('contenido'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la banda de estado es opcional y sin ella la cabecera baja '
        'menos', (tester) async {
      useScreen(tester, const Size(390, 844));
      await tester.pumpWidget(_shell());
      final contentTopWithBand = tester.getTopLeft(find.text('contenido')).dy;
      expect(find.byType(ShellStatusBand), findsOneWidget);

      await tester.pumpWidget(_shell(withBand: false));

      expect(find.byType(ShellStatusBand), findsNothing);
      expect(find.text('RED'), findsOneWidget);
      expect(find.text('ACT. 10:42'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('contenido')).dy,
        lessThan(contentTopWithBand),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('el botón «Inicio» mide ≥ 48 dp y responde al toque', (
      tester,
    ) async {
      useScreen(tester, const Size(390, 844));
      var taps = 0;
      await tester.pumpWidget(_shell(onHome: () => taps++));

      final size = tester.getSize(find.byType(ShellHomeButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.tap(find.text('Inicio'));
      expect(taps, 1);
    });

    testWidgets('«Inicio» vibra levemente al tocarlo', (tester) async {
      useScreen(tester, const Size(390, 844));
      final haptics = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(_shell(onHome: () {}));

      await tester.tap(find.text('Inicio'));

      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('expone título, indicadores y banda a los lectores', (
      tester,
    ) async {
      useScreen(tester, const Size(390, 844));
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_shell(onHome: () {}));

      expect(find.bySemanticsLabel('RegiDex'), findsOneWidget);
      expect(find.bySemanticsLabel('Red: conectada'), findsOneWidget);
      expect(find.bySemanticsLabel('API: disponible'), findsOneWidget);
      expect(find.bySemanticsLabel('Datos: remotos'), findsOneWidget);
      expect(
        find.bySemanticsLabel('En línea. Datos remotos · actualizado 10:42'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Inicio'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('se construye sin desbordar en los doce temas', (tester) async {
      useScreen(tester, const Size(390, 844));
      for (final variant in RegiVariant.values) {
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            _shell(variant: variant, brightness: brightness, onHome: () {}),
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '${variant.displayName} ${brightness.name}',
          );
        }
      }
    });

    testWidgets('no desborda en 320×568 con el texto al 200 %', (tester) async {
      useScreen(tester, const Size(320, 568));
      await tester.pumpWidget(_shell(textScale: 2, onHome: () {}));
      expect(tester.takeException(), isNull);
      expect(find.text('contenido'), findsOneWidget);
    });
  });

  group('ShellBarButton', () {
    testWidgets('sin insignia solo muestra el icono y el nombre', (
      tester,
    ) async {
      await tester.pumpWidget(
        regiHost(
          ShellBarButton(icon: Icons.search, label: 'Buscar', onPressed: () {}),
        ),
      );

      expect(find.text('Buscar'), findsOneWidget);
      expect(find.byType(Badge), findsOneWidget);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
    });

    testWidgets('con insignia dibuja el número sobre el icono', (tester) async {
      await tester.pumpWidget(
        regiHost(
          ShellBarButton(
            icon: Icons.filter_list,
            label: 'Filtros',
            badge: 3,
            onPressed: () {},
          ),
        ),
      );

      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isTrue);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('una insignia en 0 no se dibuja', (tester) async {
      await tester.pumpWidget(
        regiHost(
          ShellBarButton(
            icon: Icons.filter_list,
            label: 'Filtros',
            badge: 0,
            onPressed: () {},
          ),
        ),
      );

      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
    });

    testWidgets('el lector de pantalla oye semanticsLabel en vez del nombre', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        regiHost(
          ShellBarButton(
            icon: Icons.filter_list,
            label: 'Filtros',
            badge: 2,
            semanticsLabel: 'Filtros y orden, 2 activos',
            onPressed: () {},
          ),
        ),
      );

      expect(
        find.bySemanticsLabel('Filtros y orden, 2 activos'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Filtros'), findsNothing);
      handle.dispose();
    });
  });

  group('ShellStatusBand', () {
    testWidgets('con onTap es un botón accesible', (tester) async {
      var taps = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('es'),
          theme: RegiThemes.build(RegiVariant.regirock, Brightness.dark),
          home: Scaffold(
            body: ShellStatusBand(
              color: RegiLedColors.sync,
              title: 'Sincronizando',
              subtitle: 'En línea',
              onTap: () => taps++,
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(ShellStatusBand)),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSize(find.byType(ShellStatusBand)).height,
        greaterThanOrEqualTo(48),
      );

      await tester.tap(find.byType(ShellStatusBand));
      expect(taps, 1);
      handle.dispose();
    });
  });
}
