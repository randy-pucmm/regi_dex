import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/io_client.dart';
import 'package:share_plus/share_plus.dart';

import '../core/connectivity/budgeted_health_checker.dart';
import '../core/connectivity/connectivity_monitor.dart';
import '../core/connectivity/health_checker.dart';
import '../core/connectivity/network_source.dart';
import '../core/connectivity/champions_health.dart';
import '../core/connectivity/service_status.dart';
import '../core/database/app_database.dart';
import '../core/error/failure.dart';
import '../core/images/image_prefetcher.dart';
import '../core/network/champions_config.dart';
import '../core/network/operation_loader.dart';
import '../core/network/poke_api_client.dart';
import '../core/network/poke_api_config.dart';
import '../core/sync/api_budget.dart';
import '../core/sync/foreground_activity.dart';
import '../core/sync/sync_coordinator.dart';
import '../core/sync/sync_status.dart';
import '../features/pokemon/data/catalog_local_source.dart';
import '../features/pokemon/data/artwork_sync.dart';
import '../features/pokemon/data/catalog_sync.dart';
import '../features/pokemon/data/detail_sync.dart';
import '../features/pokemon/data/image_sync.dart';
import '../features/pokemon/data/integrity_checker.dart';
import '../features/pokemon/data/pokemon_detail_repository_impl.dart';
import '../features/pokemon/data/pokemon_remote_source.dart';
import '../features/pokemon/data/pokemon_repository_impl.dart';
import '../features/pokemon/data/remote_search.dart';
import '../features/pokemon/data/static_image_sync.dart';
import '../features/pokemon/domain/evolution_chain.dart';
import '../features/pokemon/domain/pokemon.dart';
import '../features/pokemon/domain/pokemon_detail.dart';
import '../features/pokemon/domain/pokemon_detail_repository.dart';
import '../features/pokemon/domain/pokemon_move.dart';
import '../features/pokemon/domain/pokemon_repository.dart';
import '../features/pokemon/domain/refresh_catalog.dart';
import '../features/pokemon/domain/search_pokemon_remote.dart';
import '../features/pokemon/domain/sync_pokemon_detail.dart';
import '../features/pokemon/domain/type_chart.dart';
import '../features/pokemon/domain/watch_pokemon.dart';
import '../features/settings/debug/api_outage.dart';
import '../features/team_builder/data/champions_local_source.dart';
import '../features/team_builder/data/champions_remote_source.dart';
import '../features/team_builder/data/champions_repository_impl.dart';
import '../features/team_builder/data/champions_sync.dart';
import '../features/team_builder/data/champions_usage_sync.dart';
import '../features/team_builder/data/gender_rates_source.dart';
import '../features/team_builder/data/regulation_source.dart';
import '../features/team_builder/data/team_repository_impl.dart';
import '../features/team_builder/domain/champions_info.dart';
import '../features/team_builder/domain/champions_pokemon.dart';
import '../features/team_builder/domain/champions_repository.dart';
import '../features/team_builder/domain/gender_rule.dart';
import '../features/team_builder/domain/move_info.dart';
import '../features/team_builder/domain/regulation.dart';
import '../features/team_builder/domain/team.dart';
import '../features/team_builder/domain/team_format.dart';
import '../features/team_builder/domain/team_repository.dart';
import '../features/team_builder/domain/usage_suggestions.dart';
import '../features/trivia/data/trivia_repository_impl.dart';
import '../features/trivia/domain/achievement.dart';
import '../features/trivia/domain/trivia.dart';
import '../features/trivia/domain/trivia_repository.dart';
import '../ui/tokens/regi_sprites.dart';
import 'image_providers.dart';

/// Base de datos local, única para toda la app. Las pruebas la sobrescriben
/// con una base en memoria.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});

/// Endpoint GraphQL de PokéAPI. Se cambia con `--dart-define=POKEAPI_ENDPOINT=...`
/// o con «Simular API caída» (PA-08).
final pokeApiEndpointProvider = Provider<Uri>(
  (ref) => Uri.parse(
    ref.watch(apiOutageProvider)
        ? outageEndpoint
        : const String.fromEnvironment(
            'POKEAPI_ENDPOINT',
            defaultValue: defaultPokeApiEndpoint,
          ),
  ),
);

