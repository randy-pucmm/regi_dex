import 'package:flutter/material.dart';

const _low = Color(0xFFE5484D);
const _mid = Color(0xFFF5C542);
const _high = Color(0xFF3FBF6A);

/// Color del tramo de una barra que se ha ganado con SP y naturaleza. Es azul
/// para que no se confunda con la escala de rojo a verde.
const statGainColor = Color(0xFF3B8EEA);

/// Color de una estadística según su valor: rojo en 0, amarillo hacia la mitad
/// y verde en [max]. Es progresivo: dos valores cercanos tienen colores
/// parecidos. Los valores fuera de 0..[max] se llevan al extremo.
Color statValueColor(num value, {num max = 255}) {
  final t = (value / max).clamp(0.0, 1.0).toDouble();
  return t < .5
      ? Color.lerp(_low, _mid, t * 2)!
      : Color.lerp(_mid, _high, (t - .5) * 2)!;
}
