import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/sync/background_policy.dart';
import 'package:regi_dex/features/settings/debug/api_outage.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';
import 'package:regi_dex/features/settings/presentation/settings_dialog.dart';
import 'package:regi_dex/ui/components/hex_choice.dart';

import '../../core/database/database_test_helpers.dart';
import '../../helpers/fake_image_cache.dart';
import '../../helpers/ui_test_helpers.dart';

Future<FakeImageCache> _pump(
  WidgetTester tester, {
  int bytes = 0,
  Size size = const Size(400, 1400),
}) async {
  useScreen(tester, size);
  final db = createTestDatabase();
  addTearDown(db.close);
  final cache = FakeImageCache()..bytes = bytes;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        imageCacheManagerProvider.overrideWithValue(cache),
      ],
      child: regiHost(const SettingsDialog()),
    ),
  );
  await tester.pumpAndSettle();
  return cache;
}

void main() {
  group('botón Listo', () {
    testWidgets('queda fijo abajo, centrado y a todo el ancho al desplazar', (
      tester,
    ) async {
      await _pump(tester, size: const Size(400, 560));
      final listo = find.widgetWithText(HexChoice, 'LISTO');
      final scroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(SettingsDialog),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // Los ajustes no caben en esta pantalla, pero «Listo» se ve sin tocar nada.
      expect(scroll.position.maxScrollExtent, greaterThan(0));
      final dialog = tester.getRect(
        find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first,
      );
      final button = tester.getRect(listo);
      expect(button.bottom, lessThanOrEqualTo(560));
      expect(button.center.dx, closeTo(dialog.center.dx, 0.5));
      expect(button.width, closeTo(dialog.width - 40, 0.5));

      await tester.drag(
        find.descendant(
          of: find.byType(SettingsDialog),
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();

      expect(scroll.position.pixels, greaterThan(0));
      expect(tester.getRect(listo), button);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('con el texto al 200 % sigue visible y no desborda', (
      tester,
    ) async {
      useScreen(tester, const Size(320, 568), textScale: 2);
      final db = createTestDatabase();
      addTearDown(db.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            imageCacheManagerProvider.overrideWithValue(FakeImageCache()),
          ],
          child: regiHost(const SettingsDialog(), textScale: 2),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final button = tester.getRect(find.widgetWithText(HexChoice, 'LISTO'));
      expect(button.bottom, lessThanOrEqualTo(568));
      expect(button.height, greaterThanOrEqualTo(48));

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  });

  testWidgets('Simular API caída enciende y apaga el interruptor', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(find.text('SIMULAR API CAÍDA'));
    await tester.pump();
    expect(
      ProviderScope.containerOf(tester.element(find.byType(SettingsDialog)))
          .read(apiOutageProvider),
      isTrue,
    );

    await tester.tap(find.text('SIMULAR API CAÍDA'));
    await tester.pump();
    expect(
      ProviderScope.containerOf(tester.element(find.byType(SettingsDialog)))
          .read(apiOutageProvider),
      isFalse,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('los cuatro interruptores de Datos arrancan y se alternan', (
    tester,
  ) async {
    await _pump(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsDialog)),
    );

    BackgroundSyncPrefs prefs() => container.read(backgroundSyncProvider);
    expect(prefs(), const BackgroundSyncPrefs());
    for (final label in [
      'DATOS MÓVILES EN SEGUNDO PLANO',
      'SPRITES EN SEGUNDO PLANO',
      'ARTWORKS EN SEGUNDO PLANO',
      'DATOS DE POKÉMON EN SEGUNDO PLANO',
    ]) {
      expect(find.text(label), findsOneWidget);
    }

    await tester.tap(find.text('DATOS MÓVILES EN SEGUNDO PLANO'));
    await tester.tap(find.text('ARTWORKS EN SEGUNDO PLANO'));
    await tester.pump();
    expect(
      prefs(),
      const BackgroundSyncPrefs(allowMobileData: true, artworks: false),
    );

    await tester.tap(find.text('ARTWORKS EN SEGUNDO PLANO'));
    await tester.pump();
    expect(prefs().artworks, isTrue);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  group('caché de imágenes', () {
    const megabytes = 1024 * 1024;

    testWidgets('muestra debajo del botón cuántos MB hay en caché', (
      tester,
    ) async {
      await _pump(tester, bytes: 12 * megabytes + 400 * 1024);

      expect(find.text('12,4 MB en caché'), findsOneWidget);
      final button = tester.getBottomLeft(
        find.text('BORRAR CACHÉ DE IMÁGENES'),
      );
      final size = tester.getTopLeft(find.text('12,4 MB en caché'));
      expect(size.dy, greaterThan(button.dy));

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('con la caché vacía muestra 0,0 MB', (tester) async {
      await _pump(tester);

      expect(find.text('0,0 MB en caché'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('pide confirmación y no borra hasta aceptar', (tester) async {
      final cache = await _pump(tester, bytes: 5 * megabytes);

      await tester.tap(find.text('BORRAR CACHÉ DE IMÁGENES'));
      await tester.pumpAndSettle();

      expect(cache.emptied, 0);
      expect(find.text('¿BORRAR LA CACHÉ?'), findsOneWidget);
      expect(find.textContaining('5,0 MB'), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('cancelar deja la caché como estaba', (tester) async {
      final cache = await _pump(tester, bytes: 5 * megabytes);

      await tester.tap(find.text('BORRAR CACHÉ DE IMÁGENES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('CANCELAR'));
      await tester.pumpAndSettle();

      expect(cache.emptied, 0);
      expect(find.text('¿BORRAR LA CACHÉ?'), findsNothing);
      expect(find.text('5,0 MB en caché'), findsOneWidget);
      expect(find.text('Caché de imágenes borrada'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('aceptar vacía la caché, lo confirma y actualiza los MB', (
      tester,
    ) async {
      final cache = await _pump(tester, bytes: 5 * megabytes);

      await tester.tap(find.text('BORRAR CACHÉ DE IMÁGENES'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('BORRAR'));
      await tester.pumpAndSettle();

      expect(cache.emptied, 1);
      expect(find.text('¿BORRAR LA CACHÉ?'), findsNothing);
      expect(find.text('Caché de imágenes borrada'), findsOneWidget);
      expect(find.text('0,0 MB en caché'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  });
}
