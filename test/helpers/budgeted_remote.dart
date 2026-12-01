import 'package:regi_dex/core/sync/api_budget.dart';
import 'package:regi_dex/features/pokemon/data/pokemon_remote_source.dart';

/// Remoto cuyas llamadas pasan por el presupuesto, como en la app: cada una
/// reserva cupo, registra su estado HTTP y puede quedar bloqueada.
class BudgetedRemote implements PokemonRemoteSource {
  BudgetedRemote(this._inner, this._budget);

  final PokemonRemoteSource _inner;
  final ApiBudget _budget;

  @override
  Future<Map<String, dynamic>> fetchReference() =>
      _budget.guard('GetReferenceData', _inner.fetchReference);

  @override
  Future<Map<String, dynamic>> fetchPage({
    required int offset,
    required int limit,
  }) => _budget.guard(
    'GetPokemonPage',
    () => _inner.fetchPage(offset: offset, limit: limit),
  );

  @override
  Future<Map<String, dynamic>> fetchDetail(int id) =>
      _budget.guard('GetPokemonDetail', () => _inner.fetchDetail(id));

  @override
  Future<Map<String, dynamic>> fetchDetailBatch(List<int> ids) => _budget.guard(
    'GetPokemonDetailsBatch',
    () => _inner.fetchDetailBatch(ids),
    lane: BudgetLane.background,
  );

  @override
  Future<Map<String, dynamic>> searchPokemon({
    String? name,
    int? number,
    int limit = PokemonRemoteSource.searchLimit,
  }) => _budget.guard(
    'SearchPokemonRemote',
    () => _inner.searchPokemon(name: name, number: number, limit: limit),
  );

  @override
  Future<Map<String, dynamic>> fetchByIds(List<int> ids) =>
      _budget.guard('GetPokemonsByIds', () => _inner.fetchByIds(ids));
}
