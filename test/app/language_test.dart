import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/pokemon/presentation/pokemon_evolutions_section.dart';
import 'package:regi_dex/features/pokemon/domain/evolution_chain.dart';
import 'package:regi_dex/l10n/l10n.dart';

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('los nombres de PokéAPI salen en el idioma elegido', () {
    expect(es.pick('rock', 'Roca'), 'Roca');
    expect(en.pick('rock', 'Roca'), 'Rock');
  });

  test('las condiciones de evolución se traducen', () {
    const step = EvolutionStep(trigger: 'level-up', minLevel: 16);

    expect(evolutionStepLabel(step, es), 'Nv. 16');
    expect(evolutionStepLabel(step, en), 'Lv. 16');
  });
}
