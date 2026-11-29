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
}) async {
  final db = createTestDatabase();
  addTearDown(db.close);
  // Alto suficiente para que la lista construya las cuatro opciones.
  useScreen(tester, const Size(400, 1000));
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        pokemonRepositoryProvider.overrideWithValue(_Catalog(count)),
        imageCacheManagerProvider.overrideWithValue(_Cache(cached)),
      ],
      child: regiHost(const TriviaPage()),
    ),
  );
  await tester.pump();
  await tester.pump();
  return db;
}

TriviaState _state(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(TriviaPage)))
        .read(triviaProvider);

void main() {
  testWidgets('con menos de 20 sprites guardados avisa que no se puede jugar', (
    tester,
  ) async {
    await _pump(tester, count: 25, cached: 19);

    expect(find.textContaining('ahora hay 19'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('una partida completa se guarda y se puede jugar otra vez', (
    tester,
  ) async {
    final db = await _pump(tester, count: 20, cached: 20);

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

    await tester.tap(find.text('JUGAR OTRA VEZ'));
    await tester.pump();
    await tester.pump();
    final state = _state(tester);
    expect(state, isA<TriviaPlaying>());
    expect((state as TriviaPlaying).number, 1);
    expect(state.score, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });

  testWidgets('si se agota el tiempo cuenta como fallo', (tester) async {
    await _pump(tester, count: 20, cached: 20);

    await tester.pump(TriviaRules.timeLimit);

    final state = _state(tester) as TriviaPlaying;
    expect(find.textContaining('Era '), findsOneWidget);
    expect(state.revealed, isTrue);
    expect(state.chosen, isNull);
    expect(state.score, 0);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
