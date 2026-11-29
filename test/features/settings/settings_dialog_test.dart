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

Future<FakeImageCache> _pump(WidgetTester tester) async {
  useScreen(tester, const Size(400, 1400));
  final db = createTestDatabase();
  addTearDown(db.close);
  final cache = FakeImageCache();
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

  testWidgets('Borrar caché de imágenes vacía la caché y lo confirma', (
    tester,
  ) async {
    final cache = await _pump(tester);

    await tester.tap(find.text('BORRAR CACHÉ DE IMÁGENES'));
    await tester.pump();

    expect(cache.emptied, 1);
    expect(find.text('Caché de imágenes borrada'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
