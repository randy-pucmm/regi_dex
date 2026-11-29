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

  /// Editor de un miembro (resumen): `:slot` va de 1 a 6. De él cuelgan
  /// `pokemon` (apodo, género y shiny) y `train` (Entrenar), y de este
  /// `ability`, `item`, `nature`, `moves` y `stats`.
  static const teamMemberChild = 'member/:slot';
  static const memberPokemonChild = 'pokemon';
  static const memberTrainChild = 'train';
  static const trainAbilityChild = 'ability';
  static const trainItemChild = 'item';
  static const trainNatureChild = 'nature';
  static const trainMovesChild = 'moves';
  static const trainStatsChild = 'stats';

  static String teamMember(String teamId, int slot, {String? format}) =>
      _member(teamId, slot, '', format);

  static String memberPokemon(String teamId, int slot, {String? format}) =>
      _member(teamId, slot, '/pokemon', format);

  static String memberTrain(String teamId, int slot, {String? format}) =>
      _member(teamId, slot, '/train', format);

  /// Una vista de Entrenar: [part] es `ability`, `item`, `nature`, `moves` o
  /// `stats`.
  static String memberTrainPart(
    String teamId,
    int slot,
    String part, {
    String? format,
  }) => _member(teamId, slot, '/train/$part', format);

  static String _member(String teamId, int slot, String tail, String? format) =>
      '/team-builder/$teamId/member/$slot$tail'
      '${format == null ? '' : '?format=$format'}';
}
