import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../pokemon/domain/title_case.dart';
import '../domain/achievement.dart';
import '../domain/trivia.dart';
import 'trivia_controller.dart';
import '../../../l10n/l10n.dart';

(String, String) _achievementTexts(
  AppLocalizations l10n,
  Achievement a,
) => switch (a) {
  Achievement.firstGame => (
    l10n.achievementFirstGame,
    l10n.achievementFirstGameText,
  ),
  Achievement.streak5 => (l10n.achievementStreak5, l10n.achievementStreak5Text),
  Achievement.perfect => (l10n.achievementPerfect, l10n.achievementPerfectText),
  Achievement.regiExpert => (
    l10n.achievementRegiExpert,
    l10n.achievementRegiExpertText,
  ),
  Achievement.speedster => (
    l10n.achievementSpeedster,
    l10n.achievementSpeedsterText,
  ),
  Achievement.marathon => (
    l10n.achievementMarathon,
    l10n.achievementMarathonText,
  ),
};

class TriviaPage extends ConsumerWidget {
  const TriviaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(triviaProvider)) {
      TriviaLoading() => const SizedBox.shrink(),
      TriviaNotEnough(:final found) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            context.l10n.triviaNotEnough(TriviaRules.minPokemon, found),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      TriviaPlaying playing => _playing(context, ref, playing),
      TriviaFinished(:final result, :final unlocked) => _finished(
        context,
        ref,
        result,
        unlocked,
      ),
    };
  }

  Widget _playing(BuildContext context, WidgetRef ref, TriviaPlaying playing) {
    final text = Theme.of(context).textTheme;
    final answer = playing.question.answer;
    final revealed = playing.revealed;
    final notifier = ref.read(triviaProvider.notifier);
    final ink = RegiTheme.of(context).onScreen;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.l10n.triviaQuestion(
            playing.number,
            TriviaRules.questions,
            playing.score,
          ),
          style: text.titleMedium,
        ),
        const SizedBox(height: 12),
        Text('${playing.secondsLeft} s'),
        LinearProgressIndicator(
          value: playing.secondsLeft / TriviaRules.timeLimit.inSeconds,
        ),
        const SizedBox(height: 16),
        Center(
          child: PokemonImage(
            url: answer.spriteUrl,
            size: 200,
            cacheManager: ref.watch(imageCacheManagerProvider),
            silhouette: !revealed,
            label: revealed
                ? titleCase(answer.name)
                : context.l10n.triviaSilhouette,
          ),
        ),
        const SizedBox(height: 16),
        for (final option in playing.question.options) ...[
          HexChoice(
            label: titleCase(option.name),
            onPressed: () => notifier.answer(option.id),
            selected: revealed ? option.id == answer.id : null,
            ink: ink,
          ),
          const SizedBox(height: 8),
        ],
        if (revealed)
          // El lector anuncia el resultado sin que haya que buscarlo.
          Semantics(
            liveRegion: true,
            child: Text(
              playing.chosen == answer.id
                  ? context.l10n.triviaCorrect
                  : context.l10n.triviaWas(titleCase(answer.name)),
              style: text.titleMedium,
            ),
          ),
      ],
    );
  }

  Widget _finished(
    BuildContext context,
    WidgetRef ref,
    TriviaResult result,
    Set<Achievement> unlocked,
  ) {
    final text = Theme.of(context).textTheme;
    final scores = ref.watch(triviaTopScoresProvider).value ?? const [];
    final have = ref.watch(achievementsProvider).value ?? const <Achievement>{};
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.l10n.triviaPoints(result.score),
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.triviaCorrectCount(
            result.correctAnswers,
            result.totalQuestions,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        HexChoice(
          label: context.l10n.triviaPlayAgain,
          onPressed: ref.read(triviaProvider.notifier).restart,
          ink: RegiTheme.of(context).onScreen,
        ),
        const SizedBox(height: 24),
        Text(context.l10n.triviaBestGames, style: text.titleMedium),
        const SizedBox(height: 8),
        for (final (i, s) in scores.indexed)
          Text(
            '${i + 1}. ${s.score} pts · ${s.correctAnswers}/${s.totalQuestions}',
          ),
        const SizedBox(height: 24),
        Text(context.l10n.triviaAchievements, style: text.titleMedium),
        for (final a in Achievement.values)
          if (_achievementTexts(context.l10n, a) case (
            final title,
            final description,
          ))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                have.contains(a) ? Icons.emoji_events : Icons.lock_outline,
              ),
              title: Text(title),
              subtitle: Text(description),
              trailing: unlocked.contains(a)
                  ? Text(context.l10n.triviaNew)
                  : null,
            ),
      ],
    );
  }
}
