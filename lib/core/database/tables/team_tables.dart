import 'package:drift/drift.dart';

// Equipos del Team Builder (D12). Son datos del usuario: sin FK hacia el
// catálogo ni hacia Champions, y la sync nunca los toca (PS-11, RF-TB-09).
// `showdown_id` y los nombres de movimiento son solo referencias de texto.

/// Equipo del usuario.
@DataClassName('TeamRow')
class Teams extends Table {
  @override
  String get tableName => 'team';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// `Singles` o `Doubles` (`TeamFormat.apiName`).
  TextColumn get format => text()();

  /// Regulación contra la que se armó (`Regulation.id`).
  TextColumn get regulation => text()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Miembro de un equipo; `slot` va de 1 a 6.
@DataClassName('TeamMemberRow')
class TeamMembers extends Table {
  @override
  String get tableName => 'team_member';

  IntColumn get teamId => integer()();
  IntColumn get slot => integer()();
  TextColumn get showdownId => text()();

  /// Nombre propio del miembro; vacío si no tiene.
  TextColumn get nickname => text().withDefault(const Constant(''))();

  /// `M` o `F`; vacío si no se definió.
  TextColumn get gender => text().withDefault(const Constant(''))();
  BoolColumn get shiny => boolean().withDefault(const Constant(false))();
  TextColumn get ability => text().withDefault(const Constant(''))();
  TextColumn get item => text().withDefault(const Constant(''))();

  /// Nombre de `Nature` en minúsculas (`jolly`).
  TextColumn get nature => text()();
  IntColumn get spHp => integer().withDefault(const Constant(0))();
  IntColumn get spAttack => integer().withDefault(const Constant(0))();
  IntColumn get spDefense => integer().withDefault(const Constant(0))();
  IntColumn get spSpAttack => integer().withDefault(const Constant(0))();
  IntColumn get spSpDefense => integer().withDefault(const Constant(0))();
  IntColumn get spSpeed => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {teamId, slot};
}

/// Movimiento de un miembro; `moveSlot` va de 1 a 4.
@DataClassName('TeamMemberMoveRow')
class TeamMemberMoves extends Table {
  @override
  String get tableName => 'team_member_move';

  IntColumn get teamId => integer()();
  IntColumn get slot => integer()();
  IntColumn get moveSlot => integer()();
  TextColumn get moveName => text()();

  @override
  Set<Column> get primaryKey => {teamId, slot, moveSlot};
}
