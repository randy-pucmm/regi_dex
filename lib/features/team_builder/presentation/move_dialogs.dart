import 'package:flutter/material.dart';

import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/move_tile.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/components/type_icon.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/move_info.dart';
import '../domain/name_key.dart';
import '../domain/usage_suggestions.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';
import '../../pokemon/presentation/pokemon_moves_section.dart'
    show moveCategoryLabel;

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

/// Lo que elige el usuario en [showMovePicker].
typedef MovePick = ({String? move, bool remove});

/// Hoja para elegir un movimiento de [options] (los que el Pokémon aprende y
/// no están ya en el equipo), con buscador y los más usados primero con su
/// porcentaje. Mantener pulsado un movimiento muestra su información sin
/// elegirlo. Con [current] ofrece quitarlo. Devuelve null si se cierra.
Future<MovePick?> showMovePicker(
  BuildContext context, {
  required List<String> options,
  required Map<String, double?> percent,
  required MoveInfoIndex info,
  String? current,
}) => showModalBottomSheet<MovePick>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _MovePicker(
    options: options,
    percent: percent,
    info: info,
    current: current,
  ),
);

/// Los movimientos de [learnable] que se pueden elegir, los más usados
/// primero. Excluye los de [taken] (por nombre normalizado).
List<String> movePickerOptions(
  Iterable<String> learnable, {
  required Set<String> taken,
  required List<UsageEntry> usage,
}) {
  final percent = {for (final u in usage) normalizeName(u.name): u.percentage};
  return [
    for (final move in learnable)
      if (!taken.contains(normalizeName(move))) move,
  ]..sort((a, b) {
    final pa = percent[normalizeName(a)] ?? -1;
    final pb = percent[normalizeName(b)] ?? -1;
    return pb != pa ? pb.compareTo(pa) : a.compareTo(b);
  });
}

class _MovePicker extends StatefulWidget {
  const _MovePicker({
    required this.options,
    required this.percent,
    required this.info,
    required this.current,
  });

  final List<String> options;
  final Map<String, double?> percent;
  final MoveInfoIndex info;
  final String? current;

  @override
  State<_MovePicker> createState() => _MovePickerState();
}

class _MovePickerState extends State<_MovePicker> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final key = normalizeName(_query);
    final shown = [
      for (final move in widget.options)
        if (key.isEmpty || normalizeName(move).contains(key)) move,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                labelText: context.l10n.searchMove,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(context.l10n.movesByUsage, style: text.bodySmall),
                ),
                if (widget.current != null)
                  TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop((move: null, remove: true)),
                    icon: const Icon(Icons.close),
                    label: Text(context.l10n.remove),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(context.l10n.noMoveMatch))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final move = shown[index];
                      final percent = widget.percent[normalizeName(move)];
                      final data = widget.info.of(move);
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: MoveTile(
                          name: move,
                          typeKey: data?.typeKey,
                          typeLabel: moveTypeLabel(data, context.l10n),
                          detail: data == null
                              ? null
                              : moveSummary(data, context.l10n),
                          pp: data?.pp,
                          onTap: () =>
                              Navigator.of(context)
                                  .pop((move: move, remove: false)),
                          onLongPress: () => showMoveInfoDialog(
                            context,
                            name: move,
                            info: data,
                          ),
                          trailing: percent == null
                              ? null
                              : Padding(
                                  padding: const EdgeInsets.only(right: 12),
                                  child: Text(
                                    '${percent.round()} %',
                                    style: const TextStyle(
                                      color: RegiInk.onShell,
                                    ),
                                  ),
                                ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
