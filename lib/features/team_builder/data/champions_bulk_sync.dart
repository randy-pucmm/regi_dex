import 'dart:collection';

import 'package:clock/clock.dart';

import '../../../core/error/failure.dart';
import '../../../core/network/champions_config.dart';
import '../../../core/sync/foreground_activity.dart';
import '../../../core/sync/sync_coordinator.dart';
import '../domain/team_format.dart';
import 'champions_local_source.dart';
import 'champions_sync.dart';
import 'champions_usage_sync.dart';

/// Resultado de [ChampionsBulkSync.run].
class ChampionsBulkResult {
  const ChampionsBulkResult({
    required this.downloaded,
    required this.pending,
    this.waitFor,
  });

  /// Peticiones de uso que se guardaron en esta pasada.
  final int downloaded;

  /// Combinaciones de Pokémon y formato que siguen faltando o vencidas.
  final int pending;

  /// Si la pasada paró por el tope por hora, cuánto falta para seguir.
  final Duration? waitFor;
}

/// Descarga en segundo plano de Champions, a ritmo bajo para no cargar al
/// servicio.
///
/// Uso: `bulk.run()`. Actualiza el índice (24 h), que ya trae los datos de todos
/// los Pokémon, y después baja el uso de los Pokémon de los equipos guardados en
/// cada formato, una petición cada [pace] y como mucho [perHour] por hora. El
/// uso del resto se pide al editar un miembro. Solo pide lo que falta o tiene
/// más de [maxAge], y no repite un 404 reciente. Cede el paso a lo que el
/// usuario abre (`ForegroundActivity`). El primer fallo (salvo un 404) corta la
/// pasada y se propaga al coordinador (`sync_metadata`).
class ChampionsBulkSync {
  ChampionsBulkSync({
    required this._sync,
    required this._usageSync,
    required this._local,
    required this._coordinator,
    required this._activity,
    bool Function()? canContinue,
    this.perHour = championsBackgroundPerHour,
    this.pace = championsBackgroundPace,
    this.maxAge = championsUsageBackgroundMaxAge,
    Future<void> Function(Duration)? delay,
  }) : _canContinue = canContinue ?? (() => true),
       _delay = delay ?? Future<void>.delayed;

  /// Clave de `sync_metadata` de la descarga masiva.
  static const resourceKey = 'champions-bulk';

  final ChampionsSync _sync;
  final ChampionsUsageSync _usageSync;
  final ChampionsLocalSource _local;
  final SyncCoordinator _coordinator;
  final ForegroundActivity _activity;
  final bool Function() _canContinue;
  final Future<void> Function(Duration) _delay;

  /// Peticiones máximas por hora.
  final int perHour;

  /// Pausa entre peticiones.
  final Duration pace;

  /// Edad a partir de la cual un uso guardado se vuelve a pedir.
  final Duration maxAge;

  // Instantes de las peticiones de la última hora; se pierde al cerrar la app.
  final _stamps = Queue<DateTime>();

  /// Cuántas combinaciones de Pokémon y formato faltan o están vencidas.
  Future<int> pendingCount() async => (await _pendingUsage()).length;

  /// Pide el uso de un solo Pokémon (unos 15 KB) para saber si Champions
  /// responde cuando no hay nada que descargar. El resultado lo registra
  /// `ChampionsHealth`; un fallo no se propaga (la fila `champions-usage:*`
  /// queda fallida y la reintenta el planificador).
  Future<void> probe() async {
    final pool = await _local.poolShowdownIds();
    if (pool.isEmpty) return;
    try {
      await _usageSync.sync(pool.first, TeamFormat.singles, force: true);
    } on Failure {
      // Ya quedó en `sync_metadata` y en `ChampionsHealth`.
    }
  }

  /// Ejecuta una pasada: índice y luego el uso pendiente hasta terminar, llegar
  /// al tope por hora o que `canContinue` diga que no.
  Future<ChampionsBulkResult> run() =>
      _coordinator.run<ChampionsBulkResult>(resourceKey, _execute);

  Future<ChampionsBulkResult> _execute() async {
    await _activity.idle();
    await _sync.sync();

    final tasks = await _pendingUsage();
    var downloaded = 0;
    var skipped = 0;
    Duration? waitFor;

    for (final (id, format) in tasks) {
      if (!_canContinue()) break;
      await _activity.idle();
      waitFor = _waitForSlot();
      if (waitFor != null) break;

      try {
        _stamps.add(clock.now());
        await _usageSync.sync(id, format, force: true);
        downloaded++;
      } on ServiceUnavailableFailure catch (failure) {
        if (failure.statusCode != 404) rethrow;
        skipped++;
      }
      await _delay(pace);
    }

    return ChampionsBulkResult(
      downloaded: downloaded,
      pending: tasks.length - downloaded - skipped,
      waitFor: waitFor,
    );
  }

  // Cuánto esperar para la siguiente petición según el tope por hora, o null
  // si ya se puede.
  Duration? _waitForSlot() {
    final now = clock.now();
    final window = now.subtract(const Duration(hours: 1));
    while (_stamps.isNotEmpty && _stamps.first.isBefore(window)) {
      _stamps.removeFirst();
    }
    if (_stamps.length < perHour) return null;
    return _stamps.first.add(const Duration(hours: 1)).difference(now);
  }

  Future<List<(String, TeamFormat)>> _pendingUsage() async {
    final pool = (await _local.poolShowdownIds()).toSet();
    final saved = [
      for (final id in await _local.savedTeamShowdownIds())
        if (pool.contains(id)) id,
    ];
    final now = clock.now();
    final cutoff = now.subtract(maxAge);
    final pending = <(String, TeamFormat)>[];
    for (final id in saved) {
      for (final format in TeamFormat.values) {
        final entry = await _local.readUsageEntry(
          ChampionsUsageSync.resourceKey(id, format),
        );
        final syncedAt = entry?.lastSuccessAt;
        if (syncedAt != null && !syncedAt.isBefore(cutoff)) continue;
        // Un 404 reciente (el servicio no tiene datos de ese Pokémon) no se
        // repite en cada arranque.
        final attempt = entry?.lastAttemptAt;
        if (entry?.status == SyncMetadataStatus.failed &&
            (entry?.lastError ?? '').contains('HTTP 404') &&
            attempt != null &&
            !attempt.isBefore(cutoff)) {
          continue;
        }
        pending.add((id, format));
      }
    }
    return pending;
  }
}
