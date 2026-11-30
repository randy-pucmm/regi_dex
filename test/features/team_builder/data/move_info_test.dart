import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon_move.dart';
import 'package:regi_dex/features/team_builder/data/champions_local_source.dart';

import '../../../core/database/database_test_helpers.dart';

import 'package:flutter/widgets.dart' show Locale;
import 'package:regi_dex/features/pokemon/presentation/move_info_dialog.dart';
import 'package:regi_dex/l10n/l10n.dart';

final _es = lookupAppLocalizations(const Locale('es'));

void main() {
  late AppDatabase db;
  late ChampionsLocalSource local;

  setUp(() {
    db = createTestDatabase();
    local = ChampionsLocalSource(db);
  });
  tearDown(() => db.close());

  Future<void> seed() => db.referenceDao.upsertReferenceData(
    types: [
      TypesCompanion.insert(
        id: const Value(10),
        name: 'fire',
        nameEs: const Value('Fuego'),
      ),
      TypesCompanion.insert(id: const Value(11), name: 'water'),
    ],
    moves: [
      MovesCompanion.insert(
        id: const Value(1),
        name: 'flame-charge',
        typeId: const Value(10),
        power: const Value(50),
        accuracy: const Value(100),
        pp: const Value(20),
        damageClassId: const Value(2),
      ),
      MovesCompanion.insert(
        id: const Value(2),
        name: 'double-edge',
        typeId: const Value(11),
        damageClassId: const Value(3),
      ),
      MovesCompanion.insert(id: const Value(3), name: 'mystery'),
    ],
  );

  test('sin referencia descargada no hay datos', () async {
    final index = await local.moveInfos();

    expect(index.of('Flame Charge'), isNull);
  });

  test(
    'busca por el nombre de Champions aunque difiera en guiones y mayúsculas',
    () async {
      await seed();

      final index = await local.moveInfos();

      final info = index.of('Flame Charge')!;
      expect(info.typeKey, 'fire');
      expect(info.typeLabel, 'Fuego');
      expect(info.category, MoveCategory.physical);
      expect(info.power, 50);
      expect(info.accuracy, 100);
      expect(info.pp, 20);
      expect(moveSummary(info, _es), 'Físico · Pot. 50 · Prec. 100');
      expect(index.of('flame-charge')?.pp, 20);
      expect(index.of('DOUBLE EDGE')?.typeKey, 'water');
    },
  );

  test(
    'sin nombre en español usa el de PokéAPI y no inventa los datos que faltan',
    () async {
      await seed();

      final index = await local.moveInfos();

      final edge = index.of('Double-Edge')!;
      expect(edge.typeLabel, 'water');
      expect(edge.category, MoveCategory.special);
      expect(edge.pp, isNull);
      expect(moveSummary(edge, _es), 'Especial');
      final mystery = index.of('Mystery')!;
      expect(mystery.typeKey, isNull);
      expect(moveSummary(mystery, _es), isEmpty);
    },
  );

  test('un movimiento que PokéAPI no tiene devuelve null', () async {
    await seed();

    expect((await local.moveInfos()).of('Nada de nada'), isNull);
  });
}
