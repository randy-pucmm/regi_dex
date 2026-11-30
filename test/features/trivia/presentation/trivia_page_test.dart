import 'package:file/local.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/pokemon/domain/title_case.dart';
import 'package:regi_dex/features/trivia/domain/trivia.dart';
import 'package:regi_dex/features/trivia/presentation/trivia_controller.dart';
import 'package:regi_dex/features/trivia/presentation/trivia_page.dart';
import 'package:regi_dex/ui/components/pokemon_image.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../helpers/fake_image_cache.dart';
import '../../../helpers/ui_test_helpers.dart';
import '../../pokemon/fake_pokemon_repository.dart';

class _Catalog extends FakePokemonRepository {
  _Catalog(this.count);

  final int count;

  @override
  Stream<List<Pokemon>> watchPokemon(query) => Stream.value([
    for (var i = 1; i <= count; i++)
      Pokemon(
        id: i,
        name: 'poke$i',
        baseStatTotal: 0,
        types: const [],
        spriteUrl: 'https://s/$i.png',
      ),
  ]);
}

/// Con sprites de id menor o igual que [cached] en la caché.
class _Cache extends FakeImageCache {
  _Cache(this.cached);

  final int cached;

  @override
  Future<FileInfo?> getFileFromCache(
    String key, {
    bool ignoreMemCache = false,
  }) async {
    final id = int.parse(key.split('/').last.split('.').first);
    return id <= cached
        ? FileInfo(
            const LocalFileSystem().file('x'),
            FileSource.Cache,
            DateTime(2100),
            key,
          )
        : null;
  }
}

Future<AppDatabase> _pump(
  WidgetTester tester, {
  required int count,
  required int cached,
  // Alto suficiente para que la lista construya las cuatro opciones.
  Size size = const Size(400, 1000),
  double textScale = 1,
}) async {
  final db = createTestDatabase();
  addTearDown(db.close);
  useScreen(tester, size, textScale: textScale);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        pokemonRepositoryProvider.overrideWithValue(_Catalog(count)),
        imageCacheManagerProvider.overrideWithValue(_Cache(cached)),
      ],
      child: regiHost(const TriviaPage(), textScale: textScale),
    ),
  );
  await tester.pump();
  await tester.pump();
  return db;
}

TriviaState _state(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TriviaPage)))
        .read(triviaProvider);

/// Deja pasar la cuenta atrás (3, 2, 1 y «¡Listo!») hasta la primera pregunta.
Future<void> _countdown(WidgetTester tester) async {
  for (var i = 0; i < TriviaController.countdownFrom; i++) {
    await tester.pump(TriviaController.countdownStep);
  }
  await tester.pump(TriviaController.goTime);
}

