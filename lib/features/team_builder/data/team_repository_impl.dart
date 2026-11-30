import 'package:clock/clock.dart';
import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../domain/nature.dart';
import '../domain/stat_points.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import '../domain/team_repository.dart';

/// [TeamRepository] sobre las tablas `team`, `team_member` y
/// `team_member_move`.
class TeamRepositoryImpl implements TeamRepository {
  TeamRepositoryImpl(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Team>> watchTeams() =>
      _db.teamDao.watchTeams().asyncMap((rows) async {
        final members = await _db.teamDao.getMembers();
        final moves = await _db.teamDao.getMoves();
        return [
          for (final row in rows)
            _toTeam(
              row,
              [
                for (final m in members)
                  if (m.teamId == row.id) m,
              ],
              [
                for (final m in moves)
                  if (m.teamId == row.id) m,
              ],
            ),
        ];
      });

  @override
  Future<Team?> getTeam(int id) async {
    final row = await _db.teamDao.getTeam(id);
    if (row == null) return null;
    return _toTeam(
      row,
      await _db.teamDao.getMembers(teamId: id),
      await _db.teamDao.getMoves(teamId: id),
    );
  }

  @override
  Future<int> save(Team team) {
    final members = <TeamMembersCompanion>[];
    final moves = <TeamMemberMovesCompanion>[];
    for (final (index, member) in team.members.indexed) {
      final slot = index + 1;
      members.add(
        TeamMembersCompanion.insert(
          teamId: 0,
          slot: slot,
          showdownId: member.showdownId,
          nickname: Value(member.nickname),
          gender: Value(member.gender?.code ?? ''),
          shiny: Value(member.shiny),
          ability: Value(member.ability),
          item: Value(member.item),
          nature: member.nature.name,
          spHp: Value(member.points.hp),
          spAttack: Value(member.points.attack),
          spDefense: Value(member.points.defense),
          spSpAttack: Value(member.points.spAttack),
          spSpDefense: Value(member.points.spDefense),
          spSpeed: Value(member.points.speed),
        ),
      );
      for (final (moveIndex, move) in member.moves.indexed) {
        moves.add(
          TeamMemberMovesCompanion.insert(
            teamId: 0,
            slot: slot,
            moveSlot: moveIndex + 1,
            moveName: move,
          ),
        );
      }
    }
    return _db.teamDao.saveTeam(
      id: team.id,
      team: TeamsCompanion.insert(
        name: team.name,
        format: team.format.apiName,
        regulation: team.regulationId,
        updatedAt: clock.now(),
      ),
      members: members,
      moves: moves,
    );
  }

  @override
  Future<int?> duplicate(int id, {String suffix = 'copia'}) async {
    final team = await getTeam(id);
    if (team == null) return null;
    return save(
      Team(
        name: '${team.name} ($suffix)',
        format: team.format,
        regulationId: team.regulationId,
        members: team.members,
      ),
    );
  }

  @override
  Future<void> delete(int id) => _db.teamDao.deleteTeam(id);

  Team _toTeam(
    TeamRow row,
    List<TeamMemberRow> members,
    List<TeamMemberMoveRow> moves,
  ) => Team(
    id: row.id,
    name: row.name,
    format: TeamFormat.fromApiName(row.format) ?? TeamFormat.doubles,
    regulationId: row.regulation,
    updatedAt: row.updatedAt,
    members: [
      for (final member in members)
        TeamMember(
          showdownId: member.showdownId,
          nickname: member.nickname,
          gender: MemberGender.fromCode(member.gender),
          shiny: member.shiny,
          ability: member.ability,
          item: member.item,
          nature: Nature.fromName(member.nature) ?? Nature.hardy,
          points: StatPoints(
            hp: member.spHp,
            attack: member.spAttack,
            defense: member.spDefense,
            spAttack: member.spSpAttack,
            spDefense: member.spSpDefense,
            speed: member.spSpeed,
          ),
          moves: [
            for (final move in moves)
              if (move.slot == member.slot) move.moveName,
          ],
        ),
    ],
  );
}
