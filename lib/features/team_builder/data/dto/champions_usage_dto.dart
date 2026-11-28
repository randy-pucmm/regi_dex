import '../../../pokemon/data/dto/json_reader.dart';

/// Estadísticas de uso de un Pokémon (`GET /api/battle/{formato}/{id}`).
class ChampionsUsageDto {
  const ChampionsUsageDto({required this.season, required this.rows});

  /// Valida [json]; un campo ausente o de otro tipo lanza `ValidationFailure`.
  factory ChampionsUsageDto.fromJson(Map<String, dynamic> json) {
    final reader = JsonReader(json, 'battle');
    return ChampionsUsageDto(
      season: reader.string('season'),
      rows: [
        for (final row in reader.objects('rows'))
          ChampionsUsageRowDto.fromReader(row),
      ],
    );
  }

  final String season;
  final List<ChampionsUsageRowDto> rows;
}

/// Una fila de uso: `category` dice qué es (`move`, `held_item`, `ability`,
/// `teammate`, `stat_alignment` o `stat_points`).
class ChampionsUsageRowDto {
  const ChampionsUsageRowDto({
    required this.category,
    required this.rank,
    required this.name,
    required this.percentage,
    required this.statUp,
    required this.statDown,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.spAttack,
    required this.spDefense,
    required this.speed,
  });

  factory ChampionsUsageRowDto.fromReader(JsonReader reader) {
    String? text(String key) {
      final value = reader.stringOrNull(key)?.trim();
      return value == null || value.isEmpty ? null : value;
    }

    return ChampionsUsageRowDto(
      category: reader.string('category'),
      rank: reader.integer('rank'),
      name: reader.stringOrNull('name')?.trim() ?? '',
      percentage: reader.numberOrNull('percentage_value'),
      statUp: text('stat_up'),
      statDown: text('stat_down'),
      hp: reader.integerOrBlank('hp_points'),
      attack: reader.integerOrBlank('attack_points'),
      defense: reader.integerOrBlank('defense_points'),
      spAttack: reader.integerOrBlank('sp_atk_points'),
      spDefense: reader.integerOrBlank('sp_def_points'),
      speed: reader.integerOrBlank('speed_points'),
    );
  }

  final String category;
  final int rank;
  final String name;
  final double? percentage;
  final String? statUp;
  final String? statDown;
  final int? hp;
  final int? attack;
  final int? defense;
  final int? spAttack;
  final int? spDefense;
  final int? speed;
}
