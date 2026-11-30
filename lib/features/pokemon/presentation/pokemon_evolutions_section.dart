import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/themes/regi_theme.dart';
import '../domain/evolution_chain.dart';
import '../../../l10n/l10n.dart';

String evolutionStepLabel(EvolutionStep step, AppLocalizations l10n) {
  final item = step.itemName;
  final parts = [
    if (step.minLevel != null) l10n.evolutionLevel(step.minLevel!),
    if (step.minHappiness != null) l10n.evolutionHappiness(step.minHappiness!),
    if (item != null) l10n.evolutionItem(item.replaceAll('-', ' ')),
    if (step.trigger == 'trade') l10n.evolutionTrade,
    if (step.timeOfDay == 'day') l10n.evolutionDay,
    if (step.timeOfDay == 'night') l10n.evolutionNight,
  ];
  if (parts.isEmpty) {
    return step.trigger == 'level-up' ? l10n.evolutionLevelUp : '';
  }
  return parts.join(' · ');
}

/// Las condiciones alternativas, sin repetir.
String evolutionRequirement(EvolutionNode node, AppLocalizations l10n) => node
    .steps
    .map((step) => evolutionStepLabel(step, l10n))
    .where((label) => label.isNotEmpty)
    .toSet()
    .join(' ${l10n.evolutionOr} ');

class PokemonEvolutionsSection extends ConsumerWidget {
  const PokemonEvolutionsSection({
    super.key,
    required this.pokemonId,
    this.showTitle = true,
    this.inSheet = false,
  });

  final int pokemonId;

  /// Muestra el título «Evoluciones»; la hoja que lo contiene ya lo lleva.
  final bool showTitle;

  /// Está dentro de una hoja inferior: al abrir otro Pokémon la hoja se cierra
  /// primero para que no quede encima de la pantalla nueva.
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final muted = text.bodySmall?.copyWith(color: regi.onShellMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        if (showTitle)
          Text(
            context.l10n.evolutions,
            style: text.titleSmall?.copyWith(color: regi.onShell),
          ),
        switch (ref.watch(pokemonEvolutionsProvider(pokemonId))) {
          AsyncData(value: final chain?) when !chain.evolves => Text(
            context.l10n.doesNotEvolve,
            style: muted,
          ),
          AsyncData(value: final chain?) => Column(
            spacing: 8,
            children: [
              for (final (node, depth) in chain.flattened)
                _NodeTile(
                  node: node,
                  depth: depth,
                  isCurrent: node.species.id == chain.currentSpeciesId,
                  inSheet: inSheet,
                ),
            ],
          ),
          AsyncData() => Text(
            context.l10n.evolutionsNeedConnection,
            style: muted,
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ],
    );
  }
}

class _NodeTile extends ConsumerWidget {
  const _NodeTile({
    required this.node,
    required this.depth,
    required this.isCurrent,
    required this.inSheet,
  });

  final EvolutionNode node;
  final int depth;
  final bool isCurrent;
  final bool inSheet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final species = node.species;
    final requirement = evolutionRequirement(node, context.l10n);

    return Padding(
      padding: EdgeInsets.only(left: depth * 20.0),
      child: Semantics(
        button: !isCurrent,
        selected: isCurrent,
        label: requirement.isEmpty
            ? species.displayName
            : context.l10n.evolvesBy(species.displayName, requirement),
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: isCurrent
              ? null
              : () {
                  final router = GoRouter.of(context);
                  if (inSheet) Navigator.of(context).pop();
                  router.push(AppRoutes.pokemon(species.id));
                },
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isCurrent ? regi.accent : regi.onShellMuted,
                width: isCurrent ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                spacing: 12,
                children: [
                  PokemonImage(
                    url: species.spriteUrl,
                    size: 56,
                    cacheManager: ref.watch(imageCacheManagerProvider),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          species.displayName,
                          style: text.titleSmall?.copyWith(color: regi.onShell),
                        ),
                        if (requirement.isNotEmpty)
                          Text(
                            requirement,
                            style: text.bodySmall?.copyWith(
                              color: regi.onShellMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
