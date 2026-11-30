import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/sync/background_policy.dart';
import '../features/pokemon/data/artwork_sync.dart';
import '../features/pokemon/data/catalog_sync.dart';
import 'background_allowed.dart';
import 'image_auto_sync.dart';
import 'providers.dart';

/// Descarga los artworks en segundo plano cuando el catálogo está completo,
/// hay servicio y el usuario la permite (interruptor «Artworks» y datos
/// móviles). Usa las mismas reglas que los sprites (`shouldStartImageSync`) y
/// se salta lo que ya está en la caché. Se lanza sin esperar. Mientras la app
/// esté abierta basta con observarlo.
final artworkAutoSyncProvider = Provider<void>((ref) {
  var rows = const <SyncMetadataRow>[];

  SyncMetadataRow? entry(String key) {
    for (final row in rows) {
      if (row.resourceKey == key) return row;
    }
    return null;
  }

  void evaluate({bool afterReconnect = false}) {
    final online =
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online;
    if (!online ||
        !ref.read(backgroundAllowedProvider(BackgroundKind.artworks))) {
      return;
    }
    final start = shouldStartImageSync(
      images: entry(ArtworkSync.resourceKey),
      catalog: entry(CatalogSync.resourceKey),
      running: ref
          .read(syncCoordinatorProvider)
          .isRunning(ArtworkSync.resourceKey),
      afterReconnect: afterReconnect,
    );
    if (start) unawaited(_run(ref));
  }

  final subscription = ref.watch(syncMetadataStreamProvider).listen((latest) {
    rows = latest;
    evaluate();
  });
  ref.onDispose(subscription.cancel);

  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    final isOnline = next.value?.status == ServiceStatus.online;
    if (isOnline && !wasOnline) evaluate(afterReconnect: true);
  });
  ref.listen(backgroundAllowedProvider(BackgroundKind.artworks), (
    previous,
    next,
  ) {
    if (next && previous != true) evaluate();
  });
});

Future<void> _run(Ref ref) async {
  try {
    if (ref.mounted) await ref.read(artworkSyncProvider).run();
  } catch (_) {
    // El fallo ya queda en sync_metadata y lo reintenta syncRetryProvider.
  }
}
