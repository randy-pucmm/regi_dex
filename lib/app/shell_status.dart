import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/champions_health.dart';
import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/error/failure.dart';
import '../core/images/image_prefetcher.dart';
import '../core/sync/sync_status.dart';
import '../features/pokemon/data/catalog_sync.dart';
import '../features/pokemon/data/image_sync.dart';
import '../ui/components/indicator_glyph.dart';
import '../ui/components/status_popover.dart';
import '../ui/tokens/led_state.dart';
import 'providers.dart';
import '../features/settings/presentation/appearance_controller.dart';
import '../l10n/l10n.dart';

/// Clave de `sync_metadata` del recurso cuya sync describe el indicador (PS-09).
/// Hoy es siempre el catálogo; cuando haya pantallas con datos propios
/// (Equipos con `champions`, Detalle con `detail:{id}`) seguirá a la ruta.
final visibleResourceProvider = Provider<String>(
  (ref) => CatalogSync.resourceKey,
);

/// Hora de la última sync correcta del recurso visible; null si no hubo. Una
/// sync más reciente de otro recurso no cuenta: si la referencia se actualiza
/// pero el catálogo falla, el indicador no debe decir que está al día. La
/// primera sync del catálogo no se da por completa hasta que se descargaron
/// las imágenes (ver `imageAutoSyncProvider`).
final lastSyncAtProvider = StreamProvider<DateTime?>((ref) {
  final dao = ref.watch(appDatabaseProvider).syncMetadataDao;
  final resourceKey = ref.watch(visibleResourceProvider);
  return dao
      .watchAll()
      .map((rows) => completedSyncAt(rows, resourceKey))
      .distinct();
});

/// Hora de la última sync correcta de [resourceKey] según [rows] (las filas de
/// `sync_metadata`); null si no hubo. Con el catálogo exige además que las
/// imágenes se hayan descargado alguna vez.
DateTime? completedSyncAt(List<SyncMetadataRow> rows, String resourceKey) {
  SyncMetadataRow? find(String key) {
    for (final row in rows) {
      if (row.resourceKey == key) return row;
    }
    return null;
  }

  if (resourceKey == CatalogSync.resourceKey &&
      find(ImageSync.resourceKey)?.lastSuccessAt == null) {
    return null;
  }
  return find(resourceKey)?.lastSuccessAt;
}

final shellStatusProvider = Provider<ShellStatus>((ref) {
  return buildShellStatus(
    connectivity:
        ref.watch(serviceStatusProvider).value ?? const ConnectivitySnapshot(),
    sync: ref.watch(syncStatusProvider).value ?? SyncStatus.inactiva,
    lastSyncAt: ref.watch(lastSyncAtProvider).value,
    now: clock.now(),
    images: _runningProgress(
      ref.watch(imageProgressProvider).value,
      ref.watch(artworkProgressProvider).value,
    ),
    l10n: ref.watch(l10nProvider),
    champions:
        ref.watch(championsHealthStatusProvider).value ?? ApiHealth.unknown,
    championsFailure: ref.watch(championsHealthProvider).lastFailure,
  );
});

/// El avance de la descarga que esté en curso (sprites o artworks).
ImagePrefetchProgress _runningProgress(
  ImagePrefetchProgress? sprites,
  ImagePrefetchProgress? artworks,
) {
  if (sprites != null && sprites.isRunning) return sprites;
  if (artworks != null && artworks.isRunning) return artworks;
  return ImagePrefetchProgress.idle;
}

/// Un indicador de la cabecera; sin [tone] va en el color neutro de la carcasa.
@immutable
class IndicatorSpec {
  const IndicatorSpec({
    required this.label,
    required this.glyph,
    required this.semantics,
    this.tone,
  });

  final String label;
  final IndicatorGlyph glyph;
  final LedState? tone;
  final String semantics;
}

/// Estado de la conexión listo para pintar.
@immutable
class ShellStatus {
  const ShellStatus({
    required this.led,
    required this.title,
    required this.subtitle,
    required this.updatedLabel,
    required this.indicators,
    required this.message,
    required this.rows,
    required this.canSyncNow,
    required this.semanticsLabel,
  });

  final LedState led;

  /// Línea 1 de la banda: el estado.
  final String title;

  /// Línea 2 de la banda: origen y vigencia de los datos.
  final String subtitle;

  final String updatedLabel;
  final List<IndicatorSpec> indicators;
  final String message;
  final List<StatusRow> rows;

  /// Solo con servicio y sin una sync en curso.
  final bool canSyncNow;

  bool get isSyncing => led == LedState.sync;

  final String semanticsLabel;
}