/// Cargador de los documentos `.graphql`.
final operationLoaderProvider = Provider<OperationLoader>(
  (ref) => OperationLoader(),
);

/// Cliente GraphQL de PokéAPI sobre el endpoint configurado.
final pokeApiClientProvider = Provider<PokeApiClient>((ref) {
  final client = PokeApiClient(
    endpoint: ref.watch(pokeApiEndpointProvider),
    loader: ref.watch(operationLoaderProvider),
  );
  ref.onDispose(client.dispose);
  return client;
});

/// Eventos de red del dispositivo (`connectivity_plus`).
final networkSourceProvider = Provider<NetworkSource>(
  (ref) => ConnectivityPlusNetworkSource(),
);

/// Presupuesto de llamadas a PokéAPI (90 por ventana móvil de 60 min).
final apiBudgetProvider = Provider<ApiBudget>(
  (ref) => ApiBudget(
    log: ref.watch(appDatabaseProvider).apiCallLogDao,
    activity: ref.watch(foregroundActivityProvider),
  ),
);

/// Llamadas de primer plano en curso (lo que el usuario abrió): las descargas
/// masivas de fondo ceden el paso mientras haya alguna.
final foregroundActivityProvider = Provider<ForegroundActivity>(
  (ref) => ForegroundActivity(),
);

/// Health-check contra PokéAPI, dentro del presupuesto de llamadas.
final healthCheckerProvider = Provider<HealthChecker>(
  (ref) => BudgetedHealthChecker(
    inner: GraphqlHealthChecker(ref.watch(pokeApiClientProvider)),
    budget: ref.watch(apiBudgetProvider),
  ),
);

/// Monitor de conectividad, activo mientras exista el provider.
final connectivityMonitorProvider = Provider<ConnectivityMonitor>((ref) {
  final monitor = ConnectivityMonitor(
    network: ref.watch(networkSourceProvider),
    healthChecker: ref.watch(healthCheckerProvider),
    calls: ref.watch(pokeApiClientProvider).calls,
  );
  unawaited(monitor.start());
  ref.onDispose(monitor.dispose);
  return monitor;
});

/// Estado de conectividad para el indicador global.
final serviceStatusProvider = StreamProvider<ConnectivitySnapshot>(
  (ref) => ref.watch(connectivityMonitorProvider).snapshots,
);

/// Coordinador de sincronizaciones: single-flight por recurso y `sync_metadata`.
final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  final coordinator = SyncCoordinator(
    metadata: ref.watch(appDatabaseProvider).syncMetadataDao,
  );
  ref.onDispose(coordinator.dispose);
  return coordinator;
});

/// Estado de sync de todos los recursos (`sync_metadata`), como flujo. Lo
/// observan la descarga de imágenes y los reintentos; las pruebas de pantallas
/// lo sustituyen por un flujo fijo.
final syncMetadataStreamProvider = Provider<Stream<List<SyncMetadataRow>>>(
  (ref) => ref.watch(appDatabaseProvider).syncMetadataDao.watchAll(),
);

/// Estado de la sincronización para el indicador global.
final syncStatusProvider = StreamProvider<SyncStatus>(
  (ref) => ref.watch(syncCoordinatorProvider).statuses,
);

/// Llamadas del catálogo a PokéAPI, dentro del presupuesto de llamadas.
final pokemonRemoteSourceProvider = Provider<PokemonRemoteSource>(
  (ref) => PokemonRemoteSource(
    client: ref.watch(pokeApiClientProvider),
    budget: ref.watch(apiBudgetProvider),
  ),
);

/// Sincronización del catálogo. Se ejecuta con
/// `coordinator.run(CatalogSync.resourceKey, sync.execute)`.
final catalogSyncProvider = Provider<CatalogSync>(
  (ref) => CatalogSync(
    remote: ref.watch(pokemonRemoteSourceProvider),
    local: CatalogLocalSource(ref.watch(appDatabaseProvider)),
    coordinator: ref.watch(syncCoordinatorProvider),
  ),
);

