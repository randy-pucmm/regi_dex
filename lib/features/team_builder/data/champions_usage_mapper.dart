import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;

import '../../../core/database/app_database.dart';
import '../../../core/error/failure.dart';
import '../domain/nature.dart';
import '../domain/stat_points.dart';
import '../domain/team_format.dart';
import '../domain/usage_suggestions.dart';
import 'dto/champions_usage_dto.dart';

/// Categorías de uso que entiende la app.
abstract final class UsageCategory {
  static const move = 'move';
  static const heldItem = 'held_item';
  static const ability = 'ability';
  static const teammate = 'teammate';
  static const statAlignment = 'stat_alignment';
  static const statPoints = 'stat_points';

  static const all = {
    move,
    heldItem,
    ability,
    teammate,
    statAlignment,
    statPoints,
  };
}

/// Estadísticas de uso ya validadas y listas para guardar en Drift.
class ChampionsUsageRecord {
  const ChampionsUsageRecord({required this.season, required this.rows});

  final String season;
  final List<ChampionsUsagesCompanion> rows;
}

/// Decodifica y valida el cuerpo de `GET /api/battle/{formato}/{id}` y lo
/// traduce a filas de Drift para [showdownId] en [format]. Las categorías que la
/// app no conoce se descartan. Lanza [ValidationFailure] si el contenido no
/// cumple el contrato.
ChampionsUsageRecord mapChampionsUsage(
  Uint8List body, {
  required String showdownId,
  required TeamFormat format,
}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(utf8.decode(body));
  } on FormatException catch (error) {
    throw ValidationFailure('El uso de Champions no es JSON: ${error.message}');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ValidationFailure('El uso de Champions no es un objeto');
  }
  final dto = ChampionsUsageDto.fromJson(decoded);
  return ChampionsUsageRecord(
    season: dto.season,
    rows: [
      for (final row in dto.rows)
        if (UsageCategory.all.contains(row.category))
          ChampionsUsagesCompanion.insert(
            showdownId: showdownId,
            format: format.apiName,
            season: dto.season,
            category: row.category,
            rank: row.rank,
            name: Value.absentIfNull(row.name),
            percentage: Value(row.percentage),
            statUp: Value(row.statUp),
            statDown: Value(row.statDown),
            spHp: Value(row.hp),
            spAttack: Value(row.attack),
            spDefense: Value(row.defense),
            spSpAttack: Value(row.spAttack),
            spSpDefense: Value(row.spDefense),
            spSpeed: Value(row.speed),
          ),
    ],
  );
}

/// Convierte las filas guardadas en [UsageSuggestions], de más a menos popular
/// (por `rank`). Una naturaleza que la app no conoce se omite.
UsageSuggestions suggestionsFromRows(List<ChampionsUsageRow> rows) {
  List<ChampionsUsageRow> of(String category) => [
    for (final row in rows)
      if (row.category == category) row,
  ]..sort((a, b) => a.rank.compareTo(b.rank));

  List<UsageEntry> entries(String category) => [
    for (final row in of(category))
      if (row.name.isNotEmpty)
        UsageEntry(name: row.name, percentage: row.percentage),
  ];

  return UsageSuggestions(
    moves: entries(UsageCategory.move),
    items: entries(UsageCategory.heldItem),
    abilities: entries(UsageCategory.ability),
    teammates: entries(UsageCategory.teammate),
    natures: [
      for (final row in of(UsageCategory.statAlignment))
        if (Nature.fromName(row.name) case final nature?)
          NatureUsage(nature: nature, percentage: row.percentage),
    ],
    spreads: [
      for (final row in of(UsageCategory.statPoints))
        SpreadUsage(
          points: StatPoints(
            hp: row.spHp ?? 0,
            attack: row.spAttack ?? 0,
            defense: row.spDefense ?? 0,
            spAttack: row.spSpAttack ?? 0,
            spDefense: row.spSpDefense ?? 0,
            speed: row.spSpeed ?? 0,
          ),
          percentage: row.percentage,
        ),
    ],
  );
}
