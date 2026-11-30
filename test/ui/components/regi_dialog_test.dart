import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/ui/components/regi_dialog.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../helpers/ui_test_helpers.dart';

import 'package:regi_dex/l10n/l10n.dart';

Widget _app(Widget body, {Widget? footer}) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    theme: RegiThemes.build(RegiVariant.regirock, Brightness.light),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              barrierLabel: 'Cerrar',
              builder: (_) =>
                  RegiDialog(title: 'Ajustes', footer: footer, child: body),
            ),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget body, {Widget? footer}) async {
  await tester.pumpWidget(_app(body, footer: footer));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra el título en mayúsculas y el contenido', (tester) async {
    useScreen(tester, const Size(390, 844));
    await _open(tester, const Text('cuerpo'));

    expect(find.text('AJUSTES'), findsOneWidget);
    expect(find.text('cuerpo'), findsOneWidget);
  });

  testWidgets('se cierra tocando fuera', (tester) async {
    useScreen(tester, const Size(390, 844));
    await _open(tester, const Text('cuerpo'));

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byType(RegiDialog), findsNothing);
  });

  testWidgets('se anuncia como ventana con su título', (tester) async {
    useScreen(tester, const Size(390, 844));
    final handle = tester.ensureSemantics();
    await _open(tester, const Text('cuerpo'));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Ajustes')),
      isSemantics(label: 'Ajustes', scopesRoute: true, namesRoute: true),
    );
    handle.dispose();
  });

  testWidgets('con mucho contenido se desplaza en vez de desbordar', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 480), textScale: 2);
    await _open(
      tester,
      Column(children: [for (var i = 0; i < 30; i++) Text('línea $i')]),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  group('footer', () {
    testWidgets('queda fijo mientras se desplaza el contenido', (tester) async {
      useScreen(tester, const Size(390, 500));
      await _open(
        tester,
        Column(children: [for (var i = 0; i < 40; i++) Text('línea $i')]),
        footer: const SizedBox(
          key: Key('pie'),
          height: 48,
          child: Center(child: Text('pie')),
        ),
      );
      final footer = find.byKey(const Key('pie'));
      final before = tester.getRect(footer);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
      );
      await tester.pumpAndSettle();

      // El contenido se movió (el título salió por arriba) y el pie no.
      expect(tester.getBottomLeft(find.text('AJUSTES')).dy, lessThan(0));
      expect(tester.getRect(footer), before);
      expect(before.bottom, lessThanOrEqualTo(500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('ocupa todo el ancho de la ventana, menos el margen', (
      tester,
    ) async {
      useScreen(tester, const Size(390, 844));
      await _open(
        tester,
        const Text('cuerpo'),
        footer: const SizedBox(key: Key('pie'), height: 48),
      );

      final dialog = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final footer = tester.getRect(find.byKey(const Key('pie')));
      expect(footer.width, dialog.width - 40);
      expect(footer.center.dx, closeTo(dialog.center.dx, 0.5));
    });

    testWidgets('sigue visible con el texto al 200 %', (tester) async {
      useScreen(tester, const Size(320, 480), textScale: 2);
      await _open(
        tester,
        Column(children: [for (var i = 0; i < 30; i++) Text('línea $i')]),
        footer: const SizedBox(key: Key('pie'), height: 48),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.byKey(const Key('pie'))).bottom,
        lessThanOrEqualTo(480),
      );
    });

    testWidgets('sin pie el contenido no cambia', (tester) async {
      useScreen(tester, const Size(390, 844));
      await _open(tester, const Text('cuerpo'));

      expect(find.byKey(const Key('pie')), findsNothing);
      expect(find.text('cuerpo'), findsOneWidget);
    });
  });
}
