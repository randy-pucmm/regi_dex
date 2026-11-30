import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';

import '../../generated_migrations/schema.dart';

void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test(
    'de v1 a v7 el esquema queda igual al actual y conserva los datos',
    () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          "INSERT INTO generation (id, name) VALUES (1, 'generation-i')",
        )
        ..execute(
          "INSERT INTO species (id, name, generation_id) VALUES (1, 'bulbasaur', 1)",
        )
        ..execute(
          'INSERT INTO pokemon (id, species_id, name, base_stat_total, light_synced_at) '
          "VALUES (1, 1, 'bulbasaur', 318, 1762164000)",
        );

      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 7);

      final row = await db.catalogDao.getPokemon(1);
      expect(row?.name, 'bulbasaur');
      expect(row?.baseStatTotal, 318);
      expect(row?.spriteShinyUrl, isNull);
      expect(row?.artworkShinyUrl, isNull);
      expect(row?.detailSyncedAt, isNull);
      await db.close();
    },
  );

  test('de v2 a v7 pide de nuevo los detalles guardados', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase
      ..execute("INSERT INTO generation (id, name) VALUES (1, 'generation-i')")
      ..execute(
        "INSERT INTO species (id, name, generation_id) VALUES (1, 'bulbasaur', 1)",
      )
      ..execute(
        'INSERT INTO pokemon (id, species_id, name, light_synced_at, detail_synced_at) '
        "VALUES (1, 1, 'bulbasaur', 1762164000, 1762164000)",
      );

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 7);

    final row = await db.catalogDao.getPokemon(1);
    expect(row?.detailSyncedAt, isNull);
    expect(row?.femaleUrl, isNull);
    await db.close();
  });

  test('de v3 a v7 crea las tablas de Champions y de equipos vacías y conserva lo anterior', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase
      ..execute("INSERT INTO generation (id, name) VALUES (1, 'generation-i')")
      ..execute(
        "INSERT INTO species (id, name, generation_id) VALUES (1, 'bulbasaur', 1)",
      )
      ..execute(
        'INSERT INTO pokemon (id, species_id, name, light_synced_at) '
        "VALUES (1, 1, 'bulbasaur', 1762164000)",
      );

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 7);

    expect((await db.catalogDao.getPokemon(1))?.name, 'bulbasaur');
    expect(await db.championsDao.getMeta(), isNull);
    expect(await db.championsDao.getPokemon(), isEmpty);
    expect(await db.championsDao.getLearnableMoves(), isEmpty);
    expect(await db.select(db.championsUsages).get(), isEmpty);
    await db.close();
  });

  test(
    'de v4 a v7 crea las tablas de equipos y conserva la caché de Champions',
    () async {
      final schema = await verifier.schemaAt(4);
      schema.rawDatabase.execute(
        'INSERT INTO champions_meta (key, data_version, generated_at, default_season, fetched_at) '
        "VALUES ('index', 'v1', 1762164000, 'Current', 1762164000)",
      );

      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 7);

      expect((await db.championsDao.getMeta())?.dataVersion, 'v1');
      expect(await db.teamDao.getMembers(), isEmpty);
      expect(await db.teamDao.getMoves(), isEmpty);
      await db.close();
    },
  );

  test('de v5 a v7 crea las tablas de partidas y logros vacías y conserva los equipos', () async {
    final schema = await verifier.schemaAt(5);
    schema.rawDatabase.execute(
      'INSERT INTO team (name, format, regulation, updated_at) '
      "VALUES ('Mío', 'Singles', 'm-a', 1762164000)",
    );

    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 7);

    expect(await db.teamDao.getTeam(1), isNotNull);
    expect(await db.select(db.triviaResults).get(), isEmpty);
    expect(await db.select(db.achievements).get(), isEmpty);
    await db.close();
  });

  for (final from in [5, 6]) {
    test(
      'de v$from a v7 los miembros guardados quedan sin apodo, género ni shiny',
      () async {
        final schema = await verifier.schemaAt(from);
        schema.rawDatabase
          ..execute(
            'INSERT INTO team (id, name, format, regulation, updated_at) '
            "VALUES (1, 'Equipo', 'Doubles', 'm-a', 1762164000)",
          )
          ..execute(
            'INSERT INTO team_member (team_id, slot, showdown_id, nature) '
            "VALUES (1, 1, 'garchomp', 'jolly')",
          );

        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, 7);

        final member = (await db.teamDao.getMembers()).single;
        expect(member.showdownId, 'garchomp');
        expect(member.nickname, '');
        expect(member.gender, '');
        expect(member.shiny, isFalse);
        await db.close();
      },
    );
  }

  group('una base «v6» de la rama del Team Builder (RD-38 antes de v7)', () {
    // El 28-nov hubo dos esquemas con el número 6: uno con la trivia y sin
    // apodo (el que genera schemaAt(6)) y otro con el apodo, el género y el
    // shiny de los miembros y sin las tablas de la trivia. Un teléfono con el
    // segundo no podía abrir la base: ADD COLUMN fallaba por duplicada.
    const addNickname =
        "ALTER TABLE team_member ADD COLUMN nickname TEXT NOT NULL DEFAULT ''";
    const addGender =
        "ALTER TABLE team_member ADD COLUMN gender TEXT NOT NULL DEFAULT ''";
    const addShiny =
        'ALTER TABLE team_member ADD COLUMN shiny INTEGER NOT NULL DEFAULT 0 '
        'CHECK (shiny IN (0, 1))';

    Future<AppDatabase> open(
      List<String> statements, {
      bool withoutTrivia = false,
    }) async {
      final schema = await verifier.schemaAt(6);
      final raw = schema.rawDatabase;
      if (withoutTrivia) {
        raw
          ..execute('DROP TABLE trivia_answer')
          ..execute('DROP TABLE trivia_result')
          ..execute('DROP TABLE achievement');
      }
      for (final statement in statements) {
        raw.execute(statement);
      }
      raw
        ..execute(
          'INSERT INTO team (id, name, format, regulation, updated_at) '
          "VALUES (1, 'Equipo', 'Doubles', 'm-a', 1762164000)",
        )
        ..execute(
          'INSERT INTO team_member (team_id, slot, showdown_id, nature) '
          "VALUES (1, 1, 'garchomp', 'jolly')",
        );
      return AppDatabase(schema.newConnection());
    }

    test('con apodo, género y shiny y sin trivia abre, crea las tablas de la '
        'trivia y conserva el equipo', () async {
      final db = await open([
        addNickname,
        addGender,
        addShiny,
      ], withoutTrivia: true);
      await verifier.migrateAndValidate(db, 7);

      final member = (await db.teamDao.getMembers()).single;
      expect(member.showdownId, 'garchomp');
      expect(member.shiny, isFalse);
      expect(await db.select(db.triviaResults).get(), isEmpty);
      expect(await db.select(db.achievements).get(), isEmpty);
      await db.close();
    });

    test('con solo una de las columnas nuevas añade las que faltan', () async {
      final db = await open([addNickname]);
      await verifier.migrateAndValidate(db, 7);

      final member = (await db.teamDao.getMembers()).single;
      expect(member.nickname, '');
      expect(member.gender, '');
      expect(member.shiny, isFalse);
      await db.close();
    });
  });
}