/// Pulsa «Iniciar» y espera a que salga la primera pregunta.
Future<void> _begin(WidgetTester tester) async {
  await tester.tap(find.text('INICIAR'));
  await tester.pump();
  await _countdown(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('con menos de 20 sprites guardados avisa que no se puede jugar', (
    tester,
  ) async {
    await _pump(tester, count: 25, cached: 19);

    expect(find.textContaining('ahora hay 19'), findsOneWidget);
    expect(find.text('INICIAR'), findsNothing);
    await _close(tester);
  });

  group('antes de empezar', () {
    testWidgets('hay un botón «Iniciar» y no corre el tiempo', (tester) async {
      await _pump(tester, count: 20, cached: 20);

      expect(_state(tester), isA<TriviaReady>());
      expect(find.text('INICIAR'), findsOneWidget);
      expect(find.text('¿Quién es ese Pokémon?'), findsOneWidget);
      expect(find.textContaining('10 preguntas'), findsOneWidget);
      expect(find.byType(PokemonImage), findsNothing);

      await tester.pump(const Duration(seconds: 60));

      expect(_state(tester), isA<TriviaReady>());
      await _close(tester);
    });

    testWidgets('«Iniciar» cuenta 3, 2, 1 y «¡Listo!» antes de la primera '
        'pregunta', (tester) async {
      await _pump(tester, count: 20, cached: 20);

      const peek = Duration(milliseconds: 50);
      final rest = TriviaController.countdownStep - peek;

      await tester.tap(find.text('INICIAR'));
      await tester.pump(peek);
      expect((_state(tester) as TriviaCountdown).step, 3);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('INICIAR'), findsNothing);

      await tester.pump(rest);
      await tester.pump(peek);
      expect((_state(tester) as TriviaCountdown).step, 2);
      expect(find.text('2'), findsOneWidget);

      await tester.pump(rest);
      await tester.pump(peek);
      expect((_state(tester) as TriviaCountdown).step, 1);
      expect(find.text('1'), findsOneWidget);

      await tester.pump(rest);
      await tester.pump(peek);
      expect((_state(tester) as TriviaCountdown).step, 0);
      expect(find.text('¡Listo!'), findsOneWidget);
      expect(find.byType(PokemonImage), findsNothing);

      await tester.pump(TriviaController.goTime - peek);
      final playing = _state(tester) as TriviaPlaying;
      expect(playing.number, 1);
      // El tiempo de la pregunta no corrió durante la cuenta atrás.
      expect(playing.secondsLeft, TriviaRules.timeLimit.inSeconds);
      await _close(tester);
    });

    testWidgets('con el texto al 200 % en 320×568 «Iniciar» sigue a la vista', (
      tester,
    ) async {
      const small = Size(320, 568);
      await _pump(tester, count: 20, cached: 20, size: small, textScale: 2);

      final button = tester.getRect(find.text('INICIAR'));
      expect((Offset.zero & small).contains(button.bottomRight), isTrue);
      expect(tester.takeException(), isNull);
      await _close(tester);
    });

    testWidgets('pulsar «Iniciar» dos veces no reinicia la cuenta', (
      tester,
    ) async {
      await _pump(tester, count: 20, cached: 20);

      await tester.tap(find.text('INICIAR'));
      await tester.pump(TriviaController.countdownStep);
      expect((_state(tester) as TriviaCountdown).step, 2);

      ProviderScope.containerOf(tester.element(find.byType(TriviaPage)))
          .read(triviaProvider.notifier)
          .begin();
      await tester.pump();

      expect((_state(tester) as TriviaCountdown).step, 2);
      await _close(tester);
    });
  });

  testWidgets('una partida completa se guarda y se puede jugar otra vez', (
    tester,
  ) async {
    final db = await _pump(tester, count: 20, cached: 20);
    await _begin(tester);

    for (var i = 0; i < TriviaRules.questions; i++) {
      final answer = (_state(tester) as TriviaPlaying).question.answer;
      await tester.tap(find.text(titleCase(answer.name).toUpperCase()));
      await tester.pump(TriviaController.revealTime);
    }
    expect(find.text('10 de 10 correctas'), findsOneWidget);

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    final results = await db.select(db.triviaResults).get();
    expect(results.single.correctAnswers, 10);
    expect(await db.select(db.triviaAnswers).get(), hasLength(10));
    useScreen(tester, const Size(400, 2000));
    await tester.pump();
    expect(find.text('1. 2500 pts · 10/10'), findsOneWidget);
    expect(find.text('Nuevo'), findsNWidgets(4));
    expect(find.text('Maratón'), findsOneWidget);

    // «Jugar otra vez» ya es empezar: salta el «Iniciar» y va a la cuenta atrás.
    await tester.tap(find.text('JUGAR OTRA VEZ'));
    await tester.pump();
    await tester.pump();
    expect(_state(tester), isA<TriviaCountdown>());
    expect(find.text('INICIAR'), findsNothing);

    await _countdown(tester);
    final state = _state(tester);
    expect(state, isA<TriviaPlaying>());
    expect((state as TriviaPlaying).number, 1);
    expect(state.score, 0);

    await _close(tester);
  });

  testWidgets('si se agota el tiempo cuenta como fallo', (tester) async {
    await _pump(tester, count: 20, cached: 20);
    await _begin(tester);

    await tester.pump(TriviaRules.timeLimit);

    final state = _state(tester) as TriviaPlaying;
    expect(find.textContaining('Era '), findsOneWidget);
    expect(state.revealed, isTrue);
    expect(state.chosen, isNull);
    expect(state.score, 0);

    await _close(tester);
  });

  group('la pregunta cabe sin desplazarse', () {
    // Lo que queda a la pantalla de trivia en un teléfono corriente: sin la
    // cabecera de la carcasa ni la barra inferior.
    const phone = Size(360, 520);

    Rect rectOf(WidgetTester tester, Finder finder) => tester.getRect(finder);

    Future<void> expectFixedAndVisible(
      WidgetTester tester,
      Size size, {
      required bool optionsMayScroll,
    }) async {
      final screen = Offset.zero & size;
      expect(tester.takeException(), isNull);

      // El texto de la pregunta, el tiempo y la barra, siempre a la vista.
      for (final finder in [
        find.textContaining('Pregunta 1 de 10'),
        find.text('15 s'),
        find.byType(LinearProgressIndicator),
        find.byType(PokemonImage),
      ]) {
        final rect = rectOf(tester, finder);
        expect(
          screen.contains(rect.topLeft) && screen.contains(rect.bottomRight),
          isTrue,
          reason: '$finder está en $rect y la pantalla es $screen',
        );
      }
      // El Pokémon no se queda minúsculo.
      expect(
        tester.getSize(find.byType(PokemonImage)).height,
        greaterThanOrEqualTo(96),
      );

      // Solo las opciones se desplazan, y en un teléfono corriente ni eso.
      final options = tester.state<ScrollableState>(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      if (!optionsMayScroll) {
        expect(options.position.maxScrollExtent, 0);
      }
      expect(
        find.descendant(
          of: find.byType(ListView),
          matching: find.byType(PokemonImage),
        ),
        findsNothing,
      );
    }

    for (final scale in [1.0, 1.3]) {
      testWidgets('en 360×520 con el texto al ${(scale * 100).round()} %', (
        tester,
      ) async {
        await _pump(
          tester,
          count: 20,
          cached: 20,
          size: phone,
          textScale: scale,
        );
        await _begin(tester);

        await expectFixedAndVisible(tester, phone, optionsMayScroll: false);
        await _close(tester);
      });
    }

    testWidgets('en 320×568 con el texto al 200 % solo se desplazan las '
        'opciones', (tester) async {
      const small = Size(320, 568);
      await _pump(tester, count: 20, cached: 20, size: small, textScale: 2);
      await _begin(tester);

      await expectFixedAndVisible(tester, small, optionsMayScroll: true);
      await _close(tester);
    });

    testWidgets(
      'al responder el resultado sale junto al Pokémon y nada salta',
      (tester) async {
        await _pump(tester, count: 20, cached: 20, size: phone);
        await _begin(tester);
        final image = rectOf(tester, find.byType(PokemonImage));
        final answer = (_state(tester) as TriviaPlaying).question.answer;

        await tester.tap(find.text(titleCase(answer.name).toUpperCase()));
        await tester.pump();

        expect(find.text('¡Correcto!'), findsOneWidget);
        final result = rectOf(tester, find.text('¡Correcto!'));
        expect((Offset.zero & phone).contains(result.bottomRight), isTrue);
        // El Pokémon no se mueve ni cambia de tamaño al revelarse.
        expect(rectOf(tester, find.byType(PokemonImage)), image);
        await tester.pump(TriviaController.revealTime);
        await _close(tester);
      },
    );
  });
}