/// Antes de un estado estable (arranque) muestra «Verificando» con el aspecto
/// de sincronización. Después no parpadea (IND-06): eso ya lo evita el monitor.
ShellStatus buildShellStatus({
  required ConnectivitySnapshot connectivity,
  required SyncStatus sync,
  required DateTime? lastSyncAt,
  required DateTime now,
  required AppLocalizations l10n,
  ImagePrefetchProgress images = ImagePrefetchProgress.idle,
  ApiHealth champions = ApiHealth.unknown,
  Failure? championsFailure,
}) {
  final stable = connectivity.status;
  final verifying = stable == ServiceStatus.verificando;
  final syncing =
      stable == ServiceStatus.online &&
      (sync == SyncStatus.sincronizando || images.isRunning);
  final hasNetwork = stable != ServiceStatus.offline;
  final at = lastSyncAt == null ? null : _hhmm(lastSyncAt);

  // Una sola API falla y la otra responde bien: amarillo («parcial»). Con las
  // dos caídas, o con PokéAPI caída y Champions sin consultar, sigue en rojo.
  // Mientras se descarga manda «Sincronizando», pero el desglose sigue
  // diciendo cuál falla.
  final pokeApiDown = stable == ServiceStatus.servicioNoDisponible;
  final championsDown = champions == ApiHealth.down;
  final partialChampions =
      stable == ServiceStatus.online && championsDown && !syncing;
  final partialPokeApi = pokeApiDown && champions == ApiHealth.ok;

  final led = switch (stable) {
    ServiceStatus.verificando => LedState.sync,
    ServiceStatus.online =>
      syncing
          ? LedState.sync
          : (partialChampions ? LedState.partial : LedState.online),
    ServiceStatus.offline => LedState.offline,
    ServiceStatus.servicioNoDisponible =>
      partialPokeApi ? LedState.partial : LedState.down,
  };

  final (title, subtitle) = switch (led) {
    LedState.online => (
      l10n.statusOnline,
      at == null ? l10n.subtitleOnlineStale : l10n.subtitleOnline(at),
    ),
    LedState.offline => (
      l10n.statusOffline,
      at == null ? l10n.subtitleOfflineNever : l10n.subtitleOffline(at),
    ),
    LedState.down => (l10n.statusDown, l10n.subtitleDown),
    LedState.partial => (
      l10n.statusPartial,
      pokeApiDown ? l10n.subtitlePartialPokeApi : l10n.subtitlePartialChampions,
    ),
    LedState.sync when verifying => (
      l10n.statusVerifying,
      l10n.subtitleVerifying,
    ),
    LedState.sync => (l10n.statusSyncing, l10n.subtitleSyncing),
  };

  final message = switch (led) {
    LedState.online => l10n.messageOnline,
    LedState.offline => l10n.messageOffline,
    LedState.down => l10n.messageDown,
    LedState.partial => l10n.messagePartial,
    LedState.sync when verifying => l10n.messageVerifying,
    LedState.sync => l10n.messageSyncing,
  };

  final rows = [
    StatusRow(l10n.rowNetwork, _networkText(l10n, connectivity, hasNetwork)),
    StatusRow(
      'PokéAPI',
      switch (stable) {
        ServiceStatus.offline => l10n.statusOffline,
        ServiceStatus.verificando => l10n.statusVerifying,
        ServiceStatus.online => l10n.apiAvailable,
        ServiceStatus.servicioNoDisponible => _failureText(
          l10n,
          connectivity.lastFailure,
        ),
      },
      tone: switch (stable) {
        ServiceStatus.online => LedState.online,
        ServiceStatus.servicioNoDisponible => LedState.down,
        _ => null,
      },
    ),
    StatusRow(
      l10n.rowChampions,
      switch (stable) {
        ServiceStatus.offline => l10n.statusOffline,
        ServiceStatus.verificando => l10n.statusVerifying,
        _ => switch (champions) {
          ApiHealth.unknown => l10n.championsUnknown,
          ApiHealth.ok => l10n.apiAvailable,
          ApiHealth.down => _failureText(l10n, championsFailure),
        },
      },
      tone:
          stable == ServiceStatus.offline || stable == ServiceStatus.verificando
          ? null
          : switch (champions) {
              ApiHealth.ok => LedState.online,
              ApiHealth.down => LedState.down,
              ApiHealth.unknown => null,
            },
    ),
    StatusRow(l10n.rowData, switch (led) {
      LedState.online || LedState.partial =>
        at == null ? l10n.dataRemoteStale : l10n.dataRemote(at),
      LedState.sync => l10n.dataUpdating,
      LedState.offline ||
      LedState.down => at == null ? l10n.dataLocalNever : l10n.dataLocal(at),
    }),
    if (images.isRunning)
      StatusRow(l10n.rowImages, l10n.progressOf(images.done, images.total)),
    if (connectivity.nextRetryAt case final retry?)
      StatusRow(l10n.rowRetry, _inText(l10n, retry.difference(now))),
  ];

  final indicators = [
    IndicatorSpec(
      label: l10n.indicatorNetwork,
      glyph: hasNetwork ? IndicatorGlyph.solid : IndicatorGlyph.hollow,
      tone: hasNetwork ? LedState.online : LedState.offline,
      semantics: hasNetwork ? l10n.networkConnected : l10n.networkDisconnected,
    ),
    switch (led) {
      LedState.online => IndicatorSpec(
        label: 'API',
        glyph: IndicatorGlyph.solid,
        tone: LedState.online,
        semantics: l10n.apiSemanticsAvailable,
      ),
      LedState.partial => IndicatorSpec(
        label: 'API',
        glyph: IndicatorGlyph.target,
        tone: LedState.partial,
        semantics: l10n.apiSemanticsPartial,
      ),
      LedState.offline => IndicatorSpec(
        label: 'API',
        glyph: IndicatorGlyph.hollow,
        tone: LedState.offline,
        semantics: l10n.apiSemanticsOffline,
      ),
      LedState.down => IndicatorSpec(
        label: 'API',
        glyph: IndicatorGlyph.target,
        tone: LedState.down,
        semantics: l10n.apiSemanticsDown,
      ),
      LedState.sync => IndicatorSpec(
        label: 'API',
        glyph: IndicatorGlyph.syncing,
        tone: LedState.sync,
        semantics: verifying
            ? l10n.apiSemanticsVerifying
            : l10n.apiSemanticsSyncing,
      ),
    },
    switch (led) {
      LedState.online || LedState.partial => IndicatorSpec(
        label: l10n.indicatorData,
        glyph: IndicatorGlyph.solid,
        tone: LedState.online,
        semantics: l10n.dataSemanticsRemote,
      ),
      LedState.sync => IndicatorSpec(
        label: l10n.indicatorData,
        glyph: IndicatorGlyph.syncing,
        tone: LedState.sync,
        semantics: l10n.dataSemanticsSyncing,
      ),
      LedState.offline || LedState.down => IndicatorSpec(
        label: l10n.indicatorData,
        glyph: IndicatorGlyph.solid,
        semantics: l10n.dataSemanticsLocal,
      ),
    },
  ];

  return ShellStatus(
    led: led,
    title: title,
    subtitle: subtitle,
    updatedLabel: l10n.updatedAt(at ?? '--:--'),
    indicators: indicators,
    message: message,
    rows: rows,
    canSyncNow:
        led == LedState.online ||
        led == LedState.down ||
        led == LedState.partial,
    semanticsLabel: l10n.connectionSemantics(title, subtitle),
  );
}

