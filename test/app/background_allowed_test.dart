import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/background_allowed.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/sync/background_policy.dart';
import 'package:regi_dex/features/settings/presentation/background_sync_controller.dart';

import '../core/connectivity/connectivity_fakes.dart';
import '../core/database/database_test_helpers.dart';

void main() {
  test('sigue a la red activa y a los interruptores de Ajustes', () async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final network = FakeNetworkSource();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        networkSourceProvider.overrideWithValue(network),
        healthCheckerProvider.overrideWithValue(FakeHealthChecker()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(serviceStatusProvider, (_, _) {});
    container.listen(
      backgroundAllowedProvider(BackgroundKind.pokemonData),
      (_, _) {},
    );
    await pumpEventQueue();

    bool allowed() =>
        container.read(backgroundAllowedProvider(BackgroundKind.pokemonData));
    expect(allowed(), isTrue, reason: 'Wi-Fi');

    network.change(NetworkKind.mobile);
    await pumpEventQueue();
    expect(allowed(), isFalse, reason: 'datos móviles apagados');

    container.read(backgroundSyncProvider.notifier).setAllowMobileData(true);
    await pumpEventQueue();
    expect(allowed(), isTrue, reason: 'datos móviles permitidos');

    container.read(backgroundSyncProvider.notifier).setPokemonData(false);
    await pumpEventQueue();
    expect(allowed(), isFalse, reason: 'interruptor apagado');
  });
}
