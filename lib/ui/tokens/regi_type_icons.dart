import 'package:flutter/material.dart';

/// Un icono por tipo Pokémon, para reconocerlo sin depender del color.
abstract final class RegiTypeIcons {
  static const Map<String, IconData> byKey = {
    'normal': Icons.radio_button_unchecked,
    'fire': Icons.local_fire_department,
    'water': Icons.water_drop,
    'electric': Icons.bolt,
    'grass': Icons.eco,
    'ice': Icons.ac_unit,
    'fighting': Icons.sports_martial_arts,
    'poison': Icons.science,
    'ground': Icons.terrain,
    'flying': Icons.air,
    'psychic': Icons.psychology,
    'bug': Icons.bug_report,
    'rock': Icons.diamond,
    'ghost': Icons.theater_comedy,
    'dragon': Icons.pets,
    'dark': Icons.dark_mode,
    'steel': Icons.settings,
    'fairy': Icons.auto_awesome,
  };

  /// Icono del tipo [key] (`fire`); uno genérico si no se conoce.
  static IconData of(String? key) => byKey[key] ?? Icons.help_outline;
}
