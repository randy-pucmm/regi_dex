import 'team.dart';

/// Equipos guardados del usuario (RF-TB-01). Son datos del usuario: la
/// sincronización nunca los modifica (RF-TB-09).
abstract interface class TeamRepository {
  /// Equipos guardados, el modificado más recientemente primero.
  Stream<List<Team>> watchTeams();

  /// El equipo [id], o null si no existe.
  Future<Team?> getTeam(int id);

  /// Guarda [team]: lo crea si no tiene `id` o lo actualiza. Devuelve el id.
  Future<int> save(Team team);

  /// Guarda una copia de [id] con «([suffix])» en el nombre. Devuelve el id de la
  /// copia, o null si [id] no existe.
  Future<int?> duplicate(int id, {String suffix});

  /// Borra el equipo [id].
  Future<void> delete(int id);
}
