import 'team.dart';

/// Qué géneros puede tener una especie y cuál es el más probable, a partir de
/// la tasa de género de PokéAPI: los octavos de hembra (0 a 8), o -1 si no tiene
/// género. Es lo que decide qué ofrece el editor de miembros.
class GenderRule {
  const GenderRule(this.femaleEighths)
    : assert(femaleEighths >= -1 && femaleEighths <= 8);

  /// Especie sin género (Magnezone, Rotom…).
  static const genderless = GenderRule(-1);

  /// Sin dato de la especie: se trata como mitad y mitad, así que se ofrecen
  /// los dos géneros y el macho es el de por defecto.
  static const unknown = GenderRule(4);

  /// Octavos de hembra: 0 es siempre macho, 8 siempre hembra y -1 sin género.
  final int femaleEighths;

  bool get hasGender => femaleEighths >= 0;

  /// Los géneros que puede tener: ninguno si no tiene género, solo el macho con
  /// 0 octavos, solo la hembra con 8 y los dos en el resto.
  List<MemberGender> get options => switch (femaleEighths) {
    -1 => const [],
    0 => const [MemberGender.male],
    8 => const [MemberGender.female],
    _ => const [MemberGender.male, MemberGender.female],
  };

  /// El género de mayor porcentaje; si hay empate, macho. Null si no tiene
  /// género.
  MemberGender? get defaultGender => !hasGender
      ? null
      : femaleEighths > 4
      ? MemberGender.female
      : MemberGender.male;

  /// El género que se muestra para [chosen]: el mismo si la especie puede
  /// tenerlo y, si no (no se eligió o no es posible), el de por defecto. Null si
  /// la especie no tiene género.
  MemberGender? resolve(MemberGender? chosen) =>
      options.contains(chosen) ? chosen : defaultGender;
}
