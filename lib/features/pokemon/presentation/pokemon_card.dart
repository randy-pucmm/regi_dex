import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../l10n/l10n.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/components/stat_bar.dart';
import '../../../ui/components/type_chip.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/contrast.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/pokemon_detail.dart';
import '../domain/title_case.dart';

/// Muestra la Pokémon Card y la comparte como imagen (RF-COM-01).
Future<void> showPokemonCard(
  BuildContext context, {
  required PokemonDetail detail,
  required String name,
  required String number,
  required String? imageUrl,
}) => showDialog<void>(
  context: context,
  builder: (_) => _CardDialog(
    detail: detail,
    name: name,
    number: number,
    imageUrl: imageUrl,
  ),
);

class _CardDialog extends ConsumerStatefulWidget {
  const _CardDialog({
    required this.detail,
    required this.name,
    required this.number,
    required this.imageUrl,
  });

  final PokemonDetail detail;
  final String name;
  final String number;
  final String? imageUrl;

  @override
  ConsumerState<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends ConsumerState<_CardDialog> {
  final _boundary = GlobalKey();

  Future<void> _share() async {
    final l10n = context.l10n;
    final share = ref.read(shareImageProvider);
    final types = [
      for (final type in widget.detail.pokemon.types)
        titleCase(l10n.pick(type.name, type.nameEs)),
    ].join('/');
    final boundary =
        _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    await share(
      data!.buffer.asUint8List(),
      'regidex-${widget.detail.pokemon.name}.png',
      l10n.shareText(widget.name, widget.number, types),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RegiDialog(
      title: 'Pokémon Card',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: RepaintBoundary(
              key: _boundary,
              // La imagen compartida no depende del tamaño de texto del aparato.
              child: MediaQuery.withNoTextScaling(
                child: _PokemonCard(
                  detail: widget.detail,
                  name: widget.name,
                  number: widget.number,
                  imageUrl: widget.imageUrl,
                ),
              ),
            ),
          ),
          HexChoice(label: context.l10n.share, onPressed: _share),
          HexChoice(
            label: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _PokemonCard extends ConsumerWidget {
  const _PokemonCard({
    required this.detail,
    required this.name,
    required this.number,
    required this.imageUrl,
  });

  final PokemonDetail detail;
  final String name;
  final String number;
  final String? imageUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final types = detail.pokemon.types;
    final onFrame = readableOn(regi.frame);

    return SizedBox(
      width: 320,
      child: ColoredBox(
        color: regi.frame,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: regi.screen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Text(
                        number,
                        style: text.labelMedium?.copyWith(color: regi.onScreen),
                      ),
                      Text(
                        name,
                        style: text.headlineMedium?.copyWith(
                          color: regi.onScreen,
                        ),
                      ),
                      PokemonImage(
                        url: imageUrl,
                        size: 200,
                        cacheManager: ref.watch(imageCacheManagerProvider),
                        label: name,
                        plateColor: types.isEmpty
                            ? null
                            : RegiTypeColors.of(types.first.name),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final type in types)
                            TypeChip(
                              typeKey: type.name,
                              label: context.l10n.pick(type.name, type.nameEs),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (detail.stats.isNotEmpty)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: RegiInk.shell,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Wrap(
                      alignment: WrapAlignment.spaceEvenly,
                      runSpacing: 10,
                      children: [
                        for (final stat in RegiStat.values)
                          SizedBox(
                            width: 92,
                            child: StatBar(
                              stat: stat,
                              value: detail.stats[stat.index + 1] ?? 0,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              Text(
                'RegiDex',
                style: text.titleSmall?.copyWith(
                  color: onFrame,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
