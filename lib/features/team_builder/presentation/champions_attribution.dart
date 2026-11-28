import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/themes/regi_theme.dart';
import '../domain/champions_info.dart';

/// Pie del Team Builder: atribución obligatoria de Champions Battle Data y la
/// fecha de los datos que se están usando (RF-TB-10, RNF-API-02).
class ChampionsAttribution extends ConsumerWidget {
  const ChampionsAttribution({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = ref.watch(championsInfoProvider).value;
    final text = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: RegiTheme.of(context).onScreen);
    final date = info == null
        ? 'Aún no hay datos descargados.'
        : 'Datos del ${formatDataDate(info.generatedAt)}.';
    return Semantics(
      container: true,
      label: '${ChampionsInfo.attributionText}. $date',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(ChampionsInfo.attributionText, style: text),
              SelectableText(ChampionsInfo.attributionUrl, style: text),
              Text(date, style: text),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fecha y hora local de los datos: `27/11/2026 07:35`.
String formatDataDate(DateTime moment) {
  final local = moment.toLocal();
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}
