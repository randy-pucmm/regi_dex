import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/team_tables.dart';

part 'team_dao.g.dart';

/// Acceso a los equipos del Team Builder.
@DriftAccessor(tables: [Teams, TeamMembers, TeamMemberMoves])
class TeamDao extends DatabaseAccessor<AppDatabase> with _$TeamDaoMixin {
  TeamDao(super.attachedDatabase);

  /// Equipos, el modificado más recientemente primero, como flujo. Guardar un
  /// equipo siempre toca su fila, así que este flujo emite también cuando
  /// cambian sus miembros.
  Stream<List<TeamRow>> watchTeams() =>
      (select(teams)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();

  /// El equipo [id], o null si no existe.
  Future<TeamRow?> getTeam(int id) =>
      (select(teams)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Miembros de [teamId] por posición, o de todos los equipos si es null.
  Future<List<TeamMemberRow>> getMembers({int? teamId}) =>
      (select(teamMembers)
            ..where(
              (m) => teamId == null
                  ? const Constant(true)
                  : m.teamId.equals(teamId),
            )
            ..orderBy([(m) => OrderingTerm.asc(m.slot)]))
          .get();

  /// Movimientos de los miembros de [teamId], o de todos los equipos si es null.
  Future<List<TeamMemberMoveRow>> getMoves({int? teamId}) =>
      (select(teamMemberMoves)
            ..where(
              (m) => teamId == null
                  ? const Constant(true)
                  : m.teamId.equals(teamId),
            )
            ..orderBy([(m) => OrderingTerm.asc(m.moveSlot)]))
          .get();

  /// Guarda el equipo: lo crea si [id] es null o lo actualiza, y reemplaza sus
  /// miembros y movimientos, todo en una transacción. Devuelve el id.
  Future<int> saveTeam({
    int? id,
    required TeamsCompanion team,
    required List<TeamMembersCompanion> members,
    required List<TeamMemberMovesCompanion> moves,
  }) => transaction(() async {
    final teamId = id == null
        ? await into(teams).insert(team)
        : await (update(
            teams,
          )..where((t) => t.id.equals(id))).write(team).then((_) => id);
    await (delete(teamMembers)..where((m) => m.teamId.equals(teamId))).go();
    await (delete(teamMemberMoves)..where((m) => m.teamId.equals(teamId))).go();
    await batch((b) {
      b.insertAll(teamMembers, [
        for (final member in members) member.copyWith(teamId: Value(teamId)),
      ]);
      b.insertAll(teamMemberMoves, [
        for (final move in moves) move.copyWith(teamId: Value(teamId)),
      ]);
    });
    return teamId;
  });

  /// Borra el equipo [id] con sus miembros y movimientos.
  Future<void> deleteTeam(int id) => transaction(() async {
    await (delete(teamMemberMoves)..where((m) => m.teamId.equals(id))).go();
    await (delete(teamMembers)..where((m) => m.teamId.equals(id))).go();
    await (delete(teams)..where((t) => t.id.equals(id))).go();
  });
}
