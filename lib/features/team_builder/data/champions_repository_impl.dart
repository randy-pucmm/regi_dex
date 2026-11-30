import '../../../core/sync/foreground_activity.dart';
import '../domain/champions_info.dart';
import '../domain/champions_pokemon.dart';
import '../domain/champions_repository.dart';
import '../domain/team_format.dart';
import '../domain/usage_suggestions.dart';
import 'champions_local_source.dart';
import 'champions_sync.dart';
import 'champions_usage_sync.dart';

/// [ChampionsRepository] sobre la caché de Drift y la sincronización de 24 h.
class ChampionsRepositoryImpl implements ChampionsRepository {
  ChampionsRepositoryImpl({
    required this._local,
    required this._sync,
    required this._usageSync,
    this._activity,
  });

  final ChampionsLocalSource _local;
  final ChampionsSync _sync;
  final ChampionsUsageSync _usageSync;

  /// Cuenta lo que se pide desde pantalla como primer plano para que la
  /// descarga masiva de fondo le ceda el paso; opcional.
  final ForegroundActivity? _activity;

  Future<T> _foreground<T>(Future<T> Function() action) {
    final activity = _activity;
    return activity == null ? action() : activity.track(action);
  }

  @override
  Stream<List<ChampionsPokemon>> watchPool() async* {
    // El catálogo de PokéAPI puede haber llegado después que Champions.
    await _local.resolvePokeApiIds();
    yield* _local.watchPool();
  }

  @override
  Stream<ChampionsInfo?> watchInfo() => _local.watchInfo();

  @override
  Future<List<String>> learnableMoves(String showdownId) =>
      _local.learnableMoves(showdownId);

  @override
  Future<void> refresh({bool force = false}) async {
    await _foreground(() => _sync.sync(force: force));
  }

  @override
  Stream<UsageSuggestions> watchUsage(String showdownId, TeamFormat format) =>
      _local.watchUsage(showdownId, format);

  @override
  Future<void> refreshUsage(
    String showdownId,
    TeamFormat format, {
    bool force = false,
  }) async {
    await _foreground(() => _usageSync.sync(showdownId, format, force: force));
  }
}
