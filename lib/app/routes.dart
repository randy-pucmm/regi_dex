/// Rutas de la aplicación: Inicio y sus cuatro pantallas. Ajustes no es una
/// ruta: se abre como ventana emergente desde Inicio.
abstract final class AppRoutes {
  static const home = '/';
  static const catalog = '/catalog';
  static const favorites = '/favorites';
  static const teamBuilder = '/team-builder';
  static const trivia = '/trivia';

  static const pokemonPattern = '/pokemon/:id';
  static String pokemon(int id) => '/pokemon/$id';

  /// Editor de equipos: `:id` es el id del equipo o `new` para uno nuevo. Con
  /// `new`, `?format=Singles|Doubles` elige el formato.
  static const teamEditorPattern = '/team-builder/:id';
  static const teamEditorChild = ':id';
  static String teamEditor(int id) => '/team-builder/$id';
  static String newTeam(String format) => '/team-builder/new?format=$format';

  /// Editor de un miembro: `:slot` va de 1 a 6.
  static const teamMemberChild = 'member/:slot';
  static String teamMember(String teamId, int slot, {String? format}) =>
      '/team-builder/$teamId/member/$slot${format == null ? '' : '?format=$format'}';
}
