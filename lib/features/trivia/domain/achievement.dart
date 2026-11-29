import 'trivia.dart';

/// Logros de la trivia (RF-TRV-04). El `name` se guarda en la base.
enum Achievement {
  firstGame,
  streak5,
  perfect,
  regiExpert,
  speedster,
  marathon,
}

/// Regirock, Regice, Registeel, Regigigas, Regieleki y Regidrago.
const regiIds = {377, 378, 379, 486, 894, 895};

/// Logros que se cumplen tras [last]. [games] cuenta las partidas terminadas,
/// incluida [last]. [regisGuessed] son los Regis acertados alguna vez, también
/// en [last].
Set<Achievement> earnedAchievements(
  TriviaResult last, {
  required int games,
  required Set<int> regisGuessed,
}) {
  var streak = 0;
  var best = 0;
  for (final answer in last.answers) {
    streak = answer.correct ? streak + 1 : 0;
    if (streak > best) best = streak;
  }
  final played = last.totalQuestions > 0;
  final averageLimit = const Duration(seconds: 3) * last.totalQuestions;
  return {
    Achievement.firstGame,
    if (best >= 5) Achievement.streak5,
    if (played && last.correctAnswers == last.totalQuestions)
      Achievement.perfect,
    if (regisGuessed.containsAll(regiIds)) Achievement.regiExpert,
    if (played && last.duration < averageLimit) Achievement.speedster,
    if (games >= 10) Achievement.marathon,
  };
}
