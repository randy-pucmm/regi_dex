import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/trivia/domain/trivia.dart';

void main() {
  final pool = [
    for (var i = 1; i <= 20; i++)
      Pokemon(id: i, name: 'p$i', baseStatTotal: 0, types: const []),
  ];

  test('buildQuestions da 10 preguntas con respuestas distintas', () {
    final questions = buildQuestions(pool, Random(1));

    expect(questions, hasLength(TriviaRules.questions));
    final answerIds = questions.map((q) => q.answer.id).toSet();
    expect(answerIds, hasLength(TriviaRules.questions));
  });

  test(
    'cada pregunta tiene 4 opciones distintas que incluyen la respuesta',
    () {
      final questions = buildQuestions(pool, Random(1));

      for (final question in questions) {
        final optionIds = question.options.map((p) => p.id).toList();
        expect(optionIds, hasLength(TriviaRules.options));
        expect(optionIds.toSet(), hasLength(TriviaRules.options));
        expect(optionIds, contains(question.answer.id));
      }
    },
  );

  group('triviaPoints', () {
    test('una respuesta incorrecta vale 0', () {
      expect(
        triviaPoints(correct: false, elapsed: const Duration(seconds: 2)),
        0,
      );
    });

    test('una correcta a los 2,5 s vale 220', () {
      expect(
        triviaPoints(
          correct: true,
          elapsed: const Duration(milliseconds: 2500),
        ),
        220,
      );
    });

    test('una correcta a 0 s vale 250', () {
      expect(triviaPoints(correct: true, elapsed: Duration.zero), 250);
    });

    test('un tiempo negativo se trata como 0 s', () {
      expect(
        triviaPoints(correct: true, elapsed: const Duration(seconds: -1)),
        250,
      );
    });

    test('una correcta a 15 s vale 0', () {
      expect(
        triviaPoints(correct: true, elapsed: const Duration(seconds: 15)),
        0,
      );
    });

    test('una correcta a 14,9 s vale 100', () {
      expect(
        triviaPoints(
          correct: true,
          elapsed: const Duration(milliseconds: 14900),
        ),
        100,
      );
    });
  });

  test('TriviaResult suma aciertos y duración de sus respuestas', () {
    final result = TriviaResult(
      score: 0,
      locale: 'es',
      playedAt: DateTime(2026, 11, 28),
      answers: const [
        TriviaAnswer(pokemonId: 1, correct: true, time: Duration(seconds: 1)),
        TriviaAnswer(pokemonId: 2, correct: false, time: Duration(seconds: 2)),
        TriviaAnswer(pokemonId: 3, correct: true, time: Duration(seconds: 3)),
      ],
    );

    expect(result.correctAnswers, 2);
    expect(result.totalQuestions, 3);
    expect(result.duration, const Duration(seconds: 6));
  });
}