/// Sincronización del detalle bajo demanda (una llamada por Pokémon).
final detailSyncProvider = Provider<DetailSync>(
  (ref) => DetailSync(
    remote: ref.watch(pokemonRemoteSourceProvider),
    local: CatalogLocalSource(ref.watch(appDatabaseProvider)),
    coordinator: ref.watch(syncCoordinatorProvider),
  ),
);

/// Raíz de Champions Battle Data. Se cambia con
/// `--dart-define=CHAMPIONS_ENDPOINT=...` o sobrescribiendo el provider.
final championsEndpointProvider = Provider<Uri>(
  (ref) => Uri.parse(
    const String.fromEnvironment(
      'CHAMPIONS_ENDPOINT',
      defaultValue: defaultChampionsEndpoint,
    ),
  ),
);

/// Salud de Champions según sus llamadas reales, para el indicador global.
final championsHealthProvider = Provider<ChampionsHealth>((ref) {
  final health = ChampionsHealth();
  ref.onDispose(health.dispose);
  return health;
});

/// Estado de Champions como flujo para el indicador global.
final championsHealthStatusProvider = StreamProvider<ApiHealth>(
  (ref) => ref.watch(championsHealthProvider).changes,
);

/// Llamadas REST a Champions Battle Data (sin presupuesto: caché de 24 h).
final championsRemoteSourceProvider = Provider<ChampionsRemoteSource>((ref) {
  final client = IOClient(
    HttpClient()
      ..connectionTimeout = defaultConnectTimeout
      ..userAgent = championsUserAgent,
  );
  ref.onDispose(client.close);
  return ChampionsRemoteSource(
    endpoint: ref.watch(championsEndpointProvider),
    client: client,
    health: ref.watch(championsHealthProvider),
  );
});

/// Caché local de Champions y su correspondencia con PokéAPI.
final championsLocalSourceProvider = Provider<ChampionsLocalSource>(
  (ref) => ChampionsLocalSource(ref.watch(appDatabaseProvider)),
);

