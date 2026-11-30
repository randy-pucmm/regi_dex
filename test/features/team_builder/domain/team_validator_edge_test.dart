// Casos límite del validador de equipos (RD-41): topes de SP por estadística,
// reglas con otras cifras, miembros desconocidos, movimientos en blanco y
// cláusulas con varios miembros.
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/domain/team_issue.dart';
import 'package:regi_dex/features/team_builder/domain/team_validator.dart';

const _stats = ChampionsStats(
  hp: 183,
  attack: 150,
  defense: 115,
  spAttack: 100,
  spDefense: 105,
  speed: 122,
);

ChampionsPokemon _pokemon(
  String id, {
  List<String> abilities = const ['Pressure'],
}) => ChampionsPokemon(
  showdownId: id,
  name: id,
  showdownName: id,
  types: const ['Normal'],
  abilities: abilities,
  stats: _stats,
  spriteUrl: 'x',
);

final _pool = {
  for (final id in ['garchomp', 'mon1', 'mon2', 'mon3', 'mon4'])
    id: _pokemon(id),
};

TeamMember _member(
  String id, {
  String item = '',
  List<String> moves = const [],
  StatPoints points = StatPoints.zero,
}) => TeamMember(
  showdownId: id,
  ability: 'Pressure',
  item: item,
  moves: moves,
  points: points,
);

Team _team(List<TeamMember> members) => Team(
  name: 'Prueba',
  format: TeamFormat.singles,
  regulationId: 'M-B',
  members: members,
);

Regulation _regulation({
  int teamSize = 6,
  int moveSlots = 4,
  int perStat = 32,
  int total = 66,
  Set<RegulationClause> clauses = const {},
}) => Regulation(
  id: 'prueba',
  level: 50,
  teamSize: teamSize,
  moveSlots: moveSlots,
  maxPointsPerStat: perStat,
  maxPointsTotal: total,
  clauses: clauses,
  bringSingles: 3,
  bringDoubles: 4,
);

