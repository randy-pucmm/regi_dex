import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/error/failure.dart';
import '../domain/gender_rule.dart';
import 'champions_mapper.dart';

/// Tasas de género por Pokémon, leídas de `assets/champions/gender_rates.json`
/// (se genera con `tools/gender_rates.mjs`). La clave es el nombre de PokéAPI
/// normalizado; lo que no está se trata como mitad y mitad.
class GenderRates {
  const GenderRates(this._rates);

  /// Sin ninguna tasa: todos los Pokémon salen como mitad y mitad.
  static const empty = GenderRates({});

  final Map<String, int> _rates;

  /// La regla de género del Pokémon con [showdownId] de Champions.
  GenderRule ruleFor(String showdownId) {
    final rate = _rates[pokeApiKeyFor(showdownId)];
    return rate == null ? GenderRule.unknown : GenderRule(rate);
  }
}

/// Lee las tasas de género empaquetadas en la app.
class GenderRatesSource {
  GenderRatesSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// Ruta del archivo dentro de los assets.
  static const assetPath = 'assets/champions/gender_rates.json';

  final AssetBundle _bundle;
  GenderRates? _cached;

  /// Devuelve las tasas; las lee una sola vez. Lanza [ValidationFailure] si el
  /// archivo no cumple el formato esperado.
  Future<GenderRates> load() async =>
      _cached ??= parseGenderRates(await _bundle.loadString(assetPath));
}

/// Valida [source] (el JSON de `gender_rates.json`) y lo convierte en
/// [GenderRates]. Lanza [ValidationFailure] si no es un objeto con `rates`, o si
/// alguna tasa no es un entero de -1 a 8.
GenderRates parseGenderRates(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw ValidationFailure('gender_rates.json no es JSON: ${error.message}');
  }
  final rates = decoded is Map<String, dynamic> ? decoded['rates'] : null;
  if (rates is! Map<String, dynamic>) {
    throw const ValidationFailure('gender_rates.json no trae «rates»');
  }
  return GenderRates({
    for (final MapEntry(:key, :value) in rates.entries)
      key: switch (value) {
        final int rate when rate >= -1 && rate <= 8 => rate,
        _ => throw ValidationFailure(
          'gender_rates.json: tasa inválida en $key',
        ),
      },
  });
}
