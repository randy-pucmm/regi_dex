import 'package:drift/drift.dart';

// Datos del usuario (D11). Sin FK hacia el catálogo: la sync y la restauración
// de integridad nunca los tocan (PS-11, OF-21).

/// Favorito. `pokemonId` es solo un id de PokéAPI, no una FK.
@DataClassName('FavoriteRow')
class Favorites extends Table {
  @override
  String get tableName => 'favorite';

  IntColumn get pokemonId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get artworkLocalPath => text().nullable()();

  @override
  Set<Column> get primaryKey => {pokemonId};
}

/// Preferencias en pares clave/valor: tema, idioma, filtros y orden.
@DataClassName('UserPreferenceRow')
class UserPreferences extends Table {
  @override
  String get tableName => 'user_preference';

  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Partida de trivia terminada.
@DataClassName('TriviaResultRow')
class TriviaResults extends Table {
  @override
  String get tableName => 'trivia_result';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get score => integer()();
  IntColumn get correctAnswers => integer()();
  IntColumn get totalQuestions => integer()();
  IntColumn get durationMs => integer()();
  TextColumn get locale => text()();
  DateTimeColumn get playedAt => dateTime()();
}

/// Respuesta de una partida. `pokemonId` es solo un id de PokéAPI, no una FK.
@DataClassName('TriviaAnswerRow')
class TriviaAnswers extends Table {
  @override
  String get tableName => 'trivia_answer';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get triviaResultId =>
      integer().references(TriviaResults, #id, onDelete: KeyAction.cascade)();
  IntColumn get pokemonId => integer()();
  BoolColumn get correct => boolean()();
  IntColumn get timeMs => integer()();
}

/// Logro desbloqueado. `code` es el `name` de `Achievement`.
@DataClassName('AchievementRow')
class Achievements extends Table {
  @override
  String get tableName => 'achievement';

  TextColumn get code => text()();
  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {code};
}
