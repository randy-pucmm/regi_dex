import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/database/preference_keys.dart';
import 'package:regi_dex/core/sync/background_policy.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';

import '../../core/database/database_test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
    addTearDown(db.close);
  });

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('empieza con datos móviles apagados y el resto encendido', () async {
    final c = container();
    expect(c.read(backgroundSyncProvider), const BackgroundSyncPrefs());
    await pumpEventQueue();
  });

  test('cada interruptor cambia solo su valor', () async {
    final c = container();
    c.read(backgroundSyncProvider.notifier)
      ..setAllowMobileData(true)
      ..setArtworks(false);

    expect(
      c.read(backgroundSyncProvider),
      const BackgroundSyncPrefs(allowMobileData: true, artworks: false),
    );
    await pumpEventQueue();
  });

  test('los valores elegidos sobreviven a un reinicio', () async {
    final first = container();
    first.read(backgroundSyncProvider.notifier)
      ..setAllowMobileData(true)
      ..setSprites(false)
      ..setPokemonData(false);
    await pumpEventQueue();

    final restarted = container();
    restarted.read(backgroundSyncProvider);
    await pumpEventQueue();

    expect(
      restarted.read(backgroundSyncProvider),
      const BackgroundSyncPrefs(
        allowMobileData: true,
        sprites: false,
        pokemonData: false,
      ),
    );
  });

  test('un valor guardado inválido cae al valor por defecto', () async {
    await db.preferenceDao.setValue(PreferenceKeys.backgroundSprites, 'quizá');
    final c = container();
    c.read(backgroundSyncProvider);
    await pumpEventQueue();

    expect(c.read(backgroundSyncProvider), const BackgroundSyncPrefs());
  });
}