/// Sincronización del índice de Champions. Se lanza al abrir el Team Builder,
/// no al arrancar la app.
final championsSyncProvider = Provider<ChampionsSync>(
  (ref) => ChampionsSync(
    remote: ref.watch(championsRemoteSourceProvider),
    local: ref.watch(championsLocalSourceProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
  ),
);

/// Sincronización del uso por Pokémon y formato (24 h cada uno).
final championsUsageSyncProvider = Provider<ChampionsUsageSync>(
  (ref) => ChampionsUsageSync(
    remote: ref.watch(championsRemoteSourceProvider),
    local: ref.watch(championsLocalSourceProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
    prefetchImages: (urls) async {
      await ref.read(imagePrefetcherProvider).prefetch(urls);
    },
  ),
);

/// Datos de Champions para el Team Builder.
final championsRepositoryProvider = Provider<ChampionsRepository>(
  (ref) => ChampionsRepositoryImpl(
    local: ref.watch(championsLocalSourceProvider),
    sync: ref.watch(championsSyncProvider),
    usageSync: ref.watch(championsUsageSyncProvider),
    activity: ref.watch(foregroundActivityProvider),
  ),
);

/// Descarga de imágenes a la caché de disco. La caché se abre al descargar,
/// no al observar el avance.
final imagePrefetcherProvider = Provider<ImagePrefetcher>((ref) {
  final prefetcher = ImagePrefetcher(
    isCached: (url) async =>
        await ref.read(imageCacheManagerProvider).getFileFromCache(url) != null,
    download: (url) => ref.read(imageCacheManagerProvider).getSingleFile(url),
  );
  ref.onDispose(prefetcher.dispose);
  return prefetcher;
});

/// Avance de la descarga de imágenes en segundo plano.
final imageProgressProvider = StreamProvider<ImagePrefetchProgress>(
  (ref) => ref.watch(imagePrefetcherProvider).progress,
);

/// Descarga de artworks a la caché de disco: aparte de los sprites y con menos
/// descargas a la vez (son más pesados y no deben quitarle ancho de banda a lo
/// que el usuario está viendo).
final artworkPrefetcherProvider = Provider<ImagePrefetcher>((ref) {
  final prefetcher = ImagePrefetcher(
    isCached: (url) async =>
        await ref.read(imageCacheManagerProvider).getFileFromCache(url) != null,
    download: (url) => ref.read(imageCacheManagerProvider).getSingleFile(url),
    concurrency: 3,
  );
  ref.onDispose(prefetcher.dispose);
  return prefetcher;
});

/// Avance de la descarga de artworks en segundo plano.
final artworkProgressProvider = StreamProvider<ImagePrefetchProgress>(
  (ref) => ref.watch(artworkPrefetcherProvider).progress,
);

/// Descarga en segundo plano de los artworks del catálogo.
final artworkSyncProvider = Provider<ArtworkSync>(
  (ref) => ArtworkSync(
    catalog: ref.watch(appDatabaseProvider).catalogDao,
    prefetcher: ref.watch(artworkPrefetcherProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
  ),
);

/// Descarga en segundo plano de los sprites del catálogo (no gasta el
/// presupuesto de PokéAPI).
final imageSyncProvider = Provider<ImageSync>(
  (ref) => ImageSync(
    catalog: ref.watch(appDatabaseProvider).catalogDao,
    prefetcher: ref.watch(imagePrefetcherProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
  ),
);

/// Descarga en segundo plano de las imágenes fijas: los sprites de los Regis.
final staticImageSyncProvider = Provider<StaticImageSync>(
  (ref) => StaticImageSync(
    urls: RegiSprites.all,
    prefetcher: ref.watch(imagePrefetcherProvider),
    coordinator: ref.watch(syncCoordinatorProvider),
    metadata: ref.watch(appDatabaseProvider).syncMetadataDao,
  ),
);

/// Verificación de integridad del catálogo (OF-19..21): detecta filas
/// alteradas en el dispositivo y las restaura desde PokéAPI.
final integrityCheckerProvider = Provider<IntegrityChecker>(
  (ref) => IntegrityChecker(
    remote: ref.watch(pokemonRemoteSourceProvider),
    local: CatalogLocalSource(ref.watch(appDatabaseProvider)),
    metadata: ref.watch(appDatabaseProvider).syncMetadataDao,
    budget: ref.watch(apiBudgetProvider),
    isOnline: () =>
        ref.read(serviceStatusProvider).value?.status == ServiceStatus.online,
  ),
);

/// Respaldo remoto de la búsqueda (una llamada, resultados a la base).
final remoteSearchProvider = Provider<RemoteSearch>(
  (ref) => RemoteSearch(
    remote: ref.watch(pokemonRemoteSourceProvider),
    local: CatalogLocalSource(ref.watch(appDatabaseProvider)),
  ),
);

/// Repositorio del catálogo: lo que la interfaz consume en lugar de GraphQL
/// o Drift. Las pruebas lo sobrescriben con uno falso.
final pokemonRepositoryProvider = Provider<PokemonRepository>(
  (ref) => PokemonRepositoryImpl(
    catalog: ref.watch(appDatabaseProvider).catalogDao,
    coordinator: ref.watch(syncCoordinatorProvider),
    sync: ref.watch(catalogSyncProvider),
    detail: ref.watch(detailSyncProvider),
    search: ref.watch(remoteSearchProvider),
    reference: ref.watch(appDatabaseProvider).referenceDao,
    preferences: ref.watch(appDatabaseProvider).preferenceDao,
  ),
);

/// Caso de uso: observar el catálogo.
final watchPokemonProvider = Provider<WatchPokemon>(
  (ref) => WatchPokemon(ref.watch(pokemonRepositoryProvider)),
);

/// Caso de uso: sincronizar el catálogo ahora.
final refreshCatalogProvider = Provider<RefreshCatalog>(
  (ref) => RefreshCatalog(ref.watch(pokemonRepositoryProvider)),
);

/// Caso de uso: buscar en PokéAPI cuando lo local no tiene resultados.
final searchPokemonRemoteProvider = Provider<SearchPokemonRemote>(
  (ref) => SearchPokemonRemote(ref.watch(pokemonRepositoryProvider)),
);

/// Caso de uso: traer el detalle de un Pokémon al abrirlo.
final syncPokemonDetailProvider = Provider<SyncPokemonDetail>(
  (ref) => SyncPokemonDetail(ref.watch(pokemonRepositoryProvider)),
);

final pokemonDetailRepositoryProvider = Provider<PokemonDetailRepository>(
  (ref) => PokemonDetailRepositoryImpl(
    catalog: ref.watch(appDatabaseProvider).catalogDao,
    reference: ref.watch(appDatabaseProvider).referenceDao,
  ),
);

final pokemonDetailProvider = StreamProvider.family<PokemonDetail?, int>(
  (ref, id) => ref.watch(pokemonDetailRepositoryProvider).watchDetail(id),
);

final pokemonEvolutionsProvider = StreamProvider.family<EvolutionChain?, int>(
  (ref, id) => ref.watch(pokemonDetailRepositoryProvider).watchEvolutions(id),
);

final favoriteIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(appDatabaseProvider).favoriteDao.watchFavoriteIds(),
);

final _allPokemonProvider = StreamProvider<List<Pokemon>>(
  (ref) => ref.watch(watchPokemonProvider)(),
);

/// Null mientras se leen los favoritos o el catálogo.
final favoritePokemonProvider = Provider<List<Pokemon>?>((ref) {
  final ids = ref.watch(favoriteIdsProvider).value;
  final all = ref.watch(_allPokemonProvider).value;
  if (ids == null || all == null) return null;
  final byId = {for (final pokemon in all) pokemon.id: pokemon};
  return [for (final id in ids) ?byId[id]];
});

/// Abre la hoja de compartir del sistema. Las pruebas lo sobrescriben.
final shareTextProvider = Provider<Future<void> Function(String)>(
  (ref) => (text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  },
);

/// Comparte un PNG con su texto. Las pruebas lo sobrescriben.
final shareImageProvider =
    Provider<Future<void> Function(Uint8List, String, String)>(
      (ref) => (png, fileName, text) async {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(png, mimeType: 'image/png')],
            fileNameOverrides: [fileName],
            text: text,
          ),
        );
      },
    );

