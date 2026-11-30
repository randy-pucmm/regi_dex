import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/settings/debug/api_outage.dart';
import 'package:regi_dex/features/settings/presentation/settings_dialog.dart';

import '../../core/database/database_test_helpers.dart';
import '../../helpers/fake_image_cache.dart';
import '../../helpers/ui_test_helpers.dart';

Future<FakeImageCache> _pump(WidgetTester tester, {int bytes = 0}) async {
  useScreen(tester, const Size(400, 1400));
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
