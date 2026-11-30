import 'battle_stat.dart';
import 'champions_pokemon.dart';
import 'name_key.dart';
import 'nature.dart';
import 'stat_points.dart';
import 'team.dart';
import 'team_format.dart';

enum ShowdownWarningKind {
  unknownPokemon,
  unknownNature,
  unknownLine,
  unknownSpread,
}

/// Algo del texto que se omitió o se sustituyó en el miembro [slot].
typedef ShowdownWarning = ({ShowdownWarningKind kind, int slot, String value});

/// Resultado de [ShowdownCodec.decode]: el equipo y lo que no se pudo leer.
class ShowdownImport {
  const ShowdownImport({required this.team, this.warnings = const []});

  final Team team;

  final List<ShowdownWarning> warnings;
}

/// Convierte equipos de y hacia el texto de Pokémon Showdown (RF-TB-08).
///
/// Formato de cada miembro (el nombre del equipo y el formato van en una
/// cabecera `=== [Doubles] Nombre ===` opcional):
///
/// ```
/// Rocky (Garchomp) (M) @ Life Orb
/// Ability: Rough Skin
/// Level: 50
/// Shiny: Yes
/// EVs: 2 HP / 32 Atk / 32 Spe
/// Jolly Nature
/// - Protect
/// ```
///
/// El apodo y el género `(M)`/`(F)` son opcionales; sin apodo la primera línea
/// es solo la especie.
///
/// Showdown no documenta cómo escribe los SP de Champions: se exportan en la
/// línea `EVs:` con el valor de SP (de 0 a 32) y al importar se aceptan
/// `EVs:` y `SPs:`.
class ShowdownCodec {
  const ShowdownCodec();

  /// Texto de Showdown de [team]. [nameOf] da el nombre de Showdown de un
  /// `showdownId` (`Raichu-Alola`); [level] es el nivel que se escribe.
  /// Conserva nombre, formato, miembros, apodo, género, shiny, objeto,
  /// habilidad, naturaleza, SP y movimientos; el id y la fecha no viajan.
  String encode(
    Team team, {
    required String Function(String showdownId) nameOf,
    int level = 50,
  }) {
    final name = team.name.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    final blocks = <String>[
      '=== [${team.format.apiName}] $name ===',
      for (final member in team.members)
        _encodeMember(member, nameOf(member.showdownId), level),
    ];
    return '${blocks.join('\n\n')}\n';
  }

  /// Lee texto de Showdown. [pool] es el plantel contra el que se reconocen los
  /// nombres (por nombre de Showdown, `showdownId` o nombre); los que no están
  /// se omiten con un aviso. Si no hay cabecera, el equipo toma
  /// [defaultFormat] y [defaultName]. No valida las reglas: eso lo hace el
  /// validador.
  ShowdownImport decode(
    String text, {
    required Iterable<ChampionsPokemon> pool,
    required String regulationId,
    TeamFormat defaultFormat = TeamFormat.doubles,
    String defaultName = 'Equipo importado',
  }) {
    final byName = <String, ChampionsPokemon>{};
    for (final pokemon in pool) {
      byName.putIfAbsent(normalizeName(pokemon.showdownName), () => pokemon);
      byName.putIfAbsent(normalizeName(pokemon.showdownId), () => pokemon);
      byName.putIfAbsent(normalizeName(pokemon.name), () => pokemon);
    }

    var name = defaultName;
    var format = defaultFormat;
    final members = <TeamMember>[];
    final warnings = <ShowdownWarning>[];
    var slot = 0;

    for (final block in _blocks(text)) {
      final first = block.first.trim();
      if (first.startsWith('===') &&
          first.endsWith('===') &&
          first.length >= 6) {
        final header = _parseHeader(first);
        if (header.name.isNotEmpty) name = header.name;
        format = header.format ?? format;
        block.removeAt(0);
        if (block.isEmpty) continue;
      }
      slot++;
      final member = _decodeMember(block, slot, byName, warnings);
      if (member != null) members.add(member);
    }

    return ShowdownImport(
      team: Team(
        name: name,
        format: format,
        regulationId: regulationId,
        members: members,
      ),
      warnings: warnings,
    );
  }

  String _encodeMember(TeamMember member, String showdownName, int level) {
    final nickname = member.nickname.replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
    final who = nickname.isEmpty ? showdownName : '$nickname ($showdownName)';
    final gender = member.gender == null ? '' : ' (${member.gender!.code})';
    final lines = <String>[
      member.item.isEmpty ? '$who$gender' : '$who$gender @ ${member.item}',
      if (member.ability.isNotEmpty) 'Ability: ${member.ability}',
      'Level: $level',
      if (member.shiny) 'Shiny: Yes',
    ];
    final points = [
      for (final stat in BattleStat.values)
        if (member.points[stat] != 0)
          '${member.points[stat]} ${stat.showdownLabel}',
    ];
    if (points.isNotEmpty) lines.add('EVs: ${points.join(' / ')}');
    lines.add('${member.nature.displayName} Nature');
    for (final move in member.moves) {
      lines.add('- $move');
    }
    return lines.join('\n');
  }

  /// Parte [text] en bloques separados por líneas en blanco.
  List<List<String>> _blocks(String text) {
    final blocks = <List<String>>[];
    var current = <String>[];
    for (final line in text.replaceAll('\r\n', '\n').split('\n')) {
      if (line.trim().isEmpty) {
        if (current.isNotEmpty) blocks.add(current);
        current = [];
      } else {
        current.add(line);
      }
    }
    if (current.isNotEmpty) blocks.add(current);
    return blocks;
  }

