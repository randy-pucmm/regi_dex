import '../domain/nature.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

/// Efecto de [nature] en texto: `+Ataque, −At. Esp.`, o `Neutra` si no
/// cambia ninguna estadística.
String natureEffectLabel(Nature nature, AppLocalizations l10n) {
  final up = nature.up;
  final down = nature.down;
  if (up == null || down == null) return l10n.natureNeutral;
  return '+${battleStatLabel(up, l10n)}, −${battleStatLabel(down, l10n)}';
}
