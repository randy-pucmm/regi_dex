import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/features/team_builder/domain/gender_rule.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';

void main() {
  group('géneros que ofrece', () {
    test('sin género no ofrece ninguno', () {
      expect(GenderRule.genderless.hasGender, isFalse);
      expect(GenderRule.genderless.options, isEmpty);
    });

    test('0 octavos de hembra es siempre macho: solo macho', () {
      expect(const GenderRule(0).options, [MemberGender.male]);
    });

    test('8 octavos de hembra es siempre hembra: solo hembra', () {
      expect(const GenderRule(8).options, [MemberGender.female]);
    });

    test('con cualquier otra tasa ofrece macho y hembra, en ese orden', () {
      for (final eighths in [1, 2, 3, 4, 5, 6, 7]) {
        expect(GenderRule(eighths).options, [
          MemberGender.male,
          MemberGender.female,
        ], reason: '$eighths octavos de hembra');
      }
    });

    test('sin dato es mitad y mitad', () {
      expect(GenderRule.unknown.options, [
        MemberGender.male,
        MemberGender.female,
      ]);
      expect(GenderRule.unknown.defaultGender, MemberGender.male);
    });
  });

  group('género por defecto', () {
    test('el de mayor porcentaje', () {
      expect(const GenderRule(0).defaultGender, MemberGender.male);
      expect(const GenderRule(1).defaultGender, MemberGender.male);
      expect(const GenderRule(3).defaultGender, MemberGender.male);
      expect(const GenderRule(5).defaultGender, MemberGender.female);
      expect(const GenderRule(7).defaultGender, MemberGender.female);
      expect(const GenderRule(8).defaultGender, MemberGender.female);
    });

    test('si hay empate, macho', () {
      expect(const GenderRule(4).defaultGender, MemberGender.male);
    });

    test('sin género no hay ninguno', () {
      expect(GenderRule.genderless.defaultGender, isNull);
    });
  });

  group('género que se muestra', () {
    test('el elegido, si la especie puede tenerlo', () {
      expect(
        const GenderRule(4).resolve(MemberGender.female),
        MemberGender.female,
      );
      expect(const GenderRule(4).resolve(MemberGender.male), MemberGender.male);
      expect(const GenderRule(6).resolve(MemberGender.male), MemberGender.male);
    });

    test('si no eligió, el de por defecto', () {
      expect(const GenderRule(4).resolve(null), MemberGender.male);
      expect(const GenderRule(6).resolve(null), MemberGender.female);
    });

    test('si eligió uno imposible, el posible', () {
      expect(
        const GenderRule(0).resolve(MemberGender.female),
        MemberGender.male,
      );
      expect(
        const GenderRule(8).resolve(MemberGender.male),
        MemberGender.female,
      );
    });

    test('sin género, ninguno, aunque haya uno guardado', () {
      expect(GenderRule.genderless.resolve(null), isNull);
      expect(GenderRule.genderless.resolve(MemberGender.male), isNull);
    });
  });

  test('una tasa fuera de -1 a 8 no es válida', () {
    expect(() => GenderRule(9), throwsA(isA<AssertionError>()));
    expect(() => GenderRule(-2), throwsA(isA<AssertionError>()));
  });
}
