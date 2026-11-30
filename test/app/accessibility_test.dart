// RNF-ACC-01, 03 y 04 en las pantallas reales: con el texto al 200 % nada
// desborda y todo lo que se toca mide 48 dp y tiene etiqueta. El contraste
// (RNF-ACC-02) está en theme_contrast_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/app.dart';
import 'package:regi_dex/app/favorite_pins.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/router.dart';
import 'package:regi_dex/core/sync/sync_status.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/settings/presentation/appearance_controller.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/components/regi_sheet.dart';
import 'package:regi_dex/ui/components/status_led.dart';

import '../core/connectivity/connectivity_fakes.dart';
import '../core/database/database_test_helpers.dart';
import '../features/pokemon/fake_pokemon_repository.dart';
import '../helpers/fake_image_cache.dart';
import '../helpers/ui_test_helpers.dart';

class _Catalog extends FakePokemonRepository {
  @override
  Stream<List<Pokemon>> watchPokemon(query) => Stream.value(const [
    Pokemon(
      id: 1,
      name: 'bulbasaur',
      baseStatTotal: 318,
      types: [PokemonTypeRef(id: 12, name: 'grass', nameEs: 'Planta')],
    ),
  ]);
}

Future<void> _check(WidgetTester tester, String screen) async {
  printOnFailure(screen);
  expect(tester.takeException(), isNull, reason: screen);
  await expectLater(
    tester,
    meetsGuideline(androidTapTargetGuideline),
    reason: screen,
  );
  await expectLater(
    tester,
    meetsGuideline(labeledTapTargetGuideline),
    reason: screen,
  );
}

void main() {
  for (final language in ['es', 'en']) {
    testWidgets('las pantallas cumplen con el texto al 200 % ($language)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      useScreen(tester, const Size(360, 740), textScale: 2);
      reduceMotion(tester);
      final db = createTestDatabase();
      addTearDown(db.close);
      await seedReference(db);
      await upsertBulbasaur(db);
      await db.preferenceDao.setValue(languagePreferenceKey, language);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            networkSourceProvider.overrideWithValue(FakeNetworkSource()),
            healthCheckerProvider.overrideWithValue(FakeHealthChecker()),
            pokemonRepositoryProvider.overrideWithValue(_Catalog()),
            pokemonDetailRefreshProvider(1).overrideWith((ref) => true),
            imageCacheManagerProvider.overrideWithValue(FakeImageCache()),
            favoritePinsProvider.overrideWithValue(null),
            favoriteIdsProvider.overrideWith((ref) => Stream.value({1})),
            syncStatusProvider.overrideWith(
              (ref) => Stream.value(SyncStatus.inactiva),
            ),
          ],
          child: const RegiDexApp(),
        ),
      );
      await tester.pumpAndSettle();
      final router = ProviderScope.containerOf(
        tester.element(find.byType(RegiDexApp)),
      ).read(routerProvider);
      final es = language == 'es';

      for (final route in [
        '/',
        '/catalog',
        '/favorites',
        '/trivia',
        '/team-builder',
        '/pokemon/1',
      ]) {
        router.go(route);
        await tester.pumpAndSettle();
        await _check(tester, route);
      }

      await tester.tap(find.byTooltip(es ? 'Compartir' : 'Share'));
      await tester.pumpAndSettle();
      await _check(tester, 'Pokémon Card');
      Navigator.of(tester.element(find.byType(Dialog))).pop();
      await tester.pumpAndSettle();

      for (final (button, view) in [
        (es ? 'Combate' : 'Battle', 'Detalle: combate'),
        (es ? 'Movimientos' : 'Moves', 'Detalle: movimientos'),
      ]) {
        await tester.tap(find.widgetWithText(ShellBarButton, button));
        await tester.pumpAndSettle();
        await _check(tester, view);
      }

      router.go('/catalog');
      await tester.pumpAndSettle();
      await _check(tester, 'Catálogo con su barra');
      for (final (button, sheet) in [
        (es ? 'Buscar' : 'Search', 'Búsqueda'),
        (es ? 'Filtros' : 'Filters', 'Filtros'),
      ]) {
        await tester.tap(find.widgetWithText(ShellBarButton, button));
        await tester.pumpAndSettle();
        await _check(tester, sheet);
        await tester.tapAt(const Offset(180, 10));
        await tester.pumpAndSettle();
        expect(find.byType(RegiSheet), findsNothing, reason: sheet);
      }

      router.go('/');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(StatusLed));
      await tester.pumpAndSettle();
      await _check(tester, 'Estado de conexión');
      await tester.tapAt(const Offset(4, 736));
      await tester.pumpAndSettle();

      await tester.tap(find.text(es ? 'ACERCA DE' : 'ABOUT'));
      await tester.pumpAndSettle();
      await _check(tester, 'Acerca de');
      Navigator.of(tester.element(find.byType(Dialog))).pop();
      await tester.pumpAndSettle();

      await tester.tap(find.text(es ? 'AJUSTES' : 'SETTINGS'));
      await tester.pumpAndSettle();
      await _check(tester, 'Ajustes');

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      semantics.dispose();
    });
  }
}
