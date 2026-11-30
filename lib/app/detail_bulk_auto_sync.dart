import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/sync/background_policy.dart';
import '../core/sync/sync_coordinator.dart';
import '../features/pokemon/data/catalog_local_source.dart';
import '../features/pokemon/data/catalog_sync.dart';
import '../features/pokemon/data/detail_bulk_sync.dart';
import 'background_allowed.dart';
import 'providers.dart';

/// Descarga masiva de los detalles de Pokémon (PokéAPI), en el carril de
/// segundo plano del presupuesto.
final detailBulkSyncProvider = Provider<DetailBulkSync>(
  (ref) => DetailBulkSync(
    remote: ref.watch(pokemonRemoteSourceProvider),
    local: CatalogLocalSource(ref.watch(appDatabaseProvider)),
    coordinator: ref.watch(syncCoordinatorProvider),
    canContinue: () =>
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online &&
        ref.read(backgroundAllowedProvider(BackgroundKind.pokemonData)),
  ),
);

/// El catálogo ligero ya está completo: es lo primero que se sincroniza y la
/// descarga masiva espera a que termine.
bool catalogIsComplete(SyncMetadataRow? catalog) =>
    catalog != null &&
    catalog.lastSuccessAt != null &&
    catalog.status == SyncMetadataStatus.completed &&
    catalog.cursorOffset == 0;

/// Indica si hay que lanzar ahora la descarga masiva de detalles. [bulk] y
/// [catalog] son las filas de `sync_metadata`. No arranca sin catálogo
/// completo, con otra pasada en curso ([running]) ni tras un fallo, que
/// reintenta el planificador con backoff, salvo que [afterReconnect] diga que
/// volvió el servicio.
bool shouldStartDetailBulk({
  required SyncMetadataRow? bulk,
  required SyncMetadataRow? catalog,
  required bool running,
  required bool afterReconnect,
}) {
  if (running || !catalogIsComplete(catalog)) return false;
  return bulk?.status != SyncMetadataStatus.failed || afterReconnect;
}

/// Descarga los detalles que faltan en segundo plano cuando el catálogo está
/// completo, hay servicio y el usuario la permite (interruptor «Datos de
/// Pokémon» y datos móviles). Si la pasada para por agotar el cupo horario de
/// fondo, vuelve a intentarlo cuando se libera. Se lanza sin esperar. Mientras
/// la app esté abierta basta con observarlo.
final detailBulkAutoSyncProvider = Provider<void>((ref) {
  var rows = const <SyncMetadataRow>[];
  var catalogWasComplete = false;
  Timer? wake;

  SyncMetadataRow? entry(String key) {
    for (final row in rows) {
      if (row.resourceKey == key) return row;
    }
    return null;
  }

  void evaluate({bool afterReconnect = false}) {
    final online =
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online;
    final allowed = ref.read(
      backgroundAllowedProvider(BackgroundKind.pokemonData),
    );
    if (!online || !allowed) return;
    final start = shouldStartDetailBulk(
      bulk: entry(DetailBulkSync.resourceKey),
      catalog: entry(CatalogSync.resourceKey),
      running: ref
          .read(syncCoordinatorProvider)
          .isRunning(DetailBulkSync.resourceKey),
      afterReconnect: afterReconnect,
    );
    if (start) {
      unawaited(_run(ref, wake: (timer) => wake = timer, again: evaluate));
    }
  }

  // Solo reacciona cuando el catálogo pasa a completo: la propia descarga
  // escribe en `sync_metadata` y no debe relanzarse a sí misma.
  final subscription = ref.watch(syncMetadataStreamProvider).listen((latest) {
    rows = latest;
    final complete = catalogIsComplete(entry(CatalogSync.resourceKey));
    if (complete && !catalogWasComplete) evaluate();
    catalogWasComplete = complete;
  });
  ref.onDispose(subscription.cancel);
  ref.onDispose(() => wake?.cancel());

  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    final isOnline = next.value?.status == ServiceStatus.online;
    if (isOnline && !wasOnline) evaluate(afterReconnect: true);
  });
  ref.listen(backgroundAllowedProvider(BackgroundKind.pokemonData), (
    previous,
    next,
  ) {
    if (next && previous != true) evaluate();
  });
});

Future<void> _run(
  Ref ref, {
  required void Function(Timer?) wake,
  required void Function() again,
}) async {
  try {
    final bulk = ref.read(detailBulkSyncProvider);
    if (!ref.mounted || await bulk.pendingCount() == 0) return;
    final result = await bulk.run();
    final wait = result.waitFor;
    if (ref.mounted && wait != null && result.pending > 0) {
      wake(Timer(wait + const Duration(seconds: 5), again));
    }
  } catch (_) {
    // El fallo ya queda en sync_metadata y lo reintenta syncRetryProvider.
  }
}
