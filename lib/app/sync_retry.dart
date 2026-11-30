import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/sync/sync_retry_scheduler.dart';
import '../features/pokemon/data/artwork_sync.dart';
import '../features/pokemon/data/catalog_sync.dart';
import '../features/pokemon/data/detail_bulk_sync.dart';
import '../features/pokemon/data/detail_sync.dart';
import '../features/pokemon/data/image_sync.dart';
import '../features/pokemon/data/static_image_sync.dart';
import '../features/team_builder/data/champions_bulk_sync.dart';
import '../features/team_builder/data/champions_sync.dart';
import '../features/team_builder/data/champions_usage_sync.dart';
import '../features/team_builder/domain/team_format.dart';
import 'champions_auto_sync.dart';
import 'detail_bulk_auto_sync.dart';
import 'providers.dart';

/// Claves de `sync_metadata` que se reintentan solas: catálogo, imágenes
/// (del catálogo y fijas), detalles, artworks y Champions (índice, uso y la
/// descarga masiva). La referencia no está: la vuelve a pedir
/// el catálogo.
bool isRetryable(String resourceKey) =>
    resourceKey == CatalogSync.resourceKey ||
    resourceKey == ImageSync.resourceKey ||
    resourceKey == StaticImageSync.resourceKey ||
    resourceKey == DetailBulkSync.resourceKey ||
    resourceKey == ArtworkSync.resourceKey ||
    resourceKey == ChampionsSync.resourceKey ||
    resourceKey == ChampionsBulkSync.resourceKey ||
    resourceKey.startsWith(ChampionsUsageSync.keyPrefix) ||
    resourceKey.startsWith(DetailSync.keyPrefix);

/// Reintenta solas las sincronizaciones fallidas, con el backoff y el
/// `Retry-After` que dejó el coordinador en `sync_metadata` (OF-15). Se
/// retoman al volver el servicio. Mientras la app esté abierta basta con
/// observarlo.
final syncRetryProvider = Provider<void>((ref) {
  final scheduler = SyncRetryScheduler(
    rows: ref.watch(syncMetadataStreamProvider),
    isOnline: () =>
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online,
    retry: (key) => _retry(ref, key),
    handles: isRetryable,
  )..start();
  ref.onDispose(scheduler.dispose);

  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    final isOnline = next.value?.status == ServiceStatus.online;
    if (isOnline && !wasOnline) scheduler.onServiceOnline();
  });
});

Future<void> _retry(Ref ref, String key) async {
  if (!ref.mounted) return;
  if (key == CatalogSync.resourceKey) {
    await ref.read(refreshCatalogProvider)();
  } else if (key == ImageSync.resourceKey) {
    await ref.read(imageSyncProvider).run();
  } else if (key == StaticImageSync.resourceKey) {
    await ref.read(staticImageSyncProvider).run();
  } else if (key == ChampionsSync.resourceKey) {
    await ref.read(championsSyncProvider).sync(force: true);
  } else if (key == ChampionsBulkSync.resourceKey) {
    await ref.read(championsBulkSyncProvider).run();
  } else if (key.startsWith(ChampionsUsageSync.keyPrefix)) {
    // `champions-usage:{formato}:{id}`.
    final parts = key.substring(ChampionsUsageSync.keyPrefix.length).split(':');
    final format = TeamFormat.fromApiName(parts.first);
    if (format != null && parts.length > 1) {
      await ref
          .read(championsUsageSyncProvider)
          .sync(parts.sublist(1).join(':'), format, force: true);
    }
  } else if (key == ArtworkSync.resourceKey) {
    await ref.read(artworkSyncProvider).run();
  } else if (key == DetailBulkSync.resourceKey) {
    await ref.read(detailBulkSyncProvider).run();
  } else if (key.startsWith(DetailSync.keyPrefix)) {
    final id = int.tryParse(key.substring(DetailSync.keyPrefix.length));
    if (id != null) await ref.read(detailSyncProvider).sync(id, force: true);
  }
}
