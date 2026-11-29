import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/user_tables.dart';

part 'trivia_dao.g.dart';

/// Acceso a las partidas de la trivia.
@DriftAccessor(tables: [TriviaResults, TriviaAnswers, Achievements])
class TriviaDao extends DatabaseAccessor<AppDatabase> with _$TriviaDaoMixin {
  TriviaDao(super.attachedDatabase);

  /// Guarda la partida y sus respuestas en una transacción. Pone él el
  /// `triviaResultId` de cada respuesta. Devuelve el id de la partida.
  Future<int> saveResult(
    TriviaResultsCompanion result,
    List<TriviaAnswersCompanion> answers,
  ) => transaction(() async {
    final id = await into(triviaResults).insert(result);
    await batch(
      (b) => b.insertAll(triviaAnswers, [
        for (final answer in answers)
          answer.copyWith(triviaResultId: Value(id)),
      ]),
    );
    return id;
  });

  /// Las [limit] mejores partidas: más puntos primero; si empatan, la más
  /// antigua.
  Stream<List<TriviaResultRow>> watchTop(int limit) =>
      (select(triviaResults)
            ..orderBy([
              (r) => OrderingTerm.desc(r.score),
              (r) => OrderingTerm.asc(r.playedAt),
              (r) => OrderingTerm.asc(r.id),
            ])
            ..limit(limit))
          .watch();

  Future<int> countResults() => triviaResults.count().getSingle();

  /// De [pokemonIds], los que se acertaron alguna vez.
  Future<Set<int>> guessedAmong(Set<int> pokemonIds) async {
    final query = selectOnly(triviaAnswers, distinct: true)
      ..addColumns([triviaAnswers.pokemonId])
      ..where(
        triviaAnswers.correct.equals(true) &
            triviaAnswers.pokemonId.isIn(pokemonIds),
      );
    return {
      for (final row in await query.get()) row.read(triviaAnswers.pokemonId)!,
    };
  }

  Future<Set<String>> unlockedCodes() async => {
    for (final row in await select(achievements).get()) row.code,
  };

  Stream<Set<String>> watchUnlockedCodes() =>
      select(achievements)
          .watch()
          .map((rows) => {for (final row in rows) row.code});

  /// Guarda [codes] con fecha [at]. Los que ya estaban no cambian.
  Future<void> unlock(Iterable<String> codes, DateTime at) => batch(
    (b) => b.insertAll(achievements, [
      for (final code in codes)
        AchievementsCompanion.insert(code: code, unlockedAt: at),
    ], mode: InsertMode.insertOrIgnore),
  );
}
