import 'battle_stat.dart';

/// Una regla que un equipo incumple (RF-TB-06). [message] la explica en
/// español para mostrarla tal cual. Los textos viven aquí hasta que el
/// Team Builder pase a ARB (RD-33).
sealed class TeamIssue {
  const TeamIssue({this.slot, this.subject});

  /// Posición del miembro afectado, desde 1; null si afecta a todo el equipo.
  final int? slot;

  /// Nombre del Pokémon afectado, para el mensaje.
  final String? subject;

  /// Qué regla se incumple, sin el prefijo del miembro.
  String get detail;

  /// Mensaje completo: con el miembro por delante si la regla es de uno.
  String get message {
    final position = slot;
    if (position == null) return detail;
    final who = subject == null ? '' : ' ($subject)';
    return 'Miembro $position$who: $detail';
  }

  @override
  String toString() => '$runtimeType: $message';
}

/// El equipo supera el máximo de miembros.
final class TooManyMembers extends TeamIssue {
  const TooManyMembers({required this.count, required this.max});

  final int count;
  final int max;

  @override
  String get detail => 'El equipo tiene $count Pokémon y el máximo es $max.';
}

/// El Pokémon no está en el plantel de Champions.
final class UnknownPokemon extends TeamIssue {
  const UnknownPokemon({required super.slot, required this.showdownId})
    : super(subject: showdownId);

  final String showdownId;

  @override
  String get detail => 'No está en el plantel de la regulación.';
}

/// No se eligió habilidad.
final class MissingAbility extends TeamIssue {
  const MissingAbility({required super.slot, required super.subject});

  @override
  String get detail => 'Falta elegir la habilidad.';
}

/// La habilidad no es una de las que puede tener el Pokémon.
final class InvalidAbility extends TeamIssue {
  const InvalidAbility({
    required super.slot,
    required super.subject,
    required this.ability,
  });

  final String ability;

  @override
  String get detail =>
      '«$ability» no es una habilidad válida para este Pokémon.';
}

/// Más movimientos de los permitidos.
final class TooManyMoves extends TeamIssue {
  const TooManyMoves({
    required super.slot,
    required super.subject,
    required this.count,
    required this.max,
  });

  final int count;
  final int max;

  @override
  String get detail => 'Lleva $count movimientos y el máximo es $max.';
}

/// El mismo movimiento aparece dos veces.
final class DuplicateMove extends TeamIssue {
  const DuplicateMove({
    required super.slot,
    required super.subject,
    required this.move,
  });

  final String move;

  @override
  String get detail => 'El movimiento «$move» está repetido.';
}

/// El Pokémon no aprende el movimiento en Champions.
final class MoveNotLearnable extends TeamIssue {
  const MoveNotLearnable({
    required super.slot,
    required super.subject,
    required this.move,
  });

  final String move;

  @override
  String get detail => '«$move» no lo aprende este Pokémon en Champions.';
}

/// Una estadística tiene SP fuera de 0 a su máximo.
final class StatPointsOutOfRange extends TeamIssue {
  const StatPointsOutOfRange({
    required super.slot,
    required super.subject,
    required this.stat,
    required this.value,
    required this.max,
  });

  final BattleStat stat;
  final int value;
  final int max;

  @override
  String get detail =>
      '$value SP en ${stat.label}: cada estadística admite de 0 a $max.';
}

/// Los SP repartidos superan el total permitido.
final class StatPointsTotalExceeded extends TeamIssue {
  const StatPointsTotalExceeded({
    required super.slot,
    required super.subject,
    required this.total,
    required this.max,
  });

  final int total;
  final int max;

  @override
  String get detail => 'Reparte $total SP y el máximo en total es $max.';
}

/// Cláusula de especie: dos miembros de la misma especie.
final class DuplicateSpecies extends TeamIssue {
  const DuplicateSpecies({
    required super.slot,
    required super.subject,
    required this.firstSlot,
  });

  /// Primer miembro que ya lleva esa especie.
  final int firstSlot;

  @override
  String get detail =>
      'Cláusula de especie: ya hay uno en el miembro $firstSlot.';
}

/// Cláusula de objeto: dos miembros con el mismo objeto.
final class DuplicateItem extends TeamIssue {
  const DuplicateItem({
    required super.slot,
    required super.subject,
    required this.item,
    required this.firstSlot,
  });

  final String item;

  /// Primer miembro que ya lleva ese objeto.
  final int firstSlot;

  @override
  String get detail =>
      'Cláusula de objeto: «$item» ya lo lleva el miembro $firstSlot.';
}
