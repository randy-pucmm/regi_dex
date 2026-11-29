import 'dart:async';

import 'package:clock/clock.dart';

import '../../../core/images/static_sprites.dart';
import '../../../core/network/champions_config.dart';
import '../../../core/sync/sync_coordinator.dart';
import '../domain/team_format.dart';
import 'champions_local_source.dart';
import 'champions_remote_source.dart';
import 'champions_usage_mapper.dart';

/// Sincronización del uso por Pokémon y formato (RF-TB-07, RNF-API-02).
///
/// Uso: `sync.sync(showdownId, format)` al editar un miembro. Si el uso de ese
/// Pokémon y formato falta o tiene 24 h o más, hace **una llamada**, la valida y
/// reemplaza lo guardado en una transacción; si no, no hace nada. El
/// coordinador aporta el single-flight y el registro en `sync_metadata` bajo
/// la clave `champions-usage:{formato}:{id}`. Un fallo deja el uso anterior.
class ChampionsUsageSync {
  ChampionsUsageSync({
    required this._remote,
    required this._local,
    required this._coordinator,
    this.prefetchImages,
  });

  /// Prefijo de las claves de `sync_metadata` del uso.
  static const keyPrefix = 'champions-usage:';

  /// Clave de `sync_metadata` del uso de [showdownId] en [format].
  static String resourceKey(String showdownId, TeamFormat format) =>
      '$keyPrefix${format.apiName}:$showdownId';

  final ChampionsRemoteSource _remote;
  final ChampionsLocalSource _local;
  final SyncCoordinator _coordinator;

  /// Baja a la caché las imágenes de los objetos que salen en el uso, para que
  /// sigan disponibles sin conexión. Es opcional y su fallo se ignora.
  final Future<void> Function(List<String> urls)? prefetchImages;

  /// Indica si el uso de [showdownId] en [format] se descargó hace menos de 24 h.
  Future<bool> isFresh(String showdownId, TeamFormat format) async {
    final syncedAt = await _local.readUsageSyncedAt(
      resourceKey(showdownId, format),
    );
    return syncedAt != null &&
        clock.now().difference(syncedAt) < championsCacheMaxAge;
  }

  /// Descarga y guarda el uso si falta o venció; con [force] lo descarga
  /// siempre. Devuelve si hubo llamada. Un fallo se propaga al coordinador.
  Future<bool> sync(
    String showdownId,
    TeamFormat format, {
    bool force = false,
  }) async {
    if (!force && await isFresh(showdownId, format)) return false;
    return _coordinator.run<bool>(
      resourceKey(showdownId, format),
      () => _download(showdownId, format),
    );
  }

  Future<bool> _download(String showdownId, TeamFormat format) async {
    final body = await _remote.fetchUsage(format, showdownId);
    // La respuesta pesa unos 15 KB: no hace falta un isolate.
    final record = mapChampionsUsage(
      body,
      showdownId: showdownId,
      format: format,
    );
    await _local.replaceUsage(showdownId, format, record);
    _prefetchItemSprites(record);
    return true;
  }

  /// Lanza, sin esperar, la descarga de los sprites de los objetos de [record].
  void _prefetchItemSprites(ChampionsUsageRecord record) {
    final prefetch = prefetchImages;
    if (prefetch == null) return;
    final urls = {
      for (final row in record.rows)
        if (row.category.value == UsageCategory.heldItem)
          ?itemSpriteUrl(row.name.value),
    }.toList();
    if (urls.isEmpty) return;
    unawaited(prefetch(urls).catchError((_) {}));
  }
}