void main() {
  const validator = TeamValidator(Regulation.standard);

  List<TeamIssue> validate(
    Team team, {
    TeamValidator? using,
    LearnsetLookup? learnset,
  }) => (using ?? validator).validate(
    team,
    pokemon: (id) => _pool[id],
    learnset: learnset,
  );

  group('SP por estadística', () {
    for (final stat in BattleStat.values) {
      test('${stat.name}: 32 es válido; 33 y -1 son un solo problema', () {
        expect(
          validate(
            _team([
              _member('mon1', points: StatPoints.zero.withValue(stat, 32)),
            ]),
          ),
          isEmpty,
        );

        for (final value in [33, -1]) {
          final issues = validate(
            _team([
              _member('mon1', points: StatPoints.zero.withValue(stat, value)),
            ]),
          );
          final issue = issues.single as StatPointsOutOfRange;
          expect(issue.stat, stat, reason: '$value');
          expect(issue.value, value);
          expect(issue.max, 32);
        }
      });
    }

    test('66 repartidos en las seis estadísticas es válido', () {
      const points = StatPoints(
        hp: 11,
        attack: 11,
        defense: 11,
        spAttack: 11,
        spDefense: 11,
        speed: 11,
      );

      expect(validate(_team([_member('mon1', points: points)])), isEmpty);
    });

    test('un SP negativo que deja el total en 66 solo señala el rango', () {
      final issues = validate(
        _team([
          _member(
            'mon1',
            points: const StatPoints(
              hp: 32,
              attack: 32,
              defense: 32,
              speed: -30,
            ),
          ),
        ]),
      );

      expect(issues.single, isA<StatPointsOutOfRange>());
    });

    test('cada miembro lleva su propia cuenta de 66', () {
      const points = StatPoints(hp: 32, attack: 32, speed: 2);

      expect(
        validate(
          _team([
            _member('mon1', points: points),
            _member('mon2', points: points),
          ]),
        ),
        isEmpty,
      );
    });

    test('con otras cifras manda la regulación', () {
      final strict = TeamValidator(_regulation(perStat: 10, total: 25));

      final issues = validate(
        _team([
          _member('mon1', points: const StatPoints(hp: 11)),
          _member(
            'mon2',
            points: const StatPoints(hp: 10, attack: 10, defense: 10),
          ),
        ]),
        using: strict,
      );

      final range = issues.whereType<StatPointsOutOfRange>().single;
      expect((range.slot, range.value, range.max), (1, 11, 10));
      final total = issues.whereType<StatPointsTotalExceeded>().single;
      expect((total.slot, total.total, total.max), (2, 30, 25));
    });
  });

  group('tamaños de la regulación', () {
    test('un equipo y unos movimientos más grandes que el máximo', () {
      final small = TeamValidator(_regulation(teamSize: 2, moveSlots: 2));

      final issues = validate(
        _team([
          _member('mon1', moves: ['A', 'B', 'C']),
          _member('mon2'),
          _member('mon3'),
        ]),
        using: small,
      );

      final members = issues.whereType<TooManyMembers>().single;
      expect((members.count, members.max), (3, 2));
      final moves = issues.whereType<TooManyMoves>().single;
      expect((moves.slot, moves.count, moves.max), (1, 3, 2));
    });

    test('los movimientos en blanco no cuentan para el máximo', () {
      final issues = validate(
        _team([
          _member('mon1', moves: ['A', 'B', 'C', 'D', '', '   ']),
        ]),
      );

      expect(issues, isEmpty);
    });
  });

  group('miembros que no están en el plantel', () {
    test('siguen revisándose sus movimientos y sus SP, en ese orden', () {
      final issues = validate(
        _team([
          _member(
            'fantasma',
            moves: ['A', 'B', 'C', 'D', 'E'],
            points: const StatPoints(attack: 40),
          ),
        ]),
      );

      expect(issues.map((i) => i.runtimeType), [
        UnknownPokemon,
        TooManyMoves,
        StatPointsOutOfRange,
      ]);
      expect(issues.every((i) => i.slot == 1), isTrue);
      expect(issues.last.subject, 'fantasma');
    });

    test('la cláusula de especie no los junta', () {
      final strict = TeamValidator(
        _regulation(clauses: {RegulationClause.species}),
      );

      final issues = validate(
        _team([_member('fantasma'), _member('fantasma')]),
        using: strict,
      );

      expect(issues.whereType<UnknownPokemon>(), hasLength(2));
      expect(issues.whereType<DuplicateSpecies>(), isEmpty);
    });
  });

  group('cláusula de objeto', () {
    final strict = TeamValidator(_regulation(clauses: {RegulationClause.item}));

    test('con tres miembros, el segundo y el tercero apuntan al primero', () {
      final issues = validate(
        _team([
          _member('mon1', item: 'Life Orb'),
          _member('mon2', item: 'life orb'),
          _member('mon3', item: 'LIFE-ORB'),
        ]),
        using: strict,
      );

      final duplicates = issues.whereType<DuplicateItem>().toList();
      expect(duplicates.map((i) => (i.slot, i.firstSlot)), [(2, 1), (3, 1)]);
    });

    test('un objeto de solo espacios no cuenta', () {
      final issues = validate(
        _team([_member('mon1', item: '  '), _member('mon2', item: ' ')]),
        using: strict,
      );

      expect(issues, isEmpty);
    });

    test('objetos distintos no chocan', () {
      final issues = validate(
        _team([
          _member('mon1', item: 'Life Orb'),
          _member('mon2', item: 'Focus Sash'),
        ]),
        using: strict,
      );

      expect(issues, isEmpty);
    });
  });

  group('aprendizaje', () {
    test('con un conjunto vacío, cualquier movimiento se rechaza', () {
      final issues = validate(
        _team([
          _member('garchomp', moves: ['Protect', 'Earthquake']),
        ]),
        learnset: (_) => const <String>{},
      );

      expect(issues.whereType<MoveNotLearnable>(), hasLength(2));
    });

    test(
      'sin movimientos no hay nada que rechazar, aunque no aprenda ninguno',
      () {
        final issues = validate(
          _team([_member('garchomp')]),
          learnset: (_) => const <String>{},
        );

        expect(issues, isEmpty);
      },
    );

    test('si no se conoce el aprendizaje de ese Pokémon, no se comprueba', () {
      final issues = validate(
        _team([
          _member('garchomp', moves: ['Protect']),
        ]),
        learnset: (_) => null,
      );

      expect(issues, isEmpty);
    });
  });
}