final typeChartProvider = StreamProvider<TypeChart>(
  (ref) => ref.watch(pokemonDetailRepositoryProvider).watchTypeChart(),
);

typedef MovesRequest = ({
  int pokemonId,
  MoveMethod method,
  int versionGroupId,
  int page,
});

/// Se vuelve a leer cuando termina la descarga del detalle.
final pokemonMoveGamesProvider = FutureProvider.family<MoveGames, int>((
  ref,
  pokemonId,
) {
  ref.watch(pokemonDetailRefreshProvider(pokemonId));
  return ref.watch(pokemonDetailRepositoryProvider).moveGames(pokemonId);
});

final pokemonMovesProvider = FutureProvider.family<MovePage, MovesRequest>(
  (ref, request) => ref
      .watch(pokemonDetailRepositoryProvider)
      .moves(
        request.pokemonId,
        request.method,
        versionGroupId: request.versionGroupId,
        page: request.page,
      ),
);

/// El dispositivo no tiene interfaz de red (estado «Sin conexión»).
final isOfflineProvider = Provider<bool>(
  (ref) => ref.watch(
    serviceStatusProvider.select(
      (status) => status.value?.status == ServiceStatus.offline,
    ),
  ),
);

/// Descarga el detalle al abrir un Pokémon. Devuelve false si no se pudo: la
/// pantalla sigue con lo local. Si el detalle estaba vigente y no hubo
/// descarga, lo compara con el remoto sin esperar (OF-20); cuando sí se
/// descargó, esa comparación ya la hizo la descarga. Sin conexión no llama a
/// la red (no gasta intentos ni presupuesto) y, si faltaba el detalle, se
/// vuelve a pedir solo cuando vuelve la conexión.
final pokemonDetailRefreshProvider = FutureProvider.family<bool, int>((
  ref,
  id,
) async {
  final wasFresh = await ref.read(detailSyncProvider).isFresh(id);
  // Solo lo que aún no se tiene se vuelve a pedir al reconectar: un detalle
  // vigente no debe repetir la comparación con el remoto cada vez.
  final offline = wasFresh
      ? ref.read(isOfflineProvider)
      : ref.watch(isOfflineProvider);
  if (offline) return false;
  try {
    await ref.watch(syncPokemonDetailProvider)(id);
  } on Failure {
    return false;
  }
  if (wasFresh && ref.mounted) {
    unawaited(ref.read(integrityCheckerProvider).verifyPokemon(id));
  }
  return true;
});

