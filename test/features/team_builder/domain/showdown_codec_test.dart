import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/champions_pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/showdown_codec.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';

const _stats = ChampionsStats(
  hp: 100,
  attack: 100,
  defense: 100,
  spAttack: 100,
  spDefense: 100,
  speed: 100,
);

ChampionsPokemon _p(String id, String showdownName, {String? name}) =>
    ChampionsPokemon(
      showdownId: id,
      name: name ?? showdownName,
      showdownName: showdownName,
      types: const ['Normal'],
      abilities: const ['Pressure'],
      stats: _stats,
      spriteUrl: 'x',
    );

final _pool = [
  _p('garchomp', 'Garchomp'),
  _p('raichualola', 'Raichu-Alola', name: 'Raichu'),
  _p('mimikyu', 'Mimikyu'),
  _p('kommoo', 'Kommo-o'),
  _p('mrmime', 'Mr. Mime'),
  _p('toxtricitylowkey', 'Toxtricity-Low-Key'),
];

String _nameOf(String id) =>
    _pool.firstWhere((p) => p.showdownId == id).showdownName;

const _codec = ShowdownCodec();

ShowdownImport _decode(String text) => _codec.decode(
  text,
  pool: _pool,
  regulationId: 'M-B',
  defaultFormat: TeamFormat.singles,
);

