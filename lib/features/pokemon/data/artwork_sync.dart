import '../../../core/database/daos/catalog_dao.dart';
import '../../../core/images/image_prefetcher.dart';
import '../../../core/sync/sync_coordinator.dart';
import 'image_sync.dart';

/// Descarga en segundo plano los artworks de los Pokémon (ADR-004).
///
/// Uso: `await artworkSync.run()`. Igual que [ImageSync] pero con los artworks;
/// el coordinador aporta el single-flight y el registro en `sync_metadata` bajo
/// la clave [resourceKey]. Se saltan los que ya están en la caché y, si faltan
/// al terminar, falla para que se reintente con backoff.
class ArtworkSync {
  ArtworkSync({
    required this._catalog,
    required this._prefetcher,
    required this._coordinator,
  });

  /// Clave de `sync_metadata` de los artworks.
  static const resourceKey = 'images:artwork';

  final CatalogDao _catalog;
  final ImagePrefetcher _prefetcher;
  final SyncCoordinator _coordinator;

  /// Descarga los artworks que falten. Lanza [ImageSyncIncomplete] si alguno no
  /// se pudo bajar por la red.
  Future<void> run() => _coordinator.run<void>(resourceKey, _execute);

  Future<void> _execute() async {
    final urls = await _catalog.artworkUrls();
    final result = await _prefetcher.prefetch(urls);
    if (!result.isComplete) {
      throw ImageSyncIncomplete(failed: result.failed, total: urls.length);
    }
  }
}
