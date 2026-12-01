import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/champions_health.dart';
import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/error/failure.dart';
import '../core/network/champions_config.dart';
import '../core/sync/background_policy.dart';
import '../core/sync/sync_coordinator.dart';
import '../features/team_builder/data/champions_bulk_sync.dart';
import 'background_allowed.dart';
import 'providers.dart';

/// Descarga masiva de Champions (índice y uso de cada Pokémon y formato), a
/// ritmo propio y cediendo el paso a lo que el usuario abre.
final championsBulkSyncProvider = Provider<ChampionsBulkSync>(
  (ref) => ChampionsBulkSync(
    sync: ref.watch(championsSyncProvider),
    usageSync: ref.watch(championsUsageSyncProvider),
    local: ref.watch(championsLocalSourceProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
    activity: ref.watch(foregroundActivityProvider),
    canContinue: () =>
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online &&
        backgroundAllowedNow(ref, BackgroundKind.pokemonData),
  ),
);

/// Indica si hay que lanzar ahora la descarga masiva de Champions. [bulk] es
/// la fila de `sync_metadata`. No arranca con otra pasada en curso ([running])
/// ni tras un fallo, que reintenta el planificador con backoff, salvo que
/// [afterReconnect] diga que volvió el servicio.
bool shouldStartChampionsBulk({
  required SyncMetadataRow? bulk,
  required bool running,
  required bool afterReconnect,
}) {
  if (running) return false;
  return bulk?.status != SyncMetadataStatus.failed || afterReconnect;
}

/// Descarga los datos de Champions en segundo plano cuando hay servicio y el
/// usuario la permite (interruptor «Datos de Pokémon» y datos móviles). Si la
/// pasada para por el tope por hora vuelve a intentarlo al liberarse. Se lanza
/// sin esperar. Mientras la app esté abierta basta con observarlo.
final championsAutoSyncProvider = Provider<void>((ref) {
  Timer? wake;

  Future<void> evaluate({bool afterReconnect = false}) async {
    final online =
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online;
    final allowed = backgroundAllowedNow(ref, BackgroundKind.pokemonData);
    if (!online || !allowed) return;
    final row = await ref
        .read(appDatabaseProvider)
        .syncMetadataDao
        .getEntry(ChampionsBulkSync.resourceKey);
    if (!ref.mounted) return;
    final start = shouldStartChampionsBulk(
      bulk: row,
      running: ref
          .read(syncCoordinatorProvider)
          .isRunning(ChampionsBulkSync.resourceKey),
      afterReconnect: afterReconnect,
    );
    if (start) {
      unawaited(
        _run(
          ref,
          wake: (timer) {
            wake?.cancel();
            wake = timer;
          },
          again: evaluate,
        ),
      );
    }
  }

  ref.onDispose(() => wake?.cancel());

  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    final isOnline = next.value?.status == ServiceStatus.online;
    if (isOnline && !wasOnline) {
      // Un fallo de antes de volver la red ya no cuenta: la pasada que sigue
      // (o la próxima llamada) dirá cómo está Champions ahora.
      ref.read(championsHealthProvider).reset();
      unawaited(evaluate(afterReconnect: true));
    }
  }, fireImmediately: true);
  ref.listen(backgroundAllowedProvider(BackgroundKind.pokemonData), (
    previous,
    next,
  ) {
    if (next && previous != true) unawaited(evaluate());
  });
});

Future<void> _run(
  Ref ref, {
  required void Function(Timer) wake,
  required Future<void> Function({bool afterReconnect}) again,
}) async {
  try {
    final bulk = ref.read(championsBulkSyncProvider);
    final indexIsFresh = await ref.read(championsSyncProvider).isFresh();
    if (!ref.mounted) return;
    if (indexIsFresh && await bulk.pendingCount() == 0) {
      // Todo está en local y no hay nada que pedir: sin una llamada, el
      // indicador se quedaría en «Sin consultar» (o en el fallo anterior).
      if (ref.read(championsHealthProvider).current != ApiHealth.ok) {
        await bulk.probe();
      }
      return;
    }
    final result = await bulk.run();
    final wait = result.waitFor;
    if (ref.mounted && wait != null && result.pending > 0) {
      wake(Timer(wait + const Duration(seconds: 5), () => again()));
    }
  } catch (error) {
    // Un fallo corta la pasada y se espera un rato largo antes de volver a
    // pedir: insistir sobre un servicio que no responde (o que limita) solo
    // empeora las cosas. Al volver la red se comprueba antes (`evaluate`).
    if (!ref.mounted) return;
    final cooldown = switch (error) {
      RateLimitFailure(:final retryAfter)
          when retryAfter > championsFailureCooldown =>
        retryAfter,
      _ => championsFailureCooldown,
    };
    wake(Timer(cooldown, () => again(afterReconnect: true)));
  }
}