void main() {
  const garchomp = TeamMember(
    showdownId: 'garchomp',
    ability: 'Rough Skin',
    item: 'Life Orb',
    nature: Nature.jolly,
    points: StatPoints(hp: 2, attack: 32, speed: 32),
    moves: ['Protect', 'Earthquake', 'Rock Slide', 'Dragon Claw'],
  );

  group('exportar', () {
    test('escribe el equipo con el formato de Showdown', () {
      const team = Team(
        name: 'Mi equipo',
        format: TeamFormat.doubles,
        regulationId: 'M-B',
        members: [
          garchomp,
          TeamMember(showdownId: 'raichualola', ability: 'Surge Surfer'),
        ],
      );

      expect(
        _codec.encode(team, nameOf: _nameOf),
        '=== [Doubles] Mi equipo ===\n'
        '\n'
        'Garchomp @ Life Orb\n'
        'Ability: Rough Skin\n'
        'Level: 50\n'
        'EVs: 2 HP / 32 Atk / 32 Spe\n'
        'Jolly Nature\n'
        '- Protect\n'
        '- Earthquake\n'
        '- Rock Slide\n'
        '- Dragon Claw\n'
        '\n'
        'Raichu-Alola\n'
        'Ability: Surge Surfer\n'
        'Level: 50\n'
        'Hardy Nature\n',
      );
    });

    test('sin objeto, sin SP ni movimientos omite esas líneas', () {
      const team = Team(
        name: 'x',
        format: TeamFormat.singles,
        regulationId: 'M-B',
        members: [TeamMember(showdownId: 'mimikyu')],
      );

      expect(
        _codec.encode(team, nameOf: _nameOf),
        '=== [Singles] x ===\n\nMimikyu\nLevel: 50\nHardy Nature\n',
      );
    });
  });

  group('ida y vuelta: exportar e importar da el mismo equipo', () {
    void roundTrip(Team team) {
      final text = _codec.encode(team, nameOf: _nameOf);

      final result = _decode(text);

      expect(result.warnings, isEmpty, reason: text);
      expect(result.team, team, reason: text);
    }

    test('un equipo completo', () {
      roundTrip(
        const Team(
          name: 'Mi equipo',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: [
            garchomp,
            TeamMember(
              showdownId: 'raichualola',
              ability: 'Surge Surfer',
              item: 'Light Ball',
              nature: Nature.timid,
              points: StatPoints(spAttack: 32, speed: 32, hp: 2),
              moves: ['Thunderbolt', 'Protect'],
            ),
          ],
        ),
      );
    });

    test('en Singles', () {
      roundTrip(
        const Team(
          name: 'Solo uno',
          format: TeamFormat.singles,
          regulationId: 'M-B',
          members: [garchomp],
        ),
      );
    });

    test('con nombres de especie con guion, punto o varios guiones', () {
      roundTrip(
        const Team(
          name: 'Formas',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: [
            TeamMember(showdownId: 'kommoo', ability: 'Bulletproof'),
            TeamMember(showdownId: 'mrmime', ability: 'Filter'),
            TeamMember(showdownId: 'toxtricitylowkey', ability: 'Punk Rock'),
          ],
        ),
      );
    });

    test(
      'con miembros sin objeto, sin habilidad, sin SP y sin movimientos',
      () {
        roundTrip(
          const Team(
            name: 'Vacíos',
            format: TeamFormat.doubles,
            regulationId: 'M-B',
            members: [
              TeamMember(showdownId: 'mimikyu'),
              TeamMember(showdownId: 'garchomp', item: 'Focus Sash'),
            ],
          ),
        );
      },
    );

    test('con menos de cuatro movimientos y objeto con espacios y guiones', () {
      roundTrip(
        const Team(
          name: 'Pocos',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: [
            TeamMember(
              showdownId: 'garchomp',
              ability: 'Sand Veil',
              item: "King's Rock",
              moves: ['Double-Edge'],
            ),
          ],
        ),
      );
    });

    test(
      'con un nombre de equipo con acentos, símbolos e igual y corchetes',
      () {
        roundTrip(
          const Team(
            name: 'Ñandú ★ [prueba] = 1',
            format: TeamFormat.doubles,
            regulationId: 'M-B',
            members: [garchomp],
          ),
        );
      },
    );

    test('con las 25 naturalezas', () {
      for (final nature in Nature.values) {
        roundTrip(
          Team(
            name: 'N',
            format: TeamFormat.doubles,
            regulationId: 'M-B',
            members: [TeamMember(showdownId: 'garchomp', nature: nature)],
          ),
        );
      }
    });

    test('con los SP en cada estadística y en los límites', () {
      roundTrip(
        const Team(
          name: 'SP',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: [
            TeamMember(
              showdownId: 'garchomp',
              points: StatPoints(
                hp: 32,
                attack: 32,
                defense: 1,
                spAttack: 0,
                spDefense: 0,
                speed: 1,
              ),
            ),
            TeamMember(
              showdownId: 'mimikyu',
              points: StatPoints(spDefense: 32, spAttack: 32, defense: 2),
            ),
          ],
        ),
      );
    });

    test('con seis miembros', () {
      roundTrip(
        Team(
          name: 'Seis',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: [
            for (final id in [
              'garchomp',
              'raichualola',
              'mimikyu',
              'kommoo',
              'mrmime',
              'toxtricitylowkey',
            ])
              TeamMember(showdownId: id, ability: 'Pressure', item: 'Item $id'),
          ],
        ),
      );
    });

    test('un equipo sin miembros', () {
      roundTrip(
        const Team(
          name: 'Vacío',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
        ),
      );
    });

    test('exportar dos veces el mismo equipo da el mismo texto', () {
      const team = Team(
        name: 'Dos',
        format: TeamFormat.doubles,
        regulationId: 'M-B',
        members: [garchomp],
      );
      final once = _codec.encode(team, nameOf: _nameOf);
      final again = _codec.encode(_decode(once).team, nameOf: _nameOf);

      expect(again, once);
    });
  });

  group('apodo, género y shiny', () {
    test('se exportan en la primera línea y en «Shiny: Yes»', () {
      const team = Team(
        name: 'x',
        format: TeamFormat.singles,
        regulationId: 'M-B',
        members: [
          TeamMember(
            showdownId: 'garchomp',
            nickname: 'Rocky',
            gender: MemberGender.female,
            shiny: true,
            item: 'Life Orb',
          ),
        ],
      );

      expect(
        _codec.encode(team, nameOf: _nameOf),
        '=== [Singles] x ===\n\n'
        'Rocky (Garchomp) (F) @ Life Orb\n'
        'Level: 50\n'
        'Shiny: Yes\n'
        'Hardy Nature\n',
      );
    });

    test('ida y vuelta con apodo, género y shiny', () {
      const team = Team(
        name: 'x',
        format: TeamFormat.doubles,
        regulationId: 'M-B',
        members: [
          TeamMember(
            showdownId: 'raichualola',
            nickname: 'Rai',
            gender: MemberGender.male,
            shiny: true,
          ),
          TeamMember(showdownId: 'mimikyu', gender: MemberGender.female),
          TeamMember(showdownId: 'mrmime', nickname: 'Mimo', item: 'Leftovers'),
        ],
      );

      final result = _decode(_codec.encode(team, nameOf: _nameOf));

      expect(result.warnings, isEmpty);
      expect(result.team, team);
    });
  });

  group('importar texto de Showdown ajeno', () {
    test('sin cabecera usa el formato y el nombre por defecto', () {
      final result = _decode('Garchomp @ Life Orb\nAbility: Rough Skin\n');

      expect(result.team.name, 'Equipo importado');
      expect(result.team.format, TeamFormat.singles);
      expect(result.team.regulationId, 'M-B');
      expect(result.team.members.single.item, 'Life Orb');
      expect(result.warnings, isEmpty);
    });

    test('acepta finales de línea de Windows y líneas en blanco de más', () {
      final result = _decode(
        '=== [Singles] A ===\r\n\r\n\r\nGarchomp\r\nAbility: Rough Skin\r\n\r\n\r\n\r\nMimikyu\r\n',
      );

      expect(result.team.members.map((m) => m.showdownId), [
        'garchomp',
        'mimikyu',
      ]);
      expect(result.team.name, 'A');
    });

    test('acepta la cabecera pegada al primer miembro', () {
      final result = _decode(
        '=== [Doubles] Pegado ===\nGarchomp\nJolly Nature',
      );

      expect(result.team.name, 'Pegado');
      expect(result.team.format, TeamFormat.doubles);
      expect(result.team.members.single.nature, Nature.jolly);
    });

    test('lee apodo, especie y género', () {
      final result = _decode(
        'Rocky (Garchomp) (M) @ Leftovers\nAbility: Rough Skin\n',
      );

      final member = result.team.members.single;
      expect(member.showdownId, 'garchomp');
      expect(member.item, 'Leftovers');
      expect(member.nickname, 'Rocky');
      expect(member.gender, MemberGender.male);
      expect(member.shiny, isFalse);
    });

    test('lee el género sin apodo y la línea «Shiny: Yes»', () {
      final result = _decode('Mimikyu (F)\nShiny: Yes\nAbility: Disguise\n');

      final member = result.team.members.single;
      expect(result.warnings, isEmpty);
      expect(member.nickname, isEmpty);
      expect(member.gender, MemberGender.female);
      expect(member.shiny, isTrue);
    });

    test('«Gender:» se usa si la primera línea no trae género', () {
      final result = _decode('Mimikyu\nGender: F\n');

      expect(result.team.members.single.gender, MemberGender.female);
    });

    test('«Shiny: No» no marca variocolor y no avisa', () {
      final result = _decode('Mimikyu\nShiny: No\n');

      expect(result.team.members.single.shiny, isFalse);
      expect(result.warnings, isEmpty);
    });

    test('un apodo largo se recorta a 12 caracteres', () {
      final result = _decode('Chompchompchompchomp (Garchomp)\n');

      expect(result.team.members.single.nickname, 'Chompchompch');
      expect(result.team.members.single.showdownId, 'garchomp');
    });

    test('reconoce el Pokémon por nombre de Showdown, id o nombre, sin distinguir mayúsculas', () {
      final result = _decode('raichu-alola\n\nRAICHUALOLA\n\nMR MIME');

      expect(result.team.members.map((m) => m.showdownId), [
        'raichualola',
        'raichualola',
        'mrmime',
      ]);
    });

    test('acepta SPs: igual que EVs y abreviaturas largas', () {
      final result = _decode(
        'Garchomp\nSPs: 2 HP / 32 Atk / 32 Spe\n\n'
        'Mimikyu\nEVs: 10 SpA / 20 SpD / 5 Def\n\n'
        'Kommo-o\nEVs: 1 Sp. Atk / 2 Sp. Def / 3 Speed\n',
      );

      final members = result.team.members;
      expect(members[0].points, const StatPoints(hp: 2, attack: 32, speed: 32));
      expect(
        members[1].points,
        const StatPoints(spAttack: 10, spDefense: 20, defense: 5),
      );
      expect(
        members[2].points,
        const StatPoints(spAttack: 1, spDefense: 2, speed: 3),
      );
      expect(result.warnings, isEmpty);
    });

    test('ignora Level, IVs y otras líneas que Champions no usa', () {
      final result = _decode(
        'Garchomp\nLevel: 50\nIVs: 0 Atk\nShiny: Yes\nTera Type: Fire\nHappiness: 255\n',
      );

      expect(result.warnings, isEmpty);
      expect(result.team.members, hasLength(1));
    });

    test('omite al Pokémon que no está en el plantel y avisa', () {
      final result = _decode('Garchomp\n\nMissingno @ Leftovers\n\nMimikyu\n');

      expect(result.team.members.map((m) => m.showdownId), [
        'garchomp',
        'mimikyu',
      ]);
      expect(result.warnings, [
        (kind: ShowdownWarningKind.unknownPokemon, slot: 2, value: 'Missingno'),
      ]);
    });

    test('una naturaleza desconocida se sustituye por Hardy con aviso', () {
      final result = _decode('Garchomp\nTímida Nature\n');

      expect(result.team.members.single.nature, Nature.hardy);
      expect(result.warnings.single.kind, ShowdownWarningKind.unknownNature);
    });

    test('una línea que no se entiende se avisa', () {
      final result = _decode('Garchomp\nHace cosas raras\n');

      expect(result.warnings.single.kind, ShowdownWarningKind.unknownLine);
    });

    test('un reparto ilegible se avisa y se conserva lo demás', () {
      final result = _decode('Garchomp\nEVs: 4 Atk / mucho Spe\n');

      expect(result.team.members.single.points.attack, 4);
      expect(result.warnings.single.kind, ShowdownWarningKind.unknownSpread);
    });

    test('un texto vacío da un equipo sin miembros', () {
      final result = _decode('   \n\n');

      expect(result.team.members, isEmpty);
      expect(result.warnings, isEmpty);
    });

    test('importa los SP tal cual vengan, aunque pasen de 32', () {
      final result = _decode('Garchomp\nEVs: 252 Atk\n');

      expect(result.team.members.single.points.attack, 252);
    });
  });
}
