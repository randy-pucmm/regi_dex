import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/components/type_icon.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/move_info.dart';
import '../domain/pokemon_move.dart';

/// Nombre de la categoría de un movimiento en el idioma elegido.
String moveCategoryLabel(MoveCategory category, AppLocalizations l10n) =>
    switch (category) {
      MoveCategory.status => l10n.categoryStatus,
      MoveCategory.physical => l10n.categoryPhysical,
      MoveCategory.special => l10n.categorySpecial,
    };

/// Nombre del tipo del movimiento en el idioma elegido.
String? moveTypeLabel(MoveInfo? info, AppLocalizations l10n) {
  final label = info?.typeLabel;
  return label == null ? null : l10n.pick(info?.typeKey ?? label, label);
}

/// `Físico · Pot. 90 · Prec. 100`; vacío si no hay datos.
String moveSummary(MoveInfo info, AppLocalizations l10n) => [
  if (info.category != null) moveCategoryLabel(info.category!, l10n),
  if (info.power != null) l10n.movePower(info.power!),
  if (info.accuracy != null) l10n.moveAccuracy(info.accuracy!),
].join(' · ');

/// Ventana con la información de un movimiento: tipo, categoría, potencia,
/// precisión, PP y prioridad. Lo que no se conoce se muestra como «—».
Future<void> showMoveInfoDialog(
  BuildContext context, {
  required String name,
  required MoveInfo? info,
}) {
  String value(Object? v) => v == null ? '—' : '$v';
  final l10n = context.l10n;
  final category = info?.category;
  final rows = <(String, String)>[
    (l10n.filterType, moveTypeLabel(info, l10n) ?? '—'),
    (
      l10n.moveCategoryLabel,
      category == null ? '—' : moveCategoryLabel(category, l10n),
    ),
    (l10n.movePowerLabel, value(info?.power)),
    (l10n.moveAccuracyLabel, value(info?.accuracy)),
    ('PP', value(info?.pp)),
    (
      l10n.movePriority,
      info?.priority == null ? '—' : _signed(info!.priority!),
    ),
  ];
  return showDialog<void>(
    context: context,
    builder: (context) {
      final text = Theme.of(context).textTheme;
      return RegiDialog(
        title: name,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 12,
              children: [
                TypeIcon(typeKey: info?.typeKey),
                Expanded(
                  child: Text(
                    name,
                    style: text.titleMedium?.copyWith(color: RegiInk.onShell),
                  ),
                ),
              ],
            ),
            for (final (label, text) in rows)
              Semantics(
                container: true,
                excludeSemantics: true,
                label: '$label: $text',
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(color: RegiInk.onShellMuted),
                      ),
                    ),
                    Text(
                      text,
                      style: const TextStyle(
                        color: RegiInk.onShell,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            HexChoice(
              label: l10n.close,
              filled: true,
              selected: true,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      );
    },
  );
}

String _signed(int value) => value > 0 ? '+$value' : '$value';
