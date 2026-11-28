import 'battle_stat.dart';
import 'champions_pokemon.dart';
import 'name_key.dart';
import 'regulation.dart';
import 'team.dart';
import 'team_issue.dart';

/// Busca un Pokémon del plantel por su `showdownId`.
typedef PokemonLookup = ChampionsPokemon? Function(String showdownId);

/// Movimientos que puede aprender un Pokémon, o null si no se conocen.
typedef LearnsetLookup = Set<String>? Function(String showdownId);

/// Comprueba un equipo contra una regulación (RF-TB-04..06, PA-20).
///
/// Uso: `TeamValidator(regulation).validate(team, pokemon: ..., learnset: ...)`.
/// Devuelve una lista vacía si el equipo es válido.
class TeamValidator {
  const TeamValidator(this.regulation);

  final Regulation regulation;

  /// Reglas incumplidas por [team], con los miembros en orden. [pokemon] da
  /// los datos de cada Pokémon y [learnset], los movimientos que puede
  /// aprender; si [learnset] devuelve null, no se comprueba su aprendizaje.
  List<TeamIssue> validate(
    Team team, {
    required PokemonLookup pokemon,
    LearnsetLookup? learnset,
  }) {
    final issues = <TeamIssue>[];
    final members = team.members;
    if (members.length > regulation.teamSize) {
      issues.add(
        TooManyMembers(count: members.length, max: regulation.teamSize),
      );
    }

    final firstBySpecies = <String, int>{};
    final firstByItem = <String, int>{};
    for (final (index, member) in members.indexed) {
      final slot = index + 1;
      final data = pokemon(member.showdownId);
      final subject = data?.name ?? member.showdownId;

      if (data == null) {
        issues.add(UnknownPokemon(slot: slot, showdownId: member.showdownId));
      } else {
        _checkAbility(issues, member, data, slot);
      }
      _checkMoves(issues, member, slot, subject, learnset);
      _checkStatPoints(issues, member, slot, subject);

      if (data != null &&
          regulation.clauses.contains(RegulationClause.species)) {
        final first = firstBySpecies.putIfAbsent(data.speciesKey, () => slot);
        if (first != slot) {
          issues.add(
            DuplicateSpecies(slot: slot, subject: subject, firstSlot: first),
          );
        }
      }
      final item = member.item.trim();
      if (item.isNotEmpty &&
          regulation.clauses.contains(RegulationClause.item)) {
        final first = firstByItem.putIfAbsent(normalizeName(item), () => slot);
        if (first != slot) {
          issues.add(
            DuplicateItem(
              slot: slot,
              subject: subject,
              item: item,
              firstSlot: first,
            ),
          );
        }
      }
    }
    return issues;
  }

  void _checkAbility(
    List<TeamIssue> issues,
    TeamMember member,
    ChampionsPokemon data,
    int slot,
  ) {
    final ability = member.ability.trim();
    if (ability.isEmpty) {
      issues.add(MissingAbility(slot: slot, subject: data.name));
      return;
    }
    final allowed = {for (final name in data.allAbilities) normalizeName(name)};
    if (!allowed.contains(normalizeName(ability))) {
      issues.add(
        InvalidAbility(slot: slot, subject: data.name, ability: ability),
      );
    }
  }

  void _checkMoves(
    List<TeamIssue> issues,
    TeamMember member,
    int slot,
    String subject,
    LearnsetLookup? learnset,
  ) {
    final moves = [
      for (final move in member.moves)
        if (move.trim().isNotEmpty) move.trim(),
    ];
    if (moves.length > regulation.moveSlots) {
      issues.add(
        TooManyMoves(
          slot: slot,
          subject: subject,
          count: moves.length,
          max: regulation.moveSlots,
        ),
      );
    }
    final first = <String, String>{};
    final reported = <String>{};
    for (final move in moves) {
      final key = normalizeName(move);
      final original = first[key];
      if (original == null) {
        first[key] = move;
      } else if (reported.add(key)) {
        issues.add(DuplicateMove(slot: slot, subject: subject, move: original));
      }
    }
    final known = learnset?.call(member.showdownId);
    if (known == null) return;
    final learnable = {for (final name in known) normalizeName(name)};
    for (final move in moves) {
      if (!learnable.contains(normalizeName(move))) {
        issues.add(MoveNotLearnable(slot: slot, subject: subject, move: move));
      }
    }
  }

  void _checkStatPoints(
    List<TeamIssue> issues,
    TeamMember member,
    int slot,
    String subject,
  ) {
    final points = member.points;
    for (final stat in BattleStat.values) {
      final value = points[stat];
      if (value < 0 || value > regulation.maxPointsPerStat) {
        issues.add(
          StatPointsOutOfRange(
            slot: slot,
            subject: subject,
            stat: stat,
            value: value,
            max: regulation.maxPointsPerStat,
          ),
        );
      }
    }
    if (points.total > regulation.maxPointsTotal) {
      issues.add(
        StatPointsTotalExceeded(
          slot: slot,
          subject: subject,
          total: points.total,
          max: regulation.maxPointsTotal,
        ),
      );
    }
  }
}
