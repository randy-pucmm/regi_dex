import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/reduced_motion.dart';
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
      TriviaReady() => _ready(context, ref),
      TriviaCountdown(:final step) => _countdown(context, step),
      TriviaPlaying playing => _playing(context, ref, playing),
      TriviaFinished(:final result, :final unlocked) => _finished(
        context,
        ref,
        result,
        unlocked,
      ),
    };
  }

  /// Pantalla previa: qué se juega y el botón «Iniciar», que queda fijo abajo
  /// y siempre visible aunque el texto no quepa.
  Widget _ready(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        context.l10n.triviaTitle,
                        style: text.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.triviaIntro(
                          TriviaRules.questions,
                          TriviaRules.timeLimit.inSeconds,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: HexChoice(
                label: context.l10n.triviaStart,
                onPressed: ref.read(triviaProvider.notifier).begin,
                ink: RegiTheme.of(context).onScreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cuenta atrás grande al centro: 3, 2, 1 y «¡Listo!». El lector la anuncia.
  Widget _countdown(BuildContext context, int step) {
    final label = step == 0 ? context.l10n.triviaGo : '$step';
    return Center(
      child: Semantics(
        liveRegion: true,
        child: AnimatedSwitcher(
          duration: reducedMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.6, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: Padding(
            key: ValueKey(step),
            padding: const EdgeInsets.all(24),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: RegiTheme.of(context).onScreen,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Alturas aproximadas (a escala de texto 1) de lo que rodea al Pokémon, para
  /// que el Pokémon tome el alto que sobra y no haga falta desplazarse.
  static const _counterHeight = 24.0;
  static const _resultHeight = 26.0;
  static const _optionHeight = 48.0;
  static const _optionLabelHeight = 20.0;
  static const _optionPadding = 12.0;
  static const _gap = 8.0;
  static const _minImage = 96.0;
  static const _maxImage = 200.0;

  /// La pregunta, el tiempo y el Pokémon quedan fijos y siempre visibles; solo
  /// las opciones se desplazan, y solo si ni con el Pokémon en su tamaño mínimo
  /// caben.
  Widget _playing(BuildContext context, WidgetRef ref, TriviaPlaying playing) {
    final text = Theme.of(context).textTheme;
    final answer = playing.question.answer;
    final revealed = playing.revealed;
    final notifier = ref.read(triviaProvider.notifier);
    final ink = RegiTheme.of(context).onScreen;
    final scale = MediaQuery.textScalerOf(context);
    // Una opción mide 48 dp como mínimo y crece con el texto muy grande.
    final labelBased = scale.scale(_optionLabelHeight) + _optionPadding;
    final optionHeight = labelBased > _optionHeight
        ? labelBased
        : _optionHeight;
    final resultHeight = scale.scale(_resultHeight);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: scale.scale(_counterHeight),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                context.l10n.triviaQuestion(
                  playing.number,
                  TriviaRules.questions,
                  playing.score,
                ),
                style: text.titleMedium,
              ),
            ),
          ),
          const SizedBox(height: _gap),
          Text('${playing.secondsLeft} s'),
          LinearProgressIndicator(
            value: playing.secondsLeft / TriviaRules.timeLimit.inSeconds,
          ),
          const SizedBox(height: _gap),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // El resultado y las cuatro opciones, con sus espacios.
                final below =
                    resultHeight +
                    2 * _gap +
                    TriviaRules.options * (optionHeight + _gap);
                final image = (constraints.maxHeight - below).clamp(
                  _minImage,
                  _maxImage,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: image,
                      child: Center(
                        child: PokemonImage(
                          url: answer.spriteUrl,
                          size: image,
                          cacheManager: ref.watch(imageCacheManagerProvider),
                          silhouette: !revealed,
                          label: revealed
                              ? titleCase(answer.name)
                              : context.l10n.triviaSilhouette,
                        ),
                      ),
                    ),
                    const SizedBox(height: _gap),
                    // Siempre ocupa su sitio, para que no salte nada al responder.
                    SizedBox(
                      height: resultHeight,
                      child: revealed
                          // El lector anuncia el resultado sin que haya que
                          // buscarlo.
                          ? Semantics(
                              liveRegion: true,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  playing.chosen == answer.id
                                      ? context.l10n.triviaCorrect
                                      : context.l10n.triviaWas(
                                          titleCase(answer.name),
                                        ),
                                  style: text.titleMedium,
                                ),
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: _gap),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          for (final option in playing.question.options) ...[
                            HexChoice(
                              label: titleCase(option.name),
                              onPressed: () => notifier.answer(option.id),
                              selected: revealed
                                  ? option.id == answer.id
                                  : null,
                              ink: ink,
                            ),
                            const SizedBox(height: _gap),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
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
