import 'title_case.dart';

enum MoveMethod {
  all(null),
  levelUp(1),
  machine(4),
  tutor(3),
  egg(2);

  const MoveMethod(this.id);

  /// Id de `move_learn_method` en PokéAPI; null junta todos los métodos.
  final int? id;
}

enum MoveCategory {
  status,
  physical,
  special;

  /// La de [damageClassId] (1 estado, 2 físico, 3 especial), o null.
  static MoveCategory? fromId(int? damageClassId) => switch (damageClassId) {
    1 => status,
    2 => physical,
    3 => special,
    _ => null,
  };
}

/// Movimientos por página: caben sin desplazar la pantalla (cinco tarjetas
/// densas, el botón de filtros y el paginador).
const movesPageSize = 5;

class PokemonMove {
  const PokemonMove({
    required this.id,
    required this.name,
    required this.level,
    this.category,
    this.typeName,
    this.typeNameEs,
    this.power,
    this.accuracy,
    this.pp,
  });

  final int id;
  final String name;
  final MoveCategory? category;
  final String? typeName;
  final String? typeNameEs;
  final int? power;
  final int? accuracy;
  final int? pp;

  /// Nivel en que lo aprende; 0 si no depende del nivel.
  final int level;
}

class MovePage {
  const MovePage({
    required this.moves,
    required this.page,
    required this.totalPages,
  });

  final List<PokemonMove> moves;
  final int page;
  final int totalPages;

  bool get hasPrevious => page > 0;
  bool get hasNext => page + 1 < totalPages;
}

class MoveGame {
  const MoveGame({required this.id, required this.name});

  final int id;

  /// Nombre de PokéAPI (`red-blue`).
  final String name;

  String get label => titleCase(name);
}

class MoveGames {
  const MoveGames({required this.games, this.defaultId});

  const MoveGames.empty() : games = const [], defaultId = null;

  final List<MoveGame> games;
  final int? defaultId;
}
