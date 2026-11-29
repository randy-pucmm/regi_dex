import 'package:flutter/material.dart';

import '../../../ui/tokens/regi_colors.dart';

/// Colores del resaltado de Showdown. Todos contrastan al menos 4,5:1 con el
/// fondo oscuro de las ventanas (`RegiInk.panel`).
@immutable
class ShowdownPalette {
  const ShowdownPalette({
    required this.header,
    required this.species,
    required this.item,
    required this.keyword,
    required this.ability,
    required this.number,
    required this.nature,
    required this.move,
    required this.punctuation,
  });

  /// La paleta de RegiDex.
  static const regi = ShowdownPalette(
    header: Color(0xFF7FD6E0),
    species: RegiInk.onShell,
    item: Color(0xFFFFC53D),
    keyword: Color(0xFFB0B8BD),
    ability: Color(0xFF4ADE80),
    number: Color(0xFFFFA24A),
    nature: Color(0xFFC58AE0),
    move: Color(0xFF6FA8F5),
    punctuation: Color(0xFF8E979C),
  );

  /// Cabecera `=== [Formato] Nombre ===`.
  final Color header;

  /// Especie (y apodo) de cada miembro.
  final Color species;

  /// Objeto tras la arroba.
  final Color item;

  /// Etiquetas como `Ability:`, `Level:` o `EVs:`.
  final Color keyword;
  final Color ability;

  /// Cantidades de SP o de nivel.
  final Color number;
  final Color nature;
  final Color move;

  /// Signos: `@`, `/`, `-`, género.
  final Color punctuation;

  /// Todos los colores, para revisarlos de una vez.
  List<Color> get all => [
    header,
    species,
    item,
    keyword,
    ability,
    number,
    nature,
    move,
    punctuation,
  ];
}

/// Etiquetas de Showdown que llevan una línea propia (`Etiqueta: valor`).
const _keywords = {
  'ability',
  'level',
  'evs',
  'sps',
  'ivs',
  'shiny',
  'gender',
  'happiness',
  'tera type',
  'dynamax level',
  'gigantamax',
  'pokeball',
  'hidden power',
};

/// Etiquetas cuyo valor es un reparto de estadísticas (`2 HP / 32 Atk`).
const _spreadKeywords = {'evs', 'sps', 'ivs'};

/// Color de cada estadística según su abreviatura, o null si no lo es.
Color? _statColor(String word) {
  final key = word.toLowerCase().replaceAll('.', '');
  return switch (key) {
    'hp' => RegiStat.hp.color,
    'atk' || 'attack' => RegiStat.attack.color,
    'def' || 'defense' => RegiStat.defense.color,
    'spa' || 'spatk' || 'satk' || 'spattack' => RegiStat.specialAttack.color,
    'spd' || 'spdef' || 'sdef' || 'spdefense' => RegiStat.specialDefense.color,
    'spe' || 'speed' => RegiStat.speed.color,
    _ => null,
  };
}

/// Resalta el texto de un equipo de Pokémon Showdown. Devuelve fragmentos que,
/// pegados, reproducen [text] exactamente (mismos caracteres y mismos saltos
/// de línea), de modo que el cursor y la selección de un campo no se mueven.
///
/// Reconoce la cabecera `=== [Formato] Nombre ===`, la línea de especie
/// (`Apodo (Especie) (M) @ Objeto`), las etiquetas (`Ability:`, `Level:`,
/// `EVs:`…), los repartos de SP con el color de cada estadística, la línea de
/// naturaleza y los movimientos (`- Movimiento`). Lo que no entiende queda sin
/// color.
List<TextSpan> highlightShowdown(
  String text, {
  ShowdownPalette palette = ShowdownPalette.regi,
}) {
  final spans = <TextSpan>[];
  void add(String value, [Color? color, FontWeight? weight]) {
    if (value.isEmpty) return;
    spans.add(
      TextSpan(
        text: value,
        style: color == null && weight == null
            ? null
            : TextStyle(color: color, fontWeight: weight),
      ),
    );
  }

  // Cada línea con su salto, para no perder ni un carácter.
  final lines = RegExp(r'[^\n]*\n|[^\n]+$').allMatches(text);
  var expectSpecies = true;
  for (final match in lines) {
    final raw = match.group(0)!;
    final content = raw.endsWith('\n') ? raw.substring(0, raw.length - 1) : raw;
    final ending = raw.substring(content.length);
    final trimmed = content.trim();

    if (trimmed.isEmpty) {
      add(content);
      expectSpecies = true;
    } else if (trimmed.startsWith('===')) {
      _header(content, add, palette);
      expectSpecies = true;
    } else if (trimmed.startsWith('-')) {
      final dash = content.indexOf('-');
      add(content.substring(0, dash));
      add('-', palette.punctuation);
      add(content.substring(dash + 1), palette.move);
    } else if (_labelLine(content, add, palette)) {
      // Ya resaltada.
    } else if (_natureLine(content, add, palette)) {
      // Ya resaltada.
    } else if (expectSpecies) {
      _speciesLine(content, add, palette);
      expectSpecies = false;
    } else {
      add(content);
    }
    add(ending);
  }
  return spans;
}

