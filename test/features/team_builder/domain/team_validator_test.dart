import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/domain/team_issue.dart';
import 'package:regi_dex/features/team_builder/domain/team_validator.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:regi_dex/features/team_builder/presentation/team_texts.dart';
import 'package:regi_dex/l10n/l10n.dart';

const _stats = ChampionsStats(
  hp: 183,
  attack: 150,
  defense: 115,
  spAttack: 100,
  spDefense: 105,
  speed: 122,
);

ChampionsPokemon _pokemon(
  String showdownId, {
  String? showdownName,
  List<String> abilities = const ['Sand Veil', 'Rough Skin'],
  String? hidden,
}) => ChampionsPokemon(
  showdownId: showdownId,
  name: showdownName ?? showdownId,
  showdownName: showdownName ?? showdownId,
  types: const ['Normal'],
  abilities: abilities,
  hiddenAbility: hidden,
  stats: _stats,
  spriteUrl: 'x',
);

final _pool = {
  for (final p in [
    _pokemon('garchomp', showdownName: 'Garchomp'),
    _pokemon('mimikyu', showdownName: 'Mimikyu', abilities: ['Disguise']),
    _pokemon(
      'raichu',
      showdownName: 'Raichu',
      abilities: ['Static'],
      hidden: 'Lightning Rod',
    ),
    _pokemon(
      'raichualola',
      showdownName: 'Raichu-Alola',
      abilities: ['Surge Surfer'],
    ),
    _pokemon('kommoo', showdownName: 'Kommo-o', abilities: ['Bulletproof']),
    for (var i = 1; i <= 8; i++)
      _pokemon('mon$i', showdownName: 'Mon$i', abilities: ['Pressure']),
  ])
    p.showdownId: p,
};

const _learnsets = {
  'garchomp': {
    'Earthquake',
    'Protect',
    'Rock Slide',
    'Double-Edge',
    'Dragon Claw',
  },
};

Set<String>? _learnset(String id) => _learnsets[id];

TeamMember _member(
  String id, {
  String ability = 'Pressure',
  String item = '',
  List<String> moves = const [],
  StatPoints points = StatPoints.zero,
}) => TeamMember(
  showdownId: id,
  ability: ability,
  item: item,
  moves: moves,
  points: points,
);

Team _team(List<TeamMember> members) => Team(
  name: 'Prueba',
  format: TeamFormat.doubles,
  regulationId: 'M-B',
  members: members,
);

final _es = lookupAppLocalizations(const Locale('es'));

