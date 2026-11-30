import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/data/gender_rates_source.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';

void main() {
  group('parseGenderRates', () {
    test('lee las tasas por clave de PokéAPI', () {
      final rates = parseGenderRates(
        '{"rates": {"tauros": 0, "porygon2": -1, "snorlax": 1}}',
      );

      expect(rates.ruleFor('tauros').femaleEighths, 0);
      expect(rates.ruleFor('porygon2').hasGender, isFalse);
      expect(rates.ruleFor('snorlax').femaleEighths, 1);
    });

    test('lo que no está se trata como mitad y mitad', () {
      final rates = parseGenderRates('{"rates": {}}');

      expect(rates.ruleFor('garchomp').femaleEighths, 4);
      expect(rates.ruleFor('garchomp').defaultGender, MemberGender.male);
      expect(GenderRates.empty.ruleFor('garchomp').femaleEighths, 4);
    });

    test('resuelve los alias de Champions como las formas de Meowstic', () {
      final rates = parseGenderRates(
        '{"rates": {"meowsticmale": 0, "meowsticfemale": 8}}',
      );

      expect(rates.ruleFor('meowstic').options, [MemberGender.male]);
      expect(rates.ruleFor('meowsticf').options, [MemberGender.female]);
    });

    test('no distingue mayúsculas ni signos del showdownId', () {
      final rates = parseGenderRates('{"rates": {"taurospaldeaaquabreed": 0}}');

      expect(rates.ruleFor('taurospaldeaaqua').options, [MemberGender.male]);
    });

    for (final (name, source) in [
      ('un texto que no es JSON', 'esto no es json'),
      ('un JSON que no es un objeto', '[1, 2]'),
      ('un objeto sin «rates»', '{"otra": {}}'),
      ('«rates» que no es un objeto', '{"rates": [1]}'),
      ('una tasa que no es un entero', '{"rates": {"tauros": "0"}}'),
      ('una tasa decimal', '{"rates": {"tauros": 0.5}}'),
      ('una tasa por encima de 8', '{"rates": {"tauros": 9}}'),
      ('una tasa por debajo de -1', '{"rates": {"tauros": -2}}'),
    ]) {
      test('rechaza $name', () {
        expect(
          () => parseGenderRates(source),
          throwsA(isA<ValidationFailure>()),
        );
      });
    }
  });

  group('el archivo empaquetado', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    late GenderRates rates;

    setUpAll(() async => rates = await GenderRatesSource().load());

    test('se lee una sola vez', () async {
      final source = GenderRatesSource();

      expect(await source.load(), same(await source.load()));
    });

    test('las especies mitad y mitad ofrecen los dos y parten del macho', () {
      for (final id in ['garchomp', 'mimikyu', 'raichualola', 'gardevoir']) {
        expect(rates.ruleFor(id).options, [
          MemberGender.male,
          MemberGender.female,
        ]);
        expect(rates.ruleFor(id).defaultGender, MemberGender.male, reason: id);
      }
    });

    test('las especies con más macho parten del macho y con más hembra, de la '
        'hembra', () {
      // Snorlax: 1 octavo de hembra. Pyroar: 7 octavos de hembra.
      expect(rates.ruleFor('snorlax').defaultGender, MemberGender.male);
      expect(rates.ruleFor('pyroar').defaultGender, MemberGender.female);
      expect(rates.ruleFor('pyroar').options.length, 2);
    });

    test('las que siempre son macho solo ofrecen macho', () {
      for (final id in [
        'tauros',
        'taurospaldeaaqua',
        'hitmonlee',
        'hitmonchan',
      ]) {
        expect(rates.ruleFor(id).options, [MemberGender.male], reason: id);
      }
    });

    test('las que siempre son hembra solo ofrecen hembra', () {
      for (final id in ['floetteeternal', 'salazzle', 'vespiquen', 'blissey']) {
        expect(rates.ruleFor(id).options, [MemberGender.female], reason: id);
      }
    });

    test('las que no tienen género no ofrecen ninguno', () {
      for (final id in ['rotom', 'rotomwash', 'porygon2', 'magnezone']) {
        expect(rates.ruleFor(id).hasGender, isFalse, reason: id);
        expect(rates.ruleFor(id).options, isEmpty, reason: id);
        expect(rates.ruleFor(id).defaultGender, isNull, reason: id);
      }
    });

    test('las formas macho y hembra de Meowstic, Indeedee y Basculegion son de '
        'un solo género', () {
      for (final base in ['meowstic', 'indeedee', 'basculegion']) {
        expect(rates.ruleFor(base).options, [MemberGender.male], reason: base);
        expect(rates.ruleFor('${base}f').options, [
          MemberGender.female,
        ], reason: '${base}f');
      }
    });

    test('una especie desconocida se trata como mitad y mitad', () {
      expect(rates.ruleFor('especieinventada').femaleEighths, 4);
    });
  });
}
