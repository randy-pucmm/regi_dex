import '../../../core/database/app_database.dart';
import '../../../core/database/daos/sync_metadata_dao.dart';
import '../../../core/images/image_prefetcher.dart';
import '../../../core/sync/sync_coordinator.dart';
import 'image_sync.dart';

/// Descarga en segundo plano las imágenes fijas de la app, que no salen del
/// catálogo (los sprites de los Regis de Ajustes; ADR-004).
///
/// Uso: `await staticImageSync.run()`. El coordinador aporta el single-flight y
/// el registro en `sync_metadata` bajo [resourceKey]. Al terminar bien guarda
/// en `cursor_offset` cuántas imágenes eran, para volver a bajar si una versión
/// nueva agrega más. Si faltan imágenes, falla y se reintenta con backoff.
class StaticImageSync {
  StaticImageSync({
    required List<String> urls,
    required this._prefetcher,
    required this._coordinator,
    required this._metadata,
  }) : urls = List.unmodifiable(urls);

  /// Clave de `sync_metadata` de las imágenes fijas.
  static const resourceKey = 'images:static';

  /// Las imágenes que se descargan.
  final List<String> urls;

  final ImagePrefetcher _prefetcher;
  final SyncCoordinator _coordinator;
  final SyncMetadataDao _metadata;

  /// Descarga las imágenes que falten. Lanza [ImageSyncIncomplete] si alguna no
  /// se pudo bajar por la red.
  Future<void> run() => _coordinator.run<void>(resourceKey, _execute);

  Future<void> _execute() async {
    final result = await _prefetcher.prefetch(urls);
    if (!result.isComplete) {
      throw ImageSyncIncomplete(failed: result.failed, total: urls.length);
    }
    await _metadata.advanceCursor(resourceKey, urls.length);
  }
}

/// Indica si las imágenes fijas hay que descargarlas: nunca se completó una
/// pasada o la lista actual ([expected] imágenes) no es la que se bajó. [row]
/// es la fila de `sync_metadata`, o null si no existe.
bool staticImagesNeedSync(SyncMetadataRow? row, int expected) =>
    row == null ||
    row.status != SyncMetadataStatus.completed ||
    row.cursorOffset != expected;
