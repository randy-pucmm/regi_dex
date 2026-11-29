import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/features/trivia/data/trivia_repository_impl.dart';
import 'package:regi_dex/features/trivia/domain/achievement.dart';
import 'package:regi_dex/features/trivia/domain/trivia.dart';

import '../../../core/database/database_test_helpers.dart';

TriviaResult _game(
  int score,
  List<(int, bool)> answers, {
  DateTime? playedAt,
}) => TriviaResult(
  score: score,
  locale: 'es',
  playedAt: playedAt ?? DateTime(2026, 11, 28),
  answers: [
    for (final (id, correct) in answers)
      TriviaAnswer(
        pokemonId: id,
        correct: correct,
        time: const Duration(seconds: 10),
      ),
  ],
);

void main() {
  test('guarda la partida y sus respuestas enlazadas', () async {
    final db = createTestDatabase();
    addTearDown(db.close);

    await TriviaRepositoryImpl(db).save(
      TriviaResult(
        score: 220,
        locale: 'es',
        playedAt: DateTime(2026, 11, 28),
        answers: const [
          TriviaAnswer(
            pokemonId: 1,
            correct: true,
            time: Duration(milliseconds: 2500),
          ),
          TriviaAnswer(
            pokemonId: 4,
            correct: false,
            time: Duration(seconds: 15),
          ),
        ],
      ),
    );

    final result = await db.select(db.triviaResults).getSingle();
    expect(result.score, 220);
    expect(result.correctAnswers, 1);
    expect(result.totalQuestions, 2);
    expect(result.durationMs, 17500);
    expect(result.locale, 'es');

    final answers = await (db.select(
      db.triviaAnswers,
    )..orderBy([(a) => OrderingTerm.asc(a.id)])).get();
    expect(answers.map((a) => a.triviaResultId), [result.id, result.id]);
    expect(answers.map((a) => a.pokemonId), [1, 4]);
    expect(answers.map((a) => a.correct), [true, false]);
    expect(answers.map((a) => a.timeMs), [2500, 15000]);
  });

  group('logros y ranking', () {
    late AppDatabase db;
    late TriviaRepositoryImpl repo;

    setUp(() {
      db = createTestDatabase();
      repo = TriviaRepositoryImpl(db);
    });
    tearDown(() => db.close());

    test(
      'la primera partida desbloquea Primera partida y no la repite',
      () async {
        expect(await repo.save(_game(0, [(1, false)])), {
          Achievement.firstGame,
        });
        expect(await repo.save(_game(0, [(1, false)])), isEmpty);

        final rows = await db.select(db.achievements).get();
        expect(rows.map((r) => r.code), ['firstGame']);
      },
    );

    test('Experto Regi suma aciertos de varias partidas', () async {
      await repo.save(_game(300, [(377, true), (378, true), (379, true)]));
      final second = await repo.save(
        _game(300, [(486, true), (894, true), (895, true)]),
      );

      expect(second, contains(Achievement.regiExpert));
    });

    test(
      'el ranking ordena por puntos y, si empatan, gana la más antigua',
      () async {
        await repo.save(_game(100, [(1, true)]));
        await repo.save(_game(300, [(1, true)]));
        await repo.save(
          _game(200, [(1, true)], playedAt: DateTime(2026, 11, 28, 10)),
        );
        await repo.save(
          _game(200, [(1, true)], playedAt: DateTime(2026, 11, 27)),
        );

        final scores = await repo.watchTopScores().first;
        expect(scores.map((s) => s.score), [300, 200, 200, 100]);
      },
    );

    test('los logros se leen de la base', () async {
      await repo.save(_game(0, [(1, false)]));

      expect(await repo.watchAchievements().first, {Achievement.firstGame});
    });
  });
}