/// Equipos guardados del usuario.
final teamRepositoryProvider = Provider<TeamRepository>(
  (ref) => TeamRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final triviaRepositoryProvider = Provider<TriviaRepository>(
  (ref) => TriviaRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final triviaTopScoresProvider = StreamProvider<List<TriviaScore>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchTopScores(),
);

final achievementsProvider = StreamProvider<Set<Achievement>>(
  (ref) => ref.watch(triviaRepositoryProvider).watchAchievements(),
);

/// Regulación vigente (`assets/champions/regulation.json`); si el archivo no se
/// puede leer, las reglas por defecto.
final regulationProvider = FutureProvider<Regulation>((ref) async {
  try {
    return await RegulationSource().load();
  } on Failure {
    return Regulation.standard;
  }
});

/// Tasas de género de cada especie (`assets/champions/gender_rates.json`); si
/// el archivo no se puede leer, todas quedan como mitad y mitad.
final genderRatesProvider = FutureProvider<GenderRates>((ref) async {
  try {
    return await GenderRatesSource().load();
  } on Failure {
    return GenderRates.empty;
  }
});

/// Qué géneros puede tener el Pokémon [showdownId] y cuál es el de por defecto.
/// Mientras se leen las tasas, mitad y mitad.
final genderRuleProvider = Provider.family<GenderRule, String>(
  (ref, showdownId) =>
      ref.watch(genderRatesProvider).value?.ruleFor(showdownId) ??
      GenderRule.unknown,
);

/// Pokémon de la regulación, desde la caché de Champions.
final championsPoolProvider = StreamProvider<List<ChampionsPokemon>>(
  (ref) => ref.watch(championsRepositoryProvider).watchPool(),
);

/// Versión y fecha de los datos de Champions guardados.
final championsInfoProvider = StreamProvider<ChampionsInfo?>(
  (ref) => ref.watch(championsRepositoryProvider).watchInfo(),
);

/// Actualiza el índice de Champions al abrir el Team Builder. Devuelve el
/// fallo si no se pudo (la caché sigue sirviendo) o null si todo salió bien.
/// Sin conexión no llama a la red: la descarga de fondo lo hará al volver.
final championsRefreshProvider = FutureProvider.autoDispose<Failure?>((
  ref,
) async {
  if (ref.read(isOfflineProvider)) return const NetworkFailure();
  try {
    await ref.watch(championsRepositoryProvider).refresh();
    return null;
  } on Failure catch (failure) {
    return failure;
  }
});

/// Pokémon y formato cuyo uso se consulta.
typedef UsageKey = ({String showdownId, TeamFormat format});

/// Lo más usado con un Pokémon en un formato, desde la caché.
final championsUsageProvider = StreamProvider.autoDispose
    .family<UsageSuggestions, UsageKey>(
      (ref, key) => ref
          .watch(championsRepositoryProvider)
          .watchUsage(key.showdownId, key.format),
    );

/// Actualiza el uso de un Pokémon y formato al editarlo; devuelve el fallo, si
/// lo hubo.
final championsUsageRefreshProvider = FutureProvider.autoDispose
    .family<Failure?, UsageKey>((ref, key) async {
      if (ref.read(isOfflineProvider)) return const NetworkFailure();
      try {
        await ref
            .watch(championsRepositoryProvider)
            .refreshUsage(key.showdownId, key.format);
        return null;
      } on Failure catch (failure) {
        return failure;
      }
    });

/// Equipos guardados, el modificado más recientemente primero.
final teamsProvider = StreamProvider<List<Team>>(
  (ref) => ref.watch(teamRepositoryProvider).watchTeams(),
);

/// Tipo, categoría y PP de los movimientos, desde la referencia de PokéAPI ya
/// guardada. Vacío si aún no se descargó.
final championsMoveInfoProvider = FutureProvider<MoveInfoIndex>(
  (ref) => ref.watch(championsLocalSourceProvider).moveInfos(),
);
