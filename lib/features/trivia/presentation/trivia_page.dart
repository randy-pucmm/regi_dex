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
            'Para jugar hacen falta al menos ${TriviaRules.minPokemon} Pokémon '
            'con imagen guardada y ahora hay $found. Conéctate un momento para '
            'que se descarguen.',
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
          'Pregunta ${playing.number} de ${TriviaRules.questions} · '
          '${playing.score} pts',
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
            label: revealed ? titleCase(answer.name) : 'Silueta de un Pokémon',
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
          Text(
            playing.chosen == answer.id
                ? '¡Correcto!'
                : 'Era ${titleCase(answer.name)}',
            style: text.titleMedium,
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
          '${result.score} puntos',
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          '${result.correctAnswers} de ${result.totalQuestions} correctas',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        HexChoice(
          label: 'Jugar otra vez',
          onPressed: ref.read(triviaProvider.notifier).restart,
          ink: RegiTheme.of(context).onScreen,
        ),
        const SizedBox(height: 24),
        Text('Mejores partidas', style: text.titleMedium),
        const SizedBox(height: 8),
        for (final (i, s) in scores.indexed)
          Text(
            '${i + 1}. ${s.score} pts · ${s.correctAnswers}/${s.totalQuestions}',
          ),
        const SizedBox(height: 24),
        Text('Logros', style: text.titleMedium),
        for (final a in Achievement.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              have.contains(a) ? Icons.emoji_events : Icons.lock_outline,
            ),
            title: Text(a.title),
            subtitle: Text(a.description),
            trailing: unlocked.contains(a) ? const Text('Nuevo') : null,
          ),
      ],
    );
  }
}
