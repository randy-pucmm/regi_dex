import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/trivia/domain/achievement.dart';
import 'package:regi_dex/features/trivia/domain/trivia.dart';

/// Cada par es (correcta, milisegundos).
TriviaResult _game(List<(bool, int)> answers) => TriviaResult(
  score: 0,
  locale: 'es',
  playedAt: DateTime(2026),
  answers: [
    for (final (correct, ms) in answers)
      TriviaAnswer(
        pokemonId: 1,
        correct: correct,
        time: Duration(milliseconds: ms),
      ),
  ],
);

void main() {
  test('una partida sin respuestas solo da Primera partida', () {
    expect(earnedAchievements(_game([]), games: 1, regisGuessed: const {}), {
      Achievement.firstGame,
    });
  });

  test('10 incorrectas lentas solo dan Primera partida', () {
    final game = _game([for (var i = 0; i < 10; i++) (false, 10000)]);

    expect(earnedAchievements(game, games: 1, regisGuessed: const {}), {
      Achievement.firstGame,
    });
  });

  test('5 aciertos seguidos dan Racha de 5, sin Partida perfecta', () {
    final game = _game([
      for (var i = 0; i < 4; i++) (true, 10000),
      (false, 10000),
      for (var i = 0; i < 5; i++) (true, 10000),
    ]);

    final earned = earnedAchievements(game, games: 1, regisGuessed: const {});

    expect(earned, contains(Achievement.streak5));
    expect(earned, isNot(contains(Achievement.perfect)));
  });

  test(
    '10 aciertos de 10 s dan Partida perfecta y Racha de 5, no Velocista',
    () {
      final game = _game([for (var i = 0; i < 10; i++) (true, 10000)]);

      final earned = earnedAchievements(game, games: 1, regisGuessed: const {});

      expect(earned, containsAll([Achievement.perfect, Achievement.streak5]));
      expect(earned, isNot(contains(Achievement.speedster)));
    },
  );

  test('media de 2999 ms da Velocista y de 3000 ms no', () {
    final fast = _game([for (var i = 0; i < 10; i++) (false, 2999)]);
    final limit = _game([for (var i = 0; i < 10; i++) (false, 3000)]);

    expect(
      earnedAchievements(fast, games: 1, regisGuessed: const {}),
      contains(Achievement.speedster),
    );
    expect(
      earnedAchievements(limit, games: 1, regisGuessed: const {}),
      isNot(contains(Achievement.speedster)),
    );
  });

  test('Maratón a partir de 10 partidas', () {
    final game = _game([(false, 10000)]);

    expect(
      earnedAchievements(game, games: 10, regisGuessed: const {}),
      contains(Achievement.marathon),
    );
    expect(
      earnedAchievements(game, games: 9, regisGuessed: const {}),
      isNot(contains(Achievement.marathon)),
    );
  });

  test('Experto Regi exige los 6 Regis', () {
    final game = _game([(false, 10000)]);
    final missingOne = {...regiIds}..remove(895);

    expect(
      earnedAchievements(game, games: 1, regisGuessed: regiIds),
      contains(Achievement.regiExpert),
    );
    expect(
      earnedAchievements(game, games: 1, regisGuessed: missingOne),
      isNot(contains(Achievement.regiExpert)),
    );
  });
}