void _header(
  String content,
  void Function(String, [Color?, FontWeight?]) add,
  ShowdownPalette palette,
) {
  final start = content.indexOf('===');
  add(content.substring(0, start));
  add(content.substring(start), palette.header, FontWeight.w700);
}

/// `Etiqueta: valor` con una etiqueta conocida; false si la línea no lo es.
bool _labelLine(
  String content,
  void Function(String, [Color?, FontWeight?]) add,
  ShowdownPalette palette,
) {
  final match = RegExp(r'^(\s*)([A-Za-z][A-Za-z ]*?)(:)(.*)$')
      .firstMatch(content);
  if (match == null) return false;
  final key = match.group(2)!.toLowerCase();
  if (!_keywords.contains(key)) return false;
  add(match.group(1)!);
  add(match.group(2)!, palette.keyword);
  add(':', palette.punctuation);
  final value = match.group(4)!;
  if (_spreadKeywords.contains(key)) {
    _spread(value, add, palette);
  } else if (key == 'ability') {
    add(value, palette.ability);
  } else if (key == 'level') {
    add(value, palette.number);
  } else {
    add(value);
  }
  return true;
}

/// `2 HP / 32 Atk`: cantidades en un color y cada estadística en el suyo.
void _spread(
  String value,
  void Function(String, [Color?, FontWeight?]) add,
  ShowdownPalette palette,
) {
  for (final token in RegExp(
    r'\d+|[A-Za-z][A-Za-z.]*|/|\s+|.',
  ).allMatches(value)) {
    final part = token.group(0)!;
    if (RegExp(r'^\d+$').hasMatch(part)) {
      add(part, palette.number);
    } else if (part == '/') {
      add(part, palette.punctuation);
    } else {
      add(part, _statColor(part));
    }
  }
}

/// `Alegre Nature`: la naturaleza en su color y la palabra final apagada.
bool _natureLine(
  String content,
  void Function(String, [Color?, FontWeight?]) add,
  ShowdownPalette palette,
) {
  final match = RegExp(r'^(\s*)([A-Za-z]+)(\s+Nature)(\s*)$')
      .firstMatch(content);
  if (match == null) return false;
  add(match.group(1)!);
  add(match.group(2)!, palette.nature, FontWeight.w700);
  add(match.group(3)!, palette.keyword);
  add(match.group(4)!);
  return true;
}

/// `Apodo (Especie) (M) @ Objeto`: la especie en negrita, el objeto dorado.
void _speciesLine(
  String content,
  void Function(String, [Color?, FontWeight?]) add,
  ShowdownPalette palette,
) {
  final at = content.indexOf(' @ ');
  final left = at < 0 ? content : content.substring(0, at);
  final gender = RegExp(
    r'(\s+\((?:M|F)\))\s*$',
    caseSensitive: false,
  ).firstMatch(left);
  final name = gender == null ? left : left.substring(0, gender.start);
  add(name, palette.species, FontWeight.w700);
  if (gender != null) add(gender.group(1)!, palette.punctuation);
  if (at >= 0) {
    add(' @ ', palette.punctuation);
    add(content.substring(at + 3), palette.item);
  }
}

/// Campo de texto que se escribe ya resaltado con [highlightShowdown].
class ShowdownTextController extends TextEditingController {
  ShowdownTextController({super.text, this.palette = ShowdownPalette.regi});

  final ShowdownPalette palette;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    // Mientras se compone un carácter (teclados con acentos), el texto se
    // muestra como lo pinta Flutter para no estorbar la edición.
    if (withComposing &&
        value.composing.isValid &&
        !value.composing.isCollapsed) {
      return super.buildTextSpan(
        context: context,
        style: style,
        withComposing: withComposing,
      );
    }
    return TextSpan(
      style: style,
      children: highlightShowdown(text, palette: palette),
    );
  }
}
