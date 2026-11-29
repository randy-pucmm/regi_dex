import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/catalog_filters.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_query.dart';
import 'catalog_filter_dialog.dart';
import 'catalog_search.dart';
import 'catalog_search_field.dart';
import 'catalog_state.dart';
import 'pokemon_tile.dart';
import '../../../l10n/l10n.dart';

class CatalogPage extends ConsumerWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void retry() => ref.read(refreshCatalogProvider)().ignore();

    final state = ref.watch(catalogStateProvider);
    final query = ref.watch(catalogQueryProvider);
    // La barra de búsqueda y filtros se queda mientras haya algo activo, aunque
    // la lista se esté recargando, para no perder lo que se está escribiendo.
    final showTools =
        state is CatalogLoaded || state is CatalogNoResults || !query.isDefault;
    final availability = ref.watch(catalogAvailabilityProvider).value;

    return Column(
      children: [
        if (showTools) const _Toolbar(key: ValueKey('catalog-toolbar')),
        if (showTools && query.hasFilters) _ActiveFilters(query: query),
        if (showTools && (availability?.isPartial ?? false))
          _AvailabilityNotice(availability: availability!),
        Expanded(
          child: switch (state) {
            CatalogLoaded(:final pokemon) => PokemonList(
              pokemon: pokemon,
              cacheManager: ref.watch(imageCacheManagerProvider),
            ),
            CatalogNoResults() => _noResults(context.l10n, state, ref),
            CatalogLoading() => _Message(
              title: context.l10n.catalogDownloadingTitle,
              body: context.l10n.catalogDownloadingBody,
            ),
            CatalogEmpty() => _Message(
              title: context.l10n.catalogEmptyTitle,
              body: context.l10n.catalogEmptyBody,
              actionLabel: context.l10n.retry,
              onAction: retry,
            ),
            CatalogError() => _Message(
              title: context.l10n.catalogErrorTitle,
              body: context.l10n.catalogErrorBody,
              actionLabel: context.l10n.retry,
              onAction: retry,
            ),
          },
        ),
      ],
    );
  }

  /// Mensaje de «sin resultados» según haya búsqueda, filtros o ambos.
  Widget _noResults(
    AppLocalizations l10n,
    CatalogNoResults state,
    WidgetRef ref,
  ) {
    final hasSearch = state.search.isNotEmpty;
    if (state.searching) {
      return _Message(
        title: hasSearch ? l10n.searching : l10n.catalogDownloadingTitle,
        body: hasSearch
            ? l10n.searchingRemote(state.search)
            : l10n.resultsArriving,
      );
    }
    final String body;
    if (state.filtered) {
      body = hasSearch
          ? l10n.noMatchFilteredSearch(state.search)
          : l10n.noMatchFiltered;
    } else if (state.offline) {
      body = l10n.noMatchOffline(state.search);
    } else {
      body = l10n.noMatch(state.search);
    }
    return _Message(
      title: l10n.noResults,
      body: body,
      actionLabel: state.filtered ? l10n.clearFilters : null,
      onAction: state.filtered
          ? ref.read(catalogQueryProvider.notifier).clearFilters
          : null,
    );
  }
}

/// Campo de búsqueda y botón de filtros y orden.
class _Toolbar extends ConsumerWidget {
  const _Toolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regi = RegiTheme.of(context);
    final count = ref.watch(
      catalogQueryProvider.select((q) => q.activeFilterCount),
    );
    final ordered = ref.watch(
      catalogQueryProvider.select(
        (q) => q.sort != PokemonSort.number || q.descending,
      ),
    );
    final active = count + (ordered ? 1 : 0);
    final label = context.l10n.filtersActive(active);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            spacing: 8,
            children: [
              const Expanded(
                child: CatalogSearchField(key: ValueKey('catalog-search')),
              ),
              Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                onTap: () => showCatalogFilters(context),
                child: IconButton(
                  tooltip: context.l10n.filtersTitle,
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: 56,
                  ),
                  style: IconButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: regi.frame, width: 1.5),
                    ),
                  ),
                  onPressed: () => showCatalogFilters(context),
                  icon: Badge(
                    isLabelVisible: active > 0,
                    label: Text('$active'),
                    child: Icon(Icons.tune, color: regi.onScreen),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Un chip por cada filtro activo, con su ✕ para quitarlo, y «Limpiar filtros».
class _ActiveFilters extends ConsumerWidget {
  const _ActiveFilters({required this.query});

  final PokemonQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final options =
        ref.watch(filterOptionsProvider).value ?? FilterOptions.empty;
    final controller = ref.read(catalogQueryProvider.notifier);
    final entries = <({FilterCategory category, FilterOption option})>[
      for (final (category, ids, all) in [
        (FilterCategory.types, query.types, options.types),
        (FilterCategory.generations, query.generations, options.generations),
        (FilterCategory.eggGroups, query.eggGroups, options.eggGroups),
        (FilterCategory.abilities, query.abilities, options.abilities),
      ])
        for (final option in all)
          if (ids.contains(option.id)) (category: category, option: option),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final entry in entries)
                InputChip(
                  label: Text(entry.option.label),
                  onDeleted: () =>
                      controller.toggle(entry.category, entry.option.id),
                  deleteButtonTooltipMessage: context.l10n.removeFilter(
                    entry.option.label,
                  ),
                ),
              TextButton(
                onPressed: controller.clearFilters,
                child: Text(context.l10n.clearFilters),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «N de 1025 disponibles sin conexión» cuando el catálogo local es parcial.
class _AvailabilityNotice extends StatelessWidget {
  const _AvailabilityNotice({required this.availability});

  final CatalogAvailability availability;

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    // Solo se construye con el catálogo parcial, así que hay total.
    final text = context.l10n.availableOffline(
      availability.available,
      availability.total!,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Semantics(
          label: text,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.cloud_off_outlined, size: 18, color: regi.onScreen),
              Flexible(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: regi.onScreen),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PokemonList extends StatelessWidget {
  const PokemonList({
    super.key,
    required this.pokemon,
    required this.cacheManager,
  });

  final List<Pokemon> pokemon;
  final BaseCacheManager cacheManager;

  static const _tileWidth = 420.0;
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / _tileWidth).floor().clamp(1, 3);
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: (pokemon.length / columns).ceil(),
          itemBuilder: (context, row) => Padding(
            padding: const EdgeInsets.only(bottom: _gap),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: _gap,
              children: [
                for (var i = row * columns; i < (row + 1) * columns; i++)
                  Expanded(
                    child: i < pokemon.length
                        ? PokemonTile(
                            pokemon: pokemon[i],
                            cacheManager: cacheManager,
                          )
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;

  /// Botón opcional bajo el mensaje; solo se muestra con texto y acción.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: text.titleLarge,
                ),
              ),
              Text(body, textAlign: TextAlign.center, style: text.bodyMedium),
              if (actionLabel != null && onAction != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: SizedBox(
                    width: 200,
                    child: HexButton(
                      label: actionLabel!,
                      color: RegiInk.onShell,
                      onPressed: onAction,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
