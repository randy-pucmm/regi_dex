import 'package:flutter/painting.dart';

/// Relación de contraste WCAG 2.x entre dos colores opacos (de 1 a 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

const _nearBlack = Color(0xFF10151A);
const _nearWhite = Color(0xFFFFFFFF);

/// Texto (casi negro o blanco) con mejor contraste sobre [background].
Color readableOn(Color background) =>
    contrastRatio(_nearBlack, background) >=
        contrastRatio(_nearWhite, background)
    ? _nearBlack
    : _nearWhite;

/// [color] aclarado lo justo para que contraste al menos [ratio] con
/// [background] (3:1 es el mínimo de WCAG para bordes de controles). Si ya
/// contrasta, se devuelve igual.
Color lightenForContrast(Color color, Color background, {double ratio = 3}) {
  var result = color;
  for (var step = 1; step <= 20; step++) {
    if (contrastRatio(result, background) >= ratio) return result;
    result = Color.lerp(color, _nearWhite, step / 20)!;
  }
  return result;
}
