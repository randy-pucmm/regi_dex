import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/l10n/l10n.dart';
import 'package:regi_dex/ui/components/regi_sheet.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../helpers/ui_test_helpers.dart';

/// App con un Navigator interno (como el de la carcasa) y un botón que abre la
/// hoja con [body] y, si se da, con [footer] fijo abajo.
Widget _app(Widget body, {Widget? footer}) {
  final inner = GlobalKey<NavigatorState>();
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('es'),
    theme: RegiThemes.build(RegiVariant.regirock, Brightness.light),
    home: Scaffold(
      body: Navigator(
        key: inner,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () => showRegiSheet<String>(
                context,
                title: 'Filtros',
                builder: (_) => body,
                footerBuilder: footer == null ? null : (_) => footer,
              ),
              child: const Text('abrir'),
            ),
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

    expect(find.text('FILTROS'), findsOneWidget);
    expect(find.text('cuerpo'), findsOneWidget);
  });

  testWidgets('sube pegada abajo, sobre el navegador raíz', (tester) async {
    useScreen(tester, const Size(390, 844));
    await _open(tester, const Text('cuerpo'));

    final sheet = tester.getRect(find.byType(RegiSheet));
    expect(sheet.bottom, 844);
    // El navegador interno no la contiene: es una ruta del raíz.
    final inner = find.descendant(
      of: find.byType(Navigator).last,
      matching: find.byType(RegiSheet),
    );
    expect(inner, findsNothing);
  });

  testWidgets('se cierra tocando fuera', (tester) async {
    useScreen(tester, const Size(390, 844));
    await _open(tester, const Text('cuerpo'));

    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    expect(find.byType(RegiSheet), findsNothing);
  });

  testWidgets('se anuncia como ventana con su título', (tester) async {
    useScreen(tester, const Size(390, 844));
    final handle = tester.ensureSemantics();
    await _open(tester, const Text('cuerpo'));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Filtros')),
      isSemantics(label: 'Filtros', scopesRoute: true, namesRoute: true),
    );
    handle.dispose();
  });

  testWidgets('con mucho contenido se desplaza y deja ver lo de atrás', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 480), textScale: 2);
    await _open(
      tester,
      Column(children: [for (var i = 0; i < 30; i++) Text('línea $i')]),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    // Como mucho tres cuartos de la pantalla.
    expect(
      tester.getSize(find.byType(RegiSheet)).height,
      lessThanOrEqualTo(480 * 0.75 + 0.5),
    );
  });

  testWidgets('el pie queda fijo mientras el contenido se desplaza', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 480), textScale: 2);
    await _open(
      tester,
      Column(children: [for (var i = 0; i < 30; i++) Text('línea $i')]),
      footer: const Text('pie'),
    );

    final footer = find.text('pie');
    final first = find.text('línea 0');
    final footerBefore = tester.getRect(footer);
    final firstBefore = tester.getRect(first);
    // Visible, dentro de la hoja y por debajo del contenido.
    expect(footerBefore.bottom, lessThanOrEqualTo(480));
    expect(
      find.descendant(of: find.byType(SingleChildScrollView), matching: footer),
      findsNothing,
    );

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(footer), footerBefore);
    expect(tester.getRect(first).top, lessThan(firstBefore.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin pie no cambia nada: el contenido ocupa toda la hoja', (
    tester,
  ) async {
    useScreen(tester, const Size(390, 844));
    await _open(tester, const Text('cuerpo'));

    expect(find.text('pie'), findsNothing);
    expect(find.byType(RegiSheet), findsOneWidget);
  });

  testWidgets('deja sitio al teclado', (tester) async {
    useScreen(tester, const Size(390, 844));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await _open(tester, const Text('cuerpo'));

    // El contenido termina sobre el teclado (844 - 300).
    expect(
      tester.getRect(find.byType(SingleChildScrollView)).bottom,
      lessThanOrEqualTo(544),
    );
  });
}
