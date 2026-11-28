import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../core/error/failure.dart';
import '../../pokemon/data/dto/json_reader.dart';
import '../domain/regulation.dart';

/// Lee la regulación empaquetada en `assets/champions/regulation.json`
/// (RF-TB-04..06).
class RegulationSource {
  RegulationSource({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// Ruta del archivo dentro de los assets.
  static const assetPath = 'assets/champions/regulation.json';

  final AssetBundle _bundle;
  Regulation? _cached;

  /// Devuelve la regulación vigente; la lee una sola vez. Lanza
  /// [ValidationFailure] si el archivo no cumple el formato esperado.
  Future<Regulation> load() async =>
      _cached ??= parseRegulation(await _bundle.loadString(assetPath));
}

/// Valida [source] (el JSON de `regulation.json`) y lo convierte en una
/// [Regulation]. Lanza [ValidationFailure] ante un campo ausente, de otro tipo
/// o una cláusula desconocida.
Regulation parseRegulation(String source) {
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (error) {
    throw ValidationFailure('regulation.json no es JSON: ${error.message}');
  }
  if (decoded is! Map<String, dynamic>) {
    throw const ValidationFailure('regulation.json no es un objeto');
  }
  final reader = JsonReader(decoded, 'regulation');
  final points = reader.object('statPoints');
  final bring = reader.object('bring');
  return Regulation(
    id: reader.string('id'),
    level: reader.integer('level'),
    teamSize: reader.integer('teamSize'),
    moveSlots: reader.integer('moveSlots'),
    maxPointsPerStat: points.integer('perStat'),
    maxPointsTotal: points.integer('total'),
    clauses: {for (final name in reader.strings('clauses')) _clauseFor(name)},
    bringSingles: bring.integer('singles'),
    bringDoubles: bring.integer('doubles'),
  );
}

RegulationClause _clauseFor(String name) {
  for (final clause in RegulationClause.values) {
    if (clause.name == name) return clause;
  }
  throw ValidationFailure('regulation.clauses: cláusula desconocida «$name»');
}