String _hhmm(DateTime time) {
  final local = time.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.hour)}:${two(local.minute)}';
}

String _networkText(
  AppLocalizations l10n,
  ConnectivitySnapshot connectivity,
  bool hasNetwork,
) {
  if (!hasNetwork) return l10n.statusOffline;
  final kind = switch (connectivity.networkKind) {
    NetworkKind.wifi => 'Wi-Fi',
    NetworkKind.mobile => l10n.mobileData,
    NetworkKind.ethernet => 'Ethernet',
    NetworkKind.other => l10n.otherNetwork,
    NetworkKind.none => null,
  };
  return kind == null ? l10n.networkActive : l10n.networkActiveKind(kind);
}

String _failureText(AppLocalizations l10n, Failure? failure) =>
    switch (failure) {
      null => l10n.failureNone,
      TimeoutFailure() => l10n.failureTimeout,
      NetworkFailure() => l10n.failureNetwork,
      ServiceUnavailableFailure(:final statusCode) =>
        statusCode == null ? l10n.statusDown : l10n.failureServer(statusCode),
      RateLimitFailure() => l10n.failureRateLimit,
      BudgetExhaustedFailure() => l10n.failureBudget,
      GraphQLFailure() ||
      PartialDataFailure() ||
      ValidationFailure() => l10n.failureInvalid,
    };

String _inText(AppLocalizations l10n, Duration wait) {
  final seconds = wait.inSeconds < 0 ? 0 : wait.inSeconds;
  if (seconds < 60) return l10n.inSeconds(seconds);
  return l10n.inMinutes((seconds / 60).ceil());
}
