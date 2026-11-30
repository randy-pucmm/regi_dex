import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/features/team_builder/data/gender_rates_source.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/presentation/team_draft.dart';

import 'team_builder_test_host.dart';

const _key = (id: null, format: TeamFormat.doubles);

/// Un equipo nuevo en edición con [rates] como tasas de género.
Future<(ProviderContainer, TeamDraftNotifier)> _draft(GenderRates rates) async {
  final container = ProviderContainer(
    overrides: [
      regulationProvider.overrideWith((ref) => Regulation.standard),
      genderRatesProvider.overrideWith((ref) => rates),
      championsRepositoryProvider.overrideWithValue(testChampions()),
    ],
  );
  addTearDown(container.dispose);
  // El borrador se libera si nadie lo escucha.
  container.listen(teamDraftProvider(_key), (_, _) {});
  await container.read(teamDraftProvider(_key).future);
  return (container, container.read(teamDraftProvider(_key).notifier));
}

MemberGender? _gender(ProviderContainer container) => container
    .read(teamDraftProvider(_key))
    .requireValue
    .team
    .members
    .single
    .gender;

void main() {
  test(
    'un Pokémon nuevo parte del género más probable de su especie',
    () async {
      for (final (eighths, expected) in [
        (4, MemberGender.male), // mitad y mitad: macho
        (1, MemberGender.male),
        (0, MemberGender.male),
        (6, MemberGender.female),
        (8, MemberGender.female),
      ]) {
        final (container, draft) = await _draft(
          GenderRates({'garchomp': eighths}),
        );

        await draft.addMember('garchomp', ['Sand Veil']);

        expect(
          _gender(container),
          expected,
          reason: '$eighths octavos de hembra',
        );
      }
    },
  );

  test('sin tasa conocida parte del macho', () async {
    final (container, draft) = await _draft(GenderRates.empty);

    await draft.addMember('garchomp', ['Sand Veil']);

    expect(_gender(container), MemberGender.male);
  });

  test('si la especie no tiene género, el miembro queda sin género', () async {
    final (container, draft) = await _draft(GenderRates({'garchomp': -1}));

    await draft.addMember('garchomp', ['Sand Veil']);

    expect(_gender(container), isNull);
  });

  test('el género por defecto cuenta como un cambio sin guardar', () async {
    final (container, draft) = await _draft(GenderRates.empty);

    await draft.addMember('garchomp', ['Sand Veil']);

    final state = container.read(teamDraftProvider(_key)).requireValue;
    expect(state.dirty, isTrue);
    expect(state.team.members.single.ability, 'Sand Veil');
  });
}
