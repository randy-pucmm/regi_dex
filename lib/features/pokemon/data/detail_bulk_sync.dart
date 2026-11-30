import 'dart:isolate';

import 'package:clock/clock.dart';

import '../../../core/error/failure.dart';
import '../../../core/sync/sync_coordinator.dart';
import 'catalog_local_source.dart';
import 'catalog_sync.dart' show Offload;
import 'detail_sync.dart';
import 'pokemon_detail_mapper.dart';
import 'pokemon_remote_source.dart';

/// Resultado de [DetailBulkSync.run].
class DetailBulkResult {
  const DetailBulkResult({
    required this.downloaded,
    required this.pending,
    this.waitFor,
  });

  /// Detalles guardados en esta pasada.
  final int downloaded;

  /// Detalles que siguen faltando o vencidos (de los que no se pidieron o no
  /// llegaron).
  final int pending;

  /// Si la pasada paró porque el segundo plano agotó su cupo horario, cuánto
  /// falta para poder seguir; null si no fue por eso.
  final Duration? waitFor;
}

/// Descarga masiva de los detalles de Pokémon en segundo plano.
///
/// Uso: `detailBulk.run()`. Pide los detalles que faltan (o tienen 3 días o
/// más) por lotes de [batchSize] con una sola llamada por lote, en el carril de
/// segundo plano del presupuesto: favoritos primero y luego por número. Cada
/// lote se guarda en una transacción. Se detiene sin error cuando el cupo horario de
/// fondo se agota (`waitFor`) y el resto queda para la siguiente ventana. Lo
/// que el usuario abre usa `DetailSync` en primer plano y el lote lo salta
/// porque ya está vigente.
class DetailBulkSync {
  DetailBulkSync({
    required this._remote,
    required this._local,
    required this._coordinator,
    this.batchSize = defaultBatchSize,
    bool Function()? canContinue,
    Offload? offload,
  }) : _canContinue = canContinue ?? (() => true),
       _offload = offload ?? Isolate.run,
       _currentSize = batchSize;

  /// Clave de `sync_metadata` de la descarga masiva.
  static const resourceKey = 'detail-bulk';

  /// Pokémon por llamada: con ~25 el catálogo entero son ~41 llamadas y cada
  /// respuesta sigue siendo ligera para el isolate.
  static const defaultBatchSize = 25;

  final PokemonRemoteSource _remote;
  final CatalogLocalSource _local;
  final SyncCoordinator _coordinator;
  final Offload _offload;
  final bool Function() _canContinue;

  /// Tamaño de lote configurado.
  final int batchSize;

  // Baja a la mitad tras un timeout y vuelve a [batchSize] en cada pasada.
  int _currentSize;

  /// Cuántos detalles faltan o están vencidos ahora.
  Future<int> pendingCount() async =>
      (await _local.pendingDetailIds(DetailSync.detailMaxAge)).length;

  /// Descarga lotes hasta terminar, agotar el cupo de fondo o que
  /// `canContinue` diga que no. Un fallo de red o del servicio se propaga al
  /// coordinador (queda en `sync_metadata` y se reintenta con backoff).
  Future<DetailBulkResult> run() =>
      _coordinator.run<DetailBulkResult>(resourceKey, _execute);

  Future<DetailBulkResult> _execute() async {
    _currentSize = batchSize;
    final missing = <int>{};
    var downloaded = 0;
    Duration? waitFor;

    while (_canContinue()) {
      final pending = [
        for (final id in await _local.pendingDetailIds(DetailSync.detailMaxAge))
          if (!missing.contains(id)) id,
      ];
      if (pending.isEmpty) break;
      final ids = pending.take(_currentSize).toList();

      final Map<String, dynamic> data;
      try {
        data = await _remote.fetchDetailBatch(ids);
      } on BudgetExhaustedFailure catch (exhausted) {
        waitFor = exhausted.retryAfter;
        break;
      } on TimeoutFailure {
        if (_currentSize == 1) rethrow;
        _currentSize = (_currentSize / 2).ceil();
        continue;
      }

      final records = await _map(_offload, data, clock.now());
      if (records.isEmpty) {
        throw const ValidationFailure(
          'GetPokemonDetailsBatch no devolvió ningún Pokémon',
        );
      }
      await _local.saveDetails(records);
      downloaded += records.length;
      final saved = {for (final record in records) record.pokemon.id.value};
      missing.addAll(ids.where((id) => !saved.contains(id)));
    }

    final remaining = [
      for (final id in await _local.pendingDetailIds(DetailSync.detailMaxAge))
        if (!missing.contains(id)) id,
    ].length;
    return DetailBulkResult(
      downloaded: downloaded,
      pending: remaining + missing.length,
      waitFor: waitFor,
    );
  }
}

// Función de nivel superior para que el closure que viaja al isolate solo
// capture los datos y no `this` (ver CatalogSync).
Future<List<PokemonDetailRecord>> _map(
  Offload offload,
  Map<String, dynamic> data,
  DateTime syncedAt,
) => offload(() => mapPokemonDetailBatch(data, syncedAt));