void main() {
  const validator = TeamValidator(Regulation.standard);

  List<TeamIssue> validate(Team team) =>
      validator.validate(team, pokemon: _pool.get, learnset: _learnset);

  group('equipo válido', () {
    test('un equipo bien armado no tiene problemas', () {
      final issues = validate(
        _team([
          _member(
            'garchomp',
            ability: 'Rough Skin',
            item: 'Life Orb',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
            points: const StatPoints(hp: 2, attack: 32, speed: 32),
          ),
          _member('mimikyu', ability: 'Disguise', item: 'Focus Sash'),
        ]),
      );

      expect(issues, isEmpty);
    });

    test(
      'un equipo vacío y un miembro sin configurar solo piden habilidad',
      () {
        expect(validate(_team(const [])), isEmpty);
        final issues = validate(_team([_member('garchomp', ability: '')]));
        expect(issues.single, isA<MissingAbility>());
      },
    );
  });

  group('miembros (máximo 6)', () {
    test('6 miembros es el límite permitido', () {
      final members = [for (var i = 1; i <= 6; i++) _member('mon$i')];
      expect(validate(_team(members)), isEmpty);
    });

    test('7 miembros incumple el máximo', () {
      final members = [for (var i = 1; i <= 7; i++) _member('mon$i')];

      final issues = validate(_team(members));

      expect(issues, hasLength(1));
      final issue = issues.single as TooManyMembers;
      expect(issue.count, 7);
      expect(issue.max, 6);
      expect(
        teamIssueMessage(issue, _es),
        'El equipo tiene 7 Pokémon y el máximo es 6.',
      );
    });
  });

  group('puntos de estadística (0 a 32 y 66 en total)', () {
    test('0 y 32 en una estadística son válidos', () {
      final issues = validate(
        _team([
          _member('mon1', points: const StatPoints(attack: 32, speed: 32)),
          _member('mon2', points: StatPoints.zero),
        ]),
      );
      expect(issues, isEmpty);
    });

    test('33 SP en una estadística se rechaza con mensaje claro (PA-20)', () {
      final issues = validate(
        _team([_member('mon1', points: const StatPoints(attack: 33))]),
      );

      expect(issues, hasLength(1));
      final issue = issues.single as StatPointsOutOfRange;
      expect(issue.stat, BattleStat.attack);
      expect(issue.value, 33);
      expect(issue.max, 32);
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 1 (Mon1): 33 SP en Ataque: cada estadística admite de 0 a 32.',
      );
    });

    test('un SP negativo se rechaza', () {
      final issues = validate(
        _team([_member('mon1', points: const StatPoints(speed: -1))]),
      );
      expect(issues.single, isA<StatPointsOutOfRange>());
    });

    test('66 SP en total es válido', () {
      final issues = validate(
        _team([
          _member(
            'mon1',
            points: const StatPoints(hp: 32, attack: 32, speed: 2),
          ),
        ]),
      );
      expect(issues, isEmpty);
    });

    test('67 SP en total se rechaza con mensaje claro (PA-20)', () {
      final issues = validate(
        _team([
          _member(
            'mon1',
            points: const StatPoints(hp: 32, attack: 32, speed: 3),
          ),
        ]),
      );

      expect(issues, hasLength(1));
      final issue = issues.single as StatPointsTotalExceeded;
      expect(issue.total, 67);
      expect(issue.max, 66);
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 1 (Mon1): Reparte 67 SP y el máximo en total es 66.',
      );
    });

    test(
      '33 en una estadística y más de 66 a la vez dan los dos problemas',
      () {
        final issues = validate(
          _team([
            _member(
              'mon1',
              points: const StatPoints(hp: 33, attack: 33, speed: 1),
            ),
          ]),
        );

        expect(issues.whereType<StatPointsOutOfRange>(), hasLength(2));
        expect(issues.whereType<StatPointsTotalExceeded>(), hasLength(1));
      },
    );
  });

  group('movimientos (máximo 4)', () {
    test('4 movimientos es el límite permitido', () {
      final issues = validate(
        _team([
          _member(
            'garchomp',
            ability: 'Rough Skin',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
          ),
        ]),
      );
      expect(issues, isEmpty);
    });

    test('5 movimientos incumple el máximo', () {
      final issues = validate(
        _team([
          _member(
            'garchomp',
            ability: 'Rough Skin',
            moves: [
              'Earthquake',
              'Protect',
              'Rock Slide',
              'Dragon Claw',
              'Double-Edge',
            ],
          ),
        ]),
      );

      final issue = issues.single as TooManyMoves;
      expect(issue.count, 5);
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 1 (Garchomp): Lleva 5 movimientos y el máximo es 4.',
      );
    });

    test('un movimiento repetido se señala una sola vez', () {
      final issues = validate(
        _team([
          _member(
            'garchomp',
            ability: 'Rough Skin',
            moves: ['Protect', 'protect', 'Protect'],
          ),
        ]),
      );

      expect(issues, hasLength(1));
      expect(
        teamIssueMessage(issues.single, _es),
        'Miembro 1 (Garchomp): El movimiento «Protect» está repetido.',
      );
    });

    test('dos movimientos escritos exactamente igual también se detectan', () {
      final issues = validate(
        _team([
          _member(
            'garchomp',
            ability: 'Rough Skin',
            moves: ['Protect', 'Protect'],
          ),
        ]),
      );

      expect(issues.single, isA<DuplicateMove>());
    });

    test('un movimiento que el Pokémon no aprende se rechaza', () {
      final issues = validate(
        _team([
          _member('garchomp', ability: 'Rough Skin', moves: ['Surf']),
        ]),
      );

      expect(
        teamIssueMessage(issues.single, _es),
        'Miembro 1 (Garchomp): «Surf» no lo aprende este Pokémon en Champions.',
      );
    });

    test('compara los movimientos sin distinguir mayúsculas ni guiones', () {
      final issues = validate(
        _team([
          _member('garchomp', ability: 'Rough Skin', moves: ['double edge']),
        ]),
      );
      expect(issues, isEmpty);
    });

    test('sin aprendizaje conocido no se comprueba si lo aprende', () {
      final issues = validator.validate(
        _team([
          _member('garchomp', ability: 'Rough Skin', moves: ['Surf']),
        ]),
        pokemon: _pool.get,
      );
      expect(issues, isEmpty);
    });
  });

  group('habilidad', () {
    test('acepta una habilidad normal o la oculta', () {
      expect(validate(_team([_member('raichu', ability: 'Static')])), isEmpty);
      expect(
        validate(_team([_member('raichu', ability: 'lightning rod')])),
        isEmpty,
      );
    });

    test('rechaza una habilidad que el Pokémon no tiene', () {
      final issues = validate(
        _team([_member('garchomp', ability: 'Intimidate')]),
      );

      final issue = issues.single as InvalidAbility;
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 1 (Garchomp): «Intimidate» no es una habilidad válida para este Pokémon.',
      );
    });

    test('pide la habilidad si falta', () {
      final issues = validate(_team([_member('garchomp', ability: '  ')]));
      expect(
        teamIssueMessage(issues.single, _es),
        'Miembro 1 (Garchomp): Falta elegir la habilidad.',
      );
    });
  });

  group('plantel', () {
    test('un Pokémon que no está en el plantel se señala', () {
      final issues = validate(_team([_member('missingno')]));

      expect(
        teamIssueMessage(issues.single, _es),
        'Miembro 1 (missingno): No está en el plantel de la regulación.',
      );
    });
  });

  group('cláusula de especie', () {
    test('no permite dos miembros de la misma especie', () {
      final issues = validate(
        _team([_member('mon1'), _member('mon2'), _member('mon1')]),
      );

      // Mon1 repetido no es la misma especie que Mon2: solo el tercero choca.
      final issue = issues.single as DuplicateSpecies;
      expect(issue.slot, 3);
      expect(issue.firstSlot, 1);
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 3 (Mon1): Cláusula de especie: ya hay uno en el miembro 1.',
      );
    });

    test('una forma regional cuenta como la misma especie', () {
      final issues = validate(
        _team([
          _member('raichu', ability: 'Static'),
          _member('raichualola', ability: 'Surge Surfer'),
        ]),
      );

      final issue = issues.single as DuplicateSpecies;
      expect(issue.slot, 2);
    });

    test('especies distintas con guion en el nombre no chocan', () {
      final issues = validate(
        _team([
          _member('kommoo', ability: 'Bulletproof'),
          _member('mimikyu', ability: 'Disguise'),
        ]),
      );
      expect(issues, isEmpty);
    });

    test('si la regulación no la exige, se permite repetir', () {
      const relaxed = Regulation(
        id: 'libre',
        level: 50,
        teamSize: 6,
        moveSlots: 4,
        maxPointsPerStat: 32,
        maxPointsTotal: 66,
        clauses: {},
        bringSingles: 3,
        bringDoubles: 4,
      );

      final issues = const TeamValidator(relaxed).validate(
        _team([
          _member('mon1', item: 'Leftovers'),
          _member('mon1', item: 'Leftovers'),
        ]),
        pokemon: _pool.get,
      );
      expect(issues, isEmpty);
    });
  });

  group('cláusula de objeto', () {
    test('no permite el mismo objeto en dos miembros', () {
      final issues = validate(
        _team([
          _member('mon1', item: 'Life Orb'),
          _member('mon2', item: 'life-orb'),
        ]),
      );

      final issue = issues.single as DuplicateItem;
      expect(issue.slot, 2);
      expect(issue.firstSlot, 1);
      expect(
        teamIssueMessage(issue, _es),
        'Miembro 2 (Mon2): Cláusula de objeto: «life-orb» ya lo lleva el miembro 1.',
      );
    });

    test('varios miembros sin objeto no cuentan como repetidos', () {
      final issues = validate(_team([_member('mon1'), _member('mon2')]));
      expect(issues, isEmpty);
    });
  });

  test('los problemas salen en el orden de los miembros', () {
    final issues = validate(
      _team([
        _member('mon1', points: const StatPoints(attack: 40)),
        _member('missingno'),
        _member('mon3', points: const StatPoints(hp: 32, attack: 32, speed: 5)),
      ]),
    );

    expect(issues.map((i) => i.slot), [1, 2, 3]);
  });
}

extension on Map<String, ChampionsPokemon> {
  ChampionsPokemon? get(String id) => this[id];
}
