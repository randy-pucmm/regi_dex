import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../../team_builder/domain/champions_info.dart';
import '../../../l10n/l10n.dart';

/// «Acerca de»: qué es RegiDex y los créditos de todo lo que usa, incluida la
/// atribución obligatoria de Champions Battle Data (RNF-API-02, RNF-LEG-02).
class AboutAppDialog extends ConsumerWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(championsInfoProvider).value;
    final l10n = context.l10n;
    final date = info == null
        ? l10n.aboutNoChampions
        : l10n.aboutChampionsDate(formatDataDate(info.generatedAt));
    return RegiDialog(
      title: l10n.aboutButton,
      // Fijo abajo: «Cerrar» se ve aunque haya que desplazar los créditos.
      footer: HexChoice(
        label: l10n.close,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          _Section(
            title: 'RegiDex',
            lines: [l10n.aboutSummary, l10n.aboutAuthors],
          ),
          _Section(
            title: l10n.aboutData,
            lines: [l10n.aboutPokeApi],
            extra: [
              Semantics(
                container: true,
                label: '${ChampionsInfo.attributionText}. $date',
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      const Text(ChampionsInfo.attributionText),
                      const SelectableText(ChampionsInfo.attributionUrl),
                      Text(date),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _Section(
            title: l10n.aboutAssets,
            lines: [l10n.aboutSprites, l10n.aboutTypeIcons, l10n.aboutFonts],
          ),
          _Section(title: l10n.aboutNotice, lines: [l10n.aboutTrademarks]),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.lines,
    this.extra = const [],
  });

  final String title;
  final List<String> lines;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Semantics(
          header: true,
          child: Text(
            title.toUpperCase(),
            style: text.labelLarge?.copyWith(
              color: RegiInk.onShellMuted,
              letterSpacing: 2,
            ),
          ),
        ),
        for (final line in lines)
          Text(line, style: text.bodyMedium?.copyWith(color: RegiInk.onShell)),
        ...extra,
      ],
    );
  }
}

/// Muestra «Acerca de».
Future<void> showAboutAppDialog(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const AboutAppDialog());

/// Fecha y hora local de los datos: `27/11/2026 07:35`.
String formatDataDate(DateTime moment) {
  final local = moment.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}
