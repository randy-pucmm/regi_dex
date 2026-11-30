import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/pokemon/presentation/pokemon_evolutions_section.dart';
import 'package:regi_dex/features/pokemon/domain/evolution_chain.dart';
import 'package:regi_dex/l10n/l10n.dart';
import 'package:regi_dex/features/team_builder/domain/team_issue.dart';
import 'package:regi_dex/features/team_builder/presentation/team_texts.dart';

void main() {
  final es = lookupAppLocalizations(const Locale('es'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('los nombres de PokéAPI salen en el idioma elegido', () {
    expect(es.pick('rock', 'Roca'), 'Roca');
    expect(en.pick('rock', 'Roca'), 'Rock');
  });

  test('los problemas del equipo se traducen con su miembro', () {
    const issue = MissingAbility(slot: 2, subject: 'Garchomp');

    expect(
      teamIssueMessage(issue, en),
      'Member 2 (Garchomp): No ability chosen.',
    );
  });

  test('las condiciones de evolución se traducen', () {
    const step = EvolutionStep(trigger: 'level-up', minLevel: 16);

    expect(evolutionStepLabel(step, es), 'Nv. 16');
    expect(evolutionStepLabel(step, en), 'Lv. 16');
  });
}