  ({String name, TeamFormat? format}) _parseHeader(String line) {
    final inner = line.substring(3, line.length - 3).trim();
    final match = RegExp(
      r'^\[([^\]]*)\]\s*(.*)$',
      dotAll: true,
    ).firstMatch(inner);
    if (match == null) return (name: inner, format: null);
    final tag = match.group(1)!.trim().toLowerCase();
    TeamFormat? format;
    for (final candidate in TeamFormat.values) {
      if (candidate.apiName.toLowerCase() == tag) format = candidate;
    }
    return (name: match.group(2)!.trim(), format: format);
  }

  TeamMember? _decodeMember(
    List<String> lines,
    int slot,
    Map<String, ChampionsPokemon> byName,
    List<ShowdownWarning> warnings,
  ) {
    final head = lines.first.trim();
    final at = head.indexOf(' @ ');
    final left = at < 0 ? head : head.substring(0, at);
    final item = at < 0 ? '' : head.substring(at + 3).trim();
    final (:species, :nickname, gender: parsedGender) = _identityFrom(left);
    final speciesName = species;
    final pokemon = byName[normalizeName(speciesName)];
    if (pokemon == null) {
      warnings.add((
        kind: ShowdownWarningKind.unknownPokemon,
        slot: slot,
        value: speciesName,
      ));
      return null;
    }

    var gender = parsedGender;
    var shiny = false;
    var ability = '';
    var nature = Nature.hardy;
    var points = StatPoints.zero;
    final moves = <String>[];
    for (final raw in lines.skip(1)) {
      final line = raw.trim();
      if (line.startsWith('-')) {
        final move = line.substring(1).trim();
        if (move.isNotEmpty) moves.add(move);
      } else if (line.toLowerCase().startsWith('ability:')) {
        ability = line.substring(8).trim();
      } else if (RegExp(r'^(evs|sps):', caseSensitive: false).hasMatch(line)) {
        points = _parsePoints(
          line.substring(line.indexOf(':') + 1),
          slot,
          warnings,
        );
      } else if (line.toLowerCase().endsWith(' nature')) {
        final word = line.substring(0, line.length - 7);
        final parsed = Nature.fromName(word);
        if (parsed == null) {
          warnings.add((
            kind: ShowdownWarningKind.unknownNature,
            slot: slot,
            value: word,
          ));
        } else {
          nature = parsed;
        }
      } else if (RegExp(
        r'^shiny:\s*yes\s*$',
        caseSensitive: false,
      ).hasMatch(line)) {
        shiny = true;
      } else if (RegExp(r'^gender:', caseSensitive: false).hasMatch(line)) {
        gender ??= MemberGender.fromCode(line.substring(7));
      } else if (!_ignored.hasMatch(line)) {
        warnings.add((
          kind: ShowdownWarningKind.unknownLine,
          slot: slot,
          value: line,
        ));
      }
    }
    return TeamMember(
      showdownId: pokemon.showdownId,
      nickname: nickname,
      gender: gender,
      shiny: shiny,
      ability: ability,
      item: item,
      nature: nature,
      points: points,
      moves: moves,
    );
  }

  /// Líneas de Showdown que Champions no usa y se ignoran sin avisar.
  static final _ignored = RegExp(
    r'^(level|ivs|shiny|happiness|tera type|dynamax level|gigantamax|pokeball|hidden power):',
    caseSensitive: false,
  );

  /// Especie, apodo y género de `Apodo (Especie) (M)` o `Especie`. El apodo se
  /// recorta a [TeamMember.maxNicknameLength] caracteres.
  ({String species, String nickname, MemberGender? gender}) _identityFrom(
    String left,
  ) {
    var text = left.trim();
    MemberGender? gender;
    final genderMatch = RegExp(
      r'\s*\((M|F)\)$',
      caseSensitive: false,
    ).firstMatch(text);
    if (genderMatch != null) {
      gender = MemberGender.fromCode(genderMatch.group(1)!);
      text = text.substring(0, genderMatch.start).trim();
    }
    var nickname = '';
    final nick = RegExp(r'^(.*?)\s*\(([^()]+)\)$').firstMatch(text);
    if (nick != null) {
      nickname = nick.group(1)!.trim();
      text = nick.group(2)!;
    }
    if (nickname.length > TeamMember.maxNicknameLength) {
      nickname = nickname.substring(0, TeamMember.maxNicknameLength);
    }
    return (species: text.trim(), nickname: nickname, gender: gender);
  }

  StatPoints _parsePoints(
    String text,
    int slot,
    List<ShowdownWarning> warnings,
  ) {
    var points = StatPoints.zero;
    for (final part in text.split('/')) {
      final match = RegExp(r'^\s*(\d+)\s+(.+?)\s*$').firstMatch(part);
      final stat = match == null ? null : _statFor(match.group(2)!);
      if (match == null || stat == null) {
        if (part.trim().isNotEmpty) {
          warnings.add((
            kind: ShowdownWarningKind.unknownSpread,
            slot: slot,
            value: part.trim(),
          ));
        }
        continue;
      }
      points = points.withValue(stat, int.parse(match.group(1)!));
    }
    return points;
  }

  BattleStat? _statFor(String label) {
    final key = label.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    return switch (key) {
      'hp' => BattleStat.hp,
      'atk' || 'attack' => BattleStat.attack,
      'def' || 'defense' => BattleStat.defense,
      'spa' || 'spatk' || 'satk' || 'spattack' => BattleStat.spAttack,
      'spd' || 'spdef' || 'sdef' || 'spdefense' => BattleStat.spDefense,
      'spe' || 'speed' => BattleStat.speed,
      _ => null,
    };
  }
}
