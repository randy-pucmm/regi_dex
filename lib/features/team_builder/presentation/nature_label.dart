import '../domain/nature.dart';

/// Efecto de [nature] en texto: `+Ataque, −At. Esp.`, o `Neutra` si no
/// cambia ninguna estadística.
String natureEffectLabel(Nature nature) {
  final up = nature.up;
  final down = nature.down;
  if (up == null || down == null) return 'Neutra';
  return '+${up.label}, −${down.label}';
}
