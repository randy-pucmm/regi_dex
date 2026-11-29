import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../domain/achievement.dart';
import '../domain/trivia.dart';
import '../domain/trivia_repository.dart';

/// [TriviaRepository] sobre `trivia_result`, `trivia_answer` y `achievement`.
class TriviaRepositoryImpl implements TriviaRepository {
  TriviaRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Future<Set<Achievement>> save(TriviaResult result) {
    final dao = _db.triviaDao;
    return _db.transaction(() async {
      await dao.saveResult(
        TriviaResultsCompanion.insert(
          score: result.score,
          correctAnswers: result.correctAnswers,
          totalQuestions: result.totalQuestions,
          durationMs: result.duration.inMilliseconds,
          locale: result.locale,
          playedAt: result.playedAt,
        ),
        [
          for (final answer in result.answers)
            TriviaAnswersCompanion(
              pokemonId: Value(answer.pokemonId),
              correct: Value(answer.correct),
              timeMs: Value(answer.time.inMilliseconds),
            ),
        ],
      );
      final earned = earnedAchievements(
        result,
        games: await dao.countResults(),
        regisGuessed: await dao.guessedAmong(regiIds),
      );
      final before = await dao.unlockedCodes();
      final fresh = {
        for (final a in earned)
          if (!before.contains(a.name)) a,
      };
      await dao.unlock(fresh.map((a) => a.name), result.playedAt);
      return fresh;
    });
  }

  @override
  Stream<List<TriviaScore>> watchTopScores() => _db.triviaDao
      .watchTop(TriviaRules.rankingSize)
      .map(
        (rows) => [
          for (final r in rows)
            (
              score: r.score,
              correctAnswers: r.correctAnswers,
              totalQuestions: r.totalQuestions,
            ),
        ],
      );

  /// Un `code` que ya no exista en [Achievement] se ignora.
  @override
  Stream<Set<Achievement>> watchAchievements() =>
      _db.triviaDao.watchUnlockedCodes().map(
        (codes) => {
          for (final code in codes) ?Achievement.values.asNameMap()[code],
        },
      );
}
