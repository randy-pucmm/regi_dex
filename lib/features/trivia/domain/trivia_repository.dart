import 'achievement.dart';
import 'trivia.dart';

/// Partidas jugadas y logros. Son datos del usuario: la sync nunca los toca
/// (PS-11).
abstract interface class TriviaRepository {
  /// Guarda la partida y desbloquea sus logros en una transacción. Devuelve
  /// los que desbloqueó esta partida.
  Future<Set<Achievement>> save(TriviaResult result);

  /// Las [TriviaRules.rankingSize] mejores partidas: más puntos primero; si
  /// empatan, la más antigua.
  Stream<List<TriviaScore>> watchTopScores();

  Stream<Set<Achievement>> watchAchievements();
}
