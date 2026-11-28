import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/domain/champions_info.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/champions_repository.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/domain/usage_suggestions.dart';

/// [ChampionsRepository] en memoria para probar pantallas sin red ni base.
class FakeChampionsRepository implements ChampionsRepository {
  FakeChampionsRepository({
    this.pool = const [],
    this.info,
    this.learnsets = const {},
    this.usage = const {},
    this.refreshFailure,
    this.usageFailure,
  });

  List<ChampionsPokemon> pool;
  ChampionsInfo? info;

  /// Movimientos aprendibles por `showdownId`.
  Map<String, List<String>> learnsets;

  /// Uso por `showdownId` (el mismo en cualquier formato).
  Map<String, UsageSuggestions> usage;

  /// Si no es null, `refresh` lanza este fallo.
  Failure? refreshFailure;

  /// Si no es null, `refreshUsage` lanza este fallo.
  Failure? usageFailure;

  var refreshCalls = 0;
  final usageRefreshes = <String>[];

  @override
  Stream<List<ChampionsPokemon>> watchPool() => Stream.value(pool);

  @override
  Stream<ChampionsInfo?> watchInfo() => Stream.value(info);

  @override
  Future<List<String>> learnableMoves(String showdownId) async =>
      learnsets[showdownId] ?? const [];

  @override
  Future<void> refresh({bool force = false}) async {
    refreshCalls++;
    final failure = refreshFailure;
    if (failure != null) throw failure;
  }

  @override
  Stream<UsageSuggestions> watchUsage(String showdownId, TeamFormat format) =>
      Stream.value(usage[showdownId] ?? UsageSuggestions.empty);

  @override
  Future<void> refreshUsage(
    String showdownId,
    TeamFormat format, {
    bool force = false,
  }) async {
    usageRefreshes.add('${format.apiName}:$showdownId');
    final failure = usageFailure;
    if (failure != null) throw failure;
  }
}
