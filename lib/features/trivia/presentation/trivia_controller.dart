import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../pokemon/domain/pokemon.dart';
import '../domain/achievement.dart';
import '../domain/trivia.dart';

sealed class TriviaState {
  const TriviaState();
}

class TriviaLoading extends TriviaState {
  const TriviaLoading();
}

/// Hay menos de [TriviaRules.minPokemon] sprites en la caché.
class TriviaNotEnough extends TriviaState {
  const TriviaNotEnough(this.found);
  final int found;
}

/// Las preguntas están listas y se espera a que el jugador pulse «Iniciar».
class TriviaReady extends TriviaState {
  const TriviaReady();
}

/// Cuenta atrás antes de la primera pregunta: [step] vale 3, 2 y 1, y 0 es
/// «¡Listo!».
class TriviaCountdown extends TriviaState {
  const TriviaCountdown(this.step);
  final int step;
}

class TriviaPlaying extends TriviaState {
  const TriviaPlaying({
    required this.question,
    required this.number,
    required this.score,
    required this.secondsLeft,
    this.revealed = false,
    this.chosen,
  });

  final TriviaQuestion question;

  /// De 1 a [TriviaRules.questions].
  final int number;
  final int score;
  final int secondsLeft;

  /// Ya respondió o se agotó el tiempo: se ve el Pokémon.
  final bool revealed;

  /// Id que eligió; null si no eligió.
  final int? chosen;
}

class TriviaFinished extends TriviaState {
  const TriviaFinished(this.result, {this.unlocked = const {}});
  final TriviaResult result;

  /// Logros que desbloqueó esta partida.
  final Set<Achievement> unlocked;
}

final triviaProvider =
    NotifierProvider.autoDispose<TriviaController, TriviaState>(
      TriviaController.new,
    );

/// Una partida. `restart` vuelve a ejecutar [build] sobre la misma instancia.
/// Flujo: carga, [TriviaReady] («Iniciar»), [TriviaCountdown] (3, 2, 1 y
/// «¡Listo!»), las preguntas y [TriviaFinished].
class TriviaController extends Notifier<TriviaState> {
  static const revealTime = Duration(milliseconds: 1500);

  /// Cuánto dura cada número de la cuenta atrás.
  static const countdownStep = Duration(seconds: 1);

  /// Cuánto se ve «¡Listo!» antes de la primera pregunta.
  static const goTime = Duration(milliseconds: 700);

  /// Número desde el que cuenta la cuenta atrás.
  static const countdownFrom = 3;

  final _answers = <TriviaAnswer>[];
  late List<TriviaQuestion> _questions;
  var _index = 0;
  var _score = 0;
  late DateTime _shownAt;
  Timer? _timer;

  /// «Jugar otra vez» ya expresa que se quiere jugar: salta el «Iniciar».
  var _autoStart = false;

  @override
  TriviaState build() {
    _answers.clear();
    _index = 0;
    _score = 0;
    ref.onDispose(() => _timer?.cancel());
    unawaited(_start());
    return const TriviaLoading();
  }

  /// [pokemonId] null: se agotó el tiempo.
  void answer(int? pokemonId) {
    final current = state;
    if (current is! TriviaPlaying || current.revealed) return;
    _timer?.cancel();

    final raw = clock.now().difference(_shownAt);
    final elapsed = raw.isNegative
        ? Duration.zero
        : raw > TriviaRules.timeLimit
        ? TriviaRules.timeLimit
        : raw;
    final correct = pokemonId == current.question.answer.id;
    _score += triviaPoints(correct: correct, elapsed: elapsed);
    _answers.add(
      TriviaAnswer(
        pokemonId: current.question.answer.id,
        correct: correct,
        time: elapsed,
      ),
    );
    state = TriviaPlaying(
      question: current.question,
      number: current.number,
      score: _score,
      secondsLeft: current.secondsLeft,
      revealed: true,
      chosen: pokemonId,
    );
    _timer = Timer(revealTime, _next);
  }

  /// Empieza la cuenta atrás de «Iniciar»; no hace nada si no se está esperando.
  void begin() {
    if (state is! TriviaReady) return;
    _countdown(countdownFrom);
  }

  /// Vuelve a empezar y va directo a la cuenta atrás.
  void restart() {
    _autoStart = true;
    ref.invalidateSelf();
  }

  Future<void> _start() async {
    final all = await ref.read(watchPokemonProvider)().first;
    if (!ref.mounted) return;

    final cache = ref.read(imageCacheManagerProvider);
    final pool = <Pokemon>[];
    for (final pokemon in [...all]..shuffle()) {
      if (pool.length == TriviaRules.minPokemon) break;
      final url = pokemon.spriteUrl;
      if (url != null && await cache.getFileFromCache(url) != null) {
        pool.add(pokemon);
      }
    }
    if (!ref.mounted) return;

    if (pool.length < TriviaRules.minPokemon) {
      state = TriviaNotEnough(pool.length);
      return;
    }
    _questions = buildQuestions(pool, Random());
    if (_autoStart) {
      _autoStart = false;
      _countdown(countdownFrom);
    } else {
      state = const TriviaReady();
    }
  }

  /// Muestra [step] (3, 2, 1 y 0 para «¡Listo!») y pasa al siguiente.
  void _countdown(int step) {
    state = TriviaCountdown(step);
    _timer = Timer(
      step == 0 ? goTime : countdownStep,
      step == 0 ? _show : () => _countdown(step - 1),
    );
  }

  void _show() {
    _shownAt = clock.now();
    state = TriviaPlaying(
      question: _questions[_index],
      number: _index + 1,
      score: _score,
      secondsLeft: TriviaRules.timeLimit.inSeconds,
    );
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final left = TriviaRules.timeLimit - clock.now().difference(_shownAt);
    if (left <= Duration.zero) return answer(null);
    final current = state;
    if (current is! TriviaPlaying) return;
    state = TriviaPlaying(
      question: current.question,
      number: current.number,
      score: current.score,
      secondsLeft: left.inSeconds,
    );
  }

  void _next() {
    _index++;
    if (_index < _questions.length) {
      _show();
    } else {
      _finish();
    }
  }

  void _finish() {
    final repository = ref.read(triviaRepositoryProvider);
    final result = TriviaResult(
      score: _score,
      answers: List.unmodifiable(_answers),
      // La app solo está en español hasta RD-33.
      locale: 'es',
      playedAt: clock.now(),
    );
    final finished = TriviaFinished(result);
    state = finished;
    unawaited(
      repository.save(result).then((unlocked) {
        // Sin aviso si ya se salió o se empezó otra partida.
        if (ref.mounted && state == finished) {
          state = TriviaFinished(result, unlocked: unlocked);
        }
      }),
    );
  }
}
