import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/features/team_builder/data/team_repository_impl.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../core/sync/fake_time.dart';

const _garchomp = TeamMember(
  showdownId: 'garchomp',
  ability: 'Rough Skin',
  item: 'Life Orb',
  nature: Nature.jolly,
  points: StatPoints(hp: 2, attack: 32, speed: 32),
  moves: ['Protect', 'Earthquake', 'Rock Slide'],
);

const _mimikyu = TeamMember(showdownId: 'mimikyu', ability: 'Disguise');

Team _team(String name, {List<TeamMember> members = const [_garchomp]}) => Team(
  name: name,
  format: TeamFormat.doubles,
  regulationId: 'M-B',
  members: members,
);

void main() {
  late AppDatabase db;
  late TeamRepositoryImpl repository;
  late FakeTime time;

  setUp(() {
    db = createTestDatabase();
    repository = TeamRepositoryImpl(db);
    time = FakeTime();
  });
  tearDown(() => db.close());

  test('guardar y leer devuelve el mismo equipo', () async {
    final id = await time.run(
      () => repository.save(_team('Mi equipo', members: [_garchomp, _mimikyu])),
    );

    final loaded = await repository.getTeam(id);

    expect(loaded?.id, id);
    expect(loaded?.name, 'Mi equipo');
    expect(loaded?.format, TeamFormat.doubles);
    expect(loaded?.regulationId, 'M-B');
    expect(loaded?.members, [_garchomp, _mimikyu]);
    expect(loaded?.updatedAt?.isAtSameMomentAs(time.now), isTrue);
  });

  test('apodo, género y shiny se guardan y se leen', () async {
    const rocky = TeamMember(
      showdownId: 'garchomp',
      nickname: 'Rocky',
      gender: MemberGender.female,
      shiny: true,
    );
    final id = await repository.save(
      _team('Datos', members: [rocky, _mimikyu]),
    );

    final loaded = await repository.getTeam(id);

    expect(loaded?.members.first, rocky);
    expect(loaded?.members.first.nickname, 'Rocky');
    expect(loaded?.members.first.gender, MemberGender.female);
    expect(loaded?.members.first.shiny, isTrue);
    expect(loaded?.members.last.gender, isNull);
    expect(loaded?.members.last.nickname, isEmpty);
  });

  test('el orden de miembros y de movimientos se conserva', () async {
    const first = TeamMember(showdownId: 'a', moves: ['Z', 'A', 'M', 'B']);
    final id = await repository.save(
      _team('Orden', members: [_mimikyu, first, _garchomp]),
    );

    final loaded = await repository.getTeam(id);

    expect(loaded?.members.map((m) => m.showdownId), [
      'mimikyu',
      'a',
      'garchomp',
    ]);
    expect(loaded?.members[1].moves, ['Z', 'A', 'M', 'B']);
  });

  test('guardar con id actualiza y reemplaza miembros y movimientos', () async {
    final id = await repository.save(
      _team('Antes', members: [_garchomp, _mimikyu]),
    );

    await repository.save(
      Team(
        id: id,
        name: 'Después',
        format: TeamFormat.singles,
        regulationId: 'M-B',
        members: [
          _mimikyu.copyWith(moves: ['Shadow Claw']),
        ],
      ),
    );

    final loaded = await repository.getTeam(id);
    expect(loaded?.name, 'Después');
    expect(loaded?.format, TeamFormat.singles);
    expect(loaded?.members, hasLength(1));
    expect(loaded?.members.single.moves, ['Shadow Claw']);
    expect(await rowCount(db, 'team'), 1);
    expect(await rowCount(db, 'team_member'), 1);
    expect(await rowCount(db, 'team_member_move'), 1);
  });

  test('un equipo sin miembros se guarda', () async {
    final id = await repository.save(_team('Vacío', members: const []));

    expect((await repository.getTeam(id))?.members, isEmpty);
  });

  test('getTeam de un id que no existe devuelve null', () async {
    expect(await repository.getTeam(99), isNull);
  });

  test('duplicar crea otro equipo igual con «(copia)» en el nombre', () async {
    final id = await repository.save(_team('Original'));

    final copyId = await repository.duplicate(id);

    expect(copyId, isNot(id));
    final copy = await repository.getTeam(copyId!);
    expect(copy?.name, 'Original (copia)');
    expect(copy?.members, [_garchomp]);
    expect((await repository.getTeam(id))?.name, 'Original');
  });

  test('duplicar un equipo inexistente devuelve null', () async {
    expect(await repository.duplicate(7), isNull);
  });

  test('borrar quita el equipo, sus miembros y sus movimientos y no toca los demás', () async {
    final keep = await repository.save(_team('Se queda'));
    final gone = await repository.save(_team('Se va'));

    await repository.delete(gone);

    expect(await repository.getTeam(gone), isNull);
    expect(await repository.getTeam(keep), isNotNull);
    expect(await rowCount(db, 'team'), 1);
    expect(await rowCount(db, 'team_member'), 1);
    expect(await rowCount(db, 'team_member_move'), 3);
  });

  group('watchTeams', () {
    test('emite el más reciente primero', () async {
      await time.run(() => repository.save(_team('Viejo')));
      time.advance(const Duration(hours: 1));
      await time.run(() => repository.save(_team('Nuevo')));

      final teams = await repository.watchTeams().first;

      expect(teams.map((t) => t.name), ['Nuevo', 'Viejo']);
    });

    test('se actualiza al guardar, duplicar y borrar', () async {
      final seen = <List<String>>[];
      final subscription = repository.watchTeams().listen(
        (teams) => seen.add([for (final t in teams) t.name]),
      );
      await Future<void>.delayed(Duration.zero);

      final id = await time.run(() => repository.save(_team('Uno')));
      await Future<void>.delayed(Duration.zero);
      time.advance(const Duration(minutes: 1));
      await time.run(() => repository.duplicate(id));
      await Future<void>.delayed(Duration.zero);
      await repository.delete(id);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(seen.first, isEmpty);
      expect(seen, anyElement(equals(['Uno'])));
      expect(seen, anyElement(equals(['Uno (copia)', 'Uno'])));
      expect(seen.last, ['Uno (copia)']);
    });

    test('cada equipo trae solo sus miembros', () async {
      await repository.save(_team('A', members: [_garchomp]));
      await repository.save(_team('B', members: [_mimikyu, _mimikyu]));

      final teams = await repository.watchTeams().first;

      final byName = {for (final t in teams) t.name: t};
      expect(byName['A']?.members, [_garchomp]);
      expect(byName['B']?.members, hasLength(2));
    });
  });

  test('la sincronización de Champions no toca los equipos', () async {
    final id = await repository.save(_team('Mío'));

    await db.championsDao.replaceIndex(
      meta: ChampionsMetaCompanion.insert(
        key: 'index',
        dataVersion: 'v1',
        generatedAt: DateTime(2026, 11, 27),
        defaultSeason: 'Current',
        fetchedAt: DateTime(2026, 11, 27),
      ),
      pokemon: const [],
      moves: const [],
    );

    expect((await repository.getTeam(id))?.members, [_garchomp]);
  });
}
