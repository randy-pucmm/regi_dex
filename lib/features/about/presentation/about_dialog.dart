import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../../team_builder/domain/champions_info.dart';

/// «Acerca de»: qué es RegiDex y los créditos de todo lo que usa, incluida la
/// atribución obligatoria de Champions Battle Data (RNF-API-02, RNF-LEG-02).
class AboutAppDialog extends ConsumerWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(championsInfoProvider).value;
    final date = info == null
        ? 'Aún no hay datos de Champions descargados.'
        : 'Datos de Champions del ${formatDataDate(info.generatedAt)}.';
    return RegiDialog(
      title: 'Acerca de',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          const _Section(
            title: 'RegiDex',
            lines: [
              'Enciclopedia Pokémon con Pokédex offline-first, trivia y un '
                  'creador de equipos para Pokémon Champions.',
              'Proyecto académico sin fines de lucro de Randy A. Germosén y '
                  'Rafael J. Ramírez.',
            ],
          ),
          _Section(
            title: 'Datos',
            lines: const ['Datos de Pokémon: PokéAPI (https://pokeapi.co).'],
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
          const _Section(
            title: 'Imágenes y tipografías',
            lines: [
              'Sprites de Pokémon, Regis y objetos: repositorio de sprites de '
                  'PokéAPI.',
              'Iconos de los tipos: «Pokémon type icons», de audreyeyeyeye '
                  '(uso libre).',
              'Tipografías Chakra Petch y Figtree, con licencia SIL OFL.',
            ],
          ),
          const _Section(
            title: 'Aviso',
            lines: [
              'Pokémon y sus nombres son marcas de Nintendo, Game Freak y '
                  'Creatures Inc. RegiDex no está afiliada ni respaldada por '
                  'ellos.',
            ],
          ),
          HexChoice(
            label: 'Cerrar',
            onPressed: () => Navigator.of(context).pop(),
          ),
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
