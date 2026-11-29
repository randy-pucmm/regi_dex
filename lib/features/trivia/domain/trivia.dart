import 'dart:math';

import '../../pokemon/domain/pokemon.dart';

/// Reglas de la partida (RF-TRV-01, RF-TRV-02, RF-TRV-05).
abstract final class TriviaRules {
  static const questions = 10;
  static const options = 4;
  static const minPokemon = 20;
  static const timeLimit = Duration(seconds: 15);
  static const hitPoints = 100;
  static const bonusPerSecond = 10;
  static const rankingSize = 10;
}

class TriviaQuestion {
  const TriviaQuestion({required this.answer, required this.options});

  final Pokemon answer;

  /// [TriviaRules.options] Pokémon distintos, uno de ellos [answer], en orden
  /// aleatorio.
  final List<Pokemon> options;
}

/// [TriviaRules.questions] preguntas con respuestas distintas sacadas de
/// [pool]; las opciones incorrectas también salen de [pool].
List<TriviaQuestion> buildQuestions(List<Pokemon> pool, Random random) {
  assert(pool.length >= TriviaRules.minPokemon);
  final answers = [...pool]..shuffle(random);
  return [
    for (final answer in answers.take(TriviaRules.questions))
      TriviaQuestion(
        answer: answer,
        options: [
          ...([
            ...pool.where((p) => p.id != answer.id),
          ]..shuffle(random)).take(TriviaRules.options - 1),
          answer,
        ]..shuffle(random),
      ),
  ];
}

/// Puntos de una respuesta dada [elapsed] después de mostrar la pregunta.
/// Con `elapsed >= timeLimit` se agotó el tiempo y vale 0.
int triviaPoints({required bool correct, required Duration elapsed}) {
  if (!correct || elapsed >= TriviaRules.timeLimit) return 0;
  final left =
      TriviaRules.timeLimit - (elapsed.isNegative ? Duration.zero : elapsed);
  return TriviaRules.hitPoints + TriviaRules.bonusPerSecond * left.inSeconds;
}

class TriviaAnswer {
  const TriviaAnswer({
    required this.pokemonId,
    required this.correct,
    required this.time,
  });

  /// La respuesta correcta de la pregunta.
  final int pokemonId;
  final bool correct;
  final Duration time;
}

class TriviaResult {
  const TriviaResult({
    required this.score,
    required this.answers,
    required this.locale,
    required this.playedAt,
  });

  final int score;
  final List<TriviaAnswer> answers;
  final String locale;
  final DateTime playedAt;

  int get correctAnswers => answers.where((a) => a.correct).length;
  int get totalQuestions => answers.length;
  Duration get duration =>
      answers.fold(Duration.zero, (sum, a) => sum + a.time);
}

/// Una partida en el ranking.
typedef TriviaScore = ({int score, int correctAnswers, int totalQuestions});
