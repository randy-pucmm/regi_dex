import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/sync/sync_coordinator.dart';
import '../features/pokemon/data/static_image_sync.dart';
import 'providers.dart';

/// Indica si hay que lanzar ahora la descarga de las imágenes fijas. [row] es
/// su fila de `sync_metadata` y [expected] cuántas son. Una pasada fallida no se
/// relanza aquí (la reintenta el planificador con backoff) salvo que
/// [afterReconnect] diga que volvió el servicio.
bool shouldStartStaticImageSync({
  required SyncMetadataRow? row,
  required int expected,
  required bool running,
  required bool afterReconnect,
}) {
  if (running || !staticImagesNeedSync(row, expected)) return false;
  return row?.status != SyncMetadataStatus.failed || afterReconnect;
}

/// Baja en segundo plano las imágenes fijas (Regis) en cuanto hay servicio,
/// sin esperar al catálogo. Se lanza sin esperar, así que no bloquea nada.
/// Mientras la app esté abierta basta con observarlo.
///
/// Cada cambio en `sync_metadata` solo sirve de aviso: la decisión se toma con
/// la fila leída en ese momento, porque los avisos llegan tarde y una fila
/// «en curso» ya vieja volvería a lanzar la pasada una y otra vez.
final staticImageAutoSyncProvider = Provider<void>((ref) {
  Future<void> evaluate({bool afterReconnect = false}) async {
    final online =
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online;
    if (!online) return;
    final sync = ref.read(staticImageSyncProvider);
    final row = await ref
        .read(appDatabaseProvider)
        .syncMetadataDao
        .getEntry(StaticImageSync.resourceKey);
    if (!ref.mounted) return;
    final start = shouldStartStaticImageSync(
      row: row,
      expected: sync.urls.length,
      running: ref
          .read(syncCoordinatorProvider)
          .isRunning(StaticImageSync.resourceKey),
      afterReconnect: afterReconnect,
    );
    if (start) unawaited(_run(ref));
  }

  final subscription = ref
      .watch(syncMetadataStreamProvider)
      .listen((_) => unawaited(evaluate()));
  ref.onDispose(subscription.cancel);

  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    final isOnline = next.value?.status == ServiceStatus.online;
    if (isOnline && !wasOnline) unawaited(evaluate(afterReconnect: true));
  });
});

Future<void> _run(Ref ref) async {
  try {
    if (ref.mounted) await ref.read(staticImageSyncProvider).run();
  } catch (_) {
    // El fallo ya queda en sync_metadata y lo reintenta syncRetryProvider.
  }
}
