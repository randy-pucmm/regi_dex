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
}
