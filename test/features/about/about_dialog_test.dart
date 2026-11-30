import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/about/presentation/about_dialog.dart';
import 'package:regi_dex/ui/components/hex_choice.dart';
import 'package:regi_dex/ui/tokens/contrast.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';

import '../../helpers/ui_test_helpers.dart';
import '../team_builder/fake_champions_repository.dart';
import '../team_builder/presentation/team_builder_test_host.dart';

Future<void> _open(
  WidgetTester tester, {
  FakeChampionsRepository? champions,
  Size size = const Size(390, 1000),
  double textScale = 1,
}) async {
  useScreen(tester, size, textScale: textScale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        championsRepositoryProvider.overrideWithValue(
          champions ?? testChampions(),
        ),
      ],
      child: regiHost(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showAboutAppDialog(context),
            child: const Text('Abrir'),
          ),
        ),
        textScale: textScale,
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('muestra qué es la app, el equipo y los créditos', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('ACERCA DE'), findsOneWidget);
    expect(find.text('RegiDex'.toUpperCase()), findsOneWidget);
    expect(find.textContaining('Randy A. Germosén'), findsOneWidget);
    expect(find.textContaining('PokéAPI'), findsWidgets);
    expect(find.textContaining('duiker101'), findsOneWidget);
    expect(find.textContaining('SIL OFL'), findsOneWidget);
    expect(find.textContaining('Nintendo'), findsOneWidget);
  });

  testWidgets('todo el texto se lee sobre el fondo oscuro de la ventana', (
    tester,
  ) async {
    await _open(tester, size: const Size(390, 1800));

    final texts = tester.widgetList<Text>(
      find.descendant(
        of: find.byType(AboutAppDialog),
        matching: find.byType(Text),
      ),
    );
    for (final text in texts) {
      final color =
          text.style?.color ??
          DefaultTextStyle.of(tester.element(find.byWidget(text))).style.color;
      expect(
        contrastRatio(color!, RegiInk.panel),
        greaterThanOrEqualTo(4.5),
        reason: text.data ?? text.textSpan?.toPlainText(),
      );
    }
  });

  testWidgets(
    'trae la atribución de Champions, el enlace y la fecha de los datos',
    (tester) async {
      await _open(tester);

      expect(
        find.text('Battle data provided by Pokémon Champions Battle Data'),
        findsOneWidget,
      );
      expect(find.text('https://championsbattledata.com/'), findsOneWidget);
      expect(find.textContaining('Datos de Champions del '), findsOneWidget);
    },
  );

  testWidgets('sin datos descargados lo dice', (tester) async {
    await _open(tester, champions: FakeChampionsRepository());

    expect(
      find.text('Aún no hay datos de Champions descargados.'),
      findsOneWidget,
    );
    expect(
      find.text('Battle data provided by Pokémon Champions Battle Data'),
      findsOneWidget,
    );
  });

  testWidgets('la atribución se anuncia entera al lector de pantalla', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _open(tester);

    expect(
      find.bySemanticsLabel(
        RegExp(
          r'^Battle data provided by Pokémon Champions Battle Data\. Datos de Champions del ',
        ),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('«Cerrar» queda fijo abajo, centrado y a todo el ancho', (
    tester,
  ) async {
    await _open(tester, size: const Size(390, 500));
    final cerrar = find.widgetWithText(HexChoice, 'CERRAR');
    final scroll = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(AboutAppDialog),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    // Los créditos no caben, pero «Cerrar» se ve sin desplazar.
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    final dialog = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );
    final button = tester.getRect(cerrar);
    expect(button.bottom, lessThanOrEqualTo(500));
    expect(button.center.dx, closeTo(dialog.center.dx, 0.5));
    expect(button.width, closeTo(dialog.width - 40, 0.5));

    await tester.drag(
      find.descendant(
        of: find.byType(AboutAppDialog),
        matching: find.byType(SingleChildScrollView),
      ),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();

    expect(scroll.position.pixels, greaterThan(0));
    expect(tester.getRect(cerrar), button);
  });

  testWidgets('«Cerrar» cierra la ventana', (tester) async {
    await _open(tester, size: const Size(390, 1800));

    await tester.tap(find.text('CERRAR'));
    await tester.pumpAndSettle();

    expect(find.text('ACERCA DE'), findsNothing);
  });

  testWidgets('cabe a 320 de ancho con el texto al 200 % y se desplaza', (
    tester,
  ) async {
    await _open(tester, size: const Size(320, 568), textScale: 2);

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('CERRAR'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  test('formatDataDate escribe día, mes, año y hora con ceros', () {
    final moment = DateTime(2026, 1, 5, 7, 3);

    expect(formatDataDate(moment), '05/01/2026 07:03');
  });
}
