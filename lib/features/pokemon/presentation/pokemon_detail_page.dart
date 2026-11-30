import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/shell_bar.dart';
import '../../../ui/components/fit_or_scroll.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/regi_filter_chip.dart';
import '../../../ui/components/regi_sheet.dart';
import '../../../ui/components/stat_bar.dart';
import '../../../ui/components/type_chip.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/contrast.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../domain/pokemon.dart';
import '../domain/pokemon_detail.dart';
import 'pokemon_evolutions_section.dart';
import 'pokemon_matchups_section.dart';
import 'pokemon_moves_section.dart';
import '../../../l10n/l10n.dart';
import '../domain/title_case.dart';
import 'pokemon_card.dart';

class PokemonDetailPage extends ConsumerStatefulWidget {
  const PokemonDetailPage({super.key, required this.id, this.preview});

  final int id;
  final Pokemon? preview;

  @override
  ConsumerState<PokemonDetailPage> createState() => _PokemonDetailPageState();
}

/// Las tres vistas del detalle. «Información» es la principal.
enum _DetailTab { info, battle, moves }

class _PokemonDetailPageState extends ConsumerState<PokemonDetailPage> {
  late var _formId = widget.id;
  var _shiny = false;
  var _female = false;
  var _tab = _DetailTab.info;

  /// Los movimientos se conservan (con su juego, método y página) una vez
  /// abiertos; las otras vistas se reconstruyen al volver a ellas.
  var _movesOpened = false;

  void _select(_DetailTab tab) => setState(() {
    _tab = tab;
    if (tab == _DetailTab.moves) _movesOpened = true;
  });

  /// El botón de la barra inferior que lleva a [tab].
  ShellBarAction _action(_DetailTab tab, {required bool enabled}) {
    final l10n = context.l10n;
    final (icon, label) = switch (tab) {
      _DetailTab.info => (Icons.info_outline, l10n.detailTabInfo),
      _DetailTab.battle => (Icons.shield_outlined, l10n.detailTabBattle),
      _DetailTab.moves => (Icons.flash_on, l10n.moves),
    };
    return ShellBarAction(
      icon: icon,
      label: label,
      onPressed: enabled ? () => _select(tab) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final preview = widget.preview;
    ref.watch(pokemonDetailRefreshProvider(id));
    final base = ref.watch(pokemonDetailProvider(id));
    // Mientras no se descargue la forma elegida se sigue viendo la base.
    var form = base.value;
    var missingForm = false;
    if (_formId != id) {
      final downloaded = ref.watch(pokemonDetailRefreshProvider(_formId)).value;
      final selected = ref.watch(pokemonDetailProvider(_formId)).value;
      form = selected ?? form;
      missingForm = selected == null && downloaded == false;
    }
    final shown =
        form ?? (preview == null ? null : PokemonDetail.preview(preview));
    // La pestaña en la que se está no aparece en la barra: su lugar lo toma
    // «Información», para volver al resumen.
    final enabled = shown != null;
    final (left, right) = switch (_tab) {
      _DetailTab.info => (_DetailTab.battle, _DetailTab.moves),
      _DetailTab.battle => (_DetailTab.info, _DetailTab.moves),
      _DetailTab.moves => (_DetailTab.battle, _DetailTab.info),
    };
    return ShellBarScope(
      left: [_action(left, enabled: enabled)],
      right: [_action(right, enabled: enabled)],
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: context.l10n.back,
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          Expanded(
            child: switch (base) {
              _ when shown != null => _Detail(
                heroId: id,
                detail: shown,
                forms: base.value?.forms ?? const [],
                formId: _formId,
                missingForm: missingForm,
                shiny: _shiny,
                female: _female,
                tab: _tab,
                movesOpened: _movesOpened,
                onForm: (formId) => setState(() => _formId = formId),
                onShiny: () => setState(() => _shiny = !_shiny),
                onGender: () => setState(() => _female = !_female),
              ),
              AsyncData() => _Notice(context.l10n.notInCatalog),
              AsyncError() => _Notice(context.l10n.readFailed),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({
    required this.heroId,
    required this.detail,
    required this.forms,
    required this.formId,
    required this.missingForm,
    required this.shiny,
    required this.female,
    required this.tab,
    required this.movesOpened,
    required this.onForm,
    required this.onShiny,
    required this.onGender,
  });

  final int heroId;
  final PokemonDetail detail;
  final List<PokemonFormRef> forms;
  final int formId;
  final bool missingForm;
  final bool shiny;
  final bool female;
  final _DetailTab tab;
  final bool movesOpened;
  final ValueChanged<int> onForm;
  final VoidCallback onShiny;
  final VoidCallback onGender;

  static const _padding = EdgeInsets.fromLTRB(16, 0, 16, 16);

  /// Movimientos aprovecha todo el alto: márgenes menores, para que quepan las
  /// cinco tarjetas sin desplazarse.
  static const _movesPadding = EdgeInsets.fromLTRB(16, 0, 16, 8);
  static const _movesPanelPadding = EdgeInsets.all(10);

  /// Alto que necesita «Información» con el texto a escala normal: la imagen en
  /// su tamaño mínimo, las acciones, el nombre, los tipos y los botones.
  static const _infoMinHeight = 380.0;

  /// Lado máximo de la imagen; algo menor si hay formas, que añaden un botón.
  static const _artSize = 220.0;
  static const _artSizeWithForms = 190.0;

  /// La imagen que se ve, o null para el artwork de siempre: el de la forma,
  /// con el shiny elegido. Solo la hembra de las especies con aspecto por
  /// género usa otra imagen, porque el artwork oficial no la distingue.
  String? get _image {
    final art = detail.genderArt;
    if (art == null || !female) return shiny ? detail.shinyUrl : null;
    return shiny ? art.femaleShiny : art.female;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pokemon = detail.pokemon;
    final name = _capitalize(pokemon.name);
    final l10n = context.l10n;
    final number = l10n.dexNumber(
      (detail.speciesId ?? pokemon.id).toString().padLeft(4, '0'),
    );

    // PokéAPI no lista movimientos de las Gigamax: usan los de la base.
    final hasMoves = movesOpened
        ? ref
              .watch(pokemonMoveGamesProvider(pokemon.id))
              .value
              ?.games
              .isNotEmpty
        : null;
    final movesId = hasMoves == false ? heroId : pokemon.id;

    return Column(
      children: [
        // Combate y Movimientos llevan fijo arriba de qué Pokémon se habla; solo
        // se desplaza (o pagina) lo que hay debajo.
        if (tab != _DetailTab.info)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: _CompactHeader(
              pokemon: pokemon,
              name: name,
              number: number,
              imageUrl: _image ?? pokemon.artworkUrl ?? pokemon.spriteUrl,
              cacheManager: ref.watch(imageCacheManagerProvider),
            ),
          ),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (tab == _DetailTab.info)
                _info(context, ref, name: name, number: number),
              if (tab == _DetailTab.battle)
                ListView(
                  padding: _padding,
                  children: [
                    _Panel(
                      child: _Section(
                        title: l10n.detailBattleStats,
                        child: _Stats(stats: detail.stats),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _Panel(child: PokemonMatchupsSection(types: pokemon.types)),
                    const SizedBox(height: 12),
                    _Panel(
                      child: _Section(
                        title: l10n.detailAbilities,
                        child: _Abilities(abilities: detail.abilities),
                      ),
                    ),
                  ],
                ),
              if (movesOpened)
                Offstage(
                  offstage: tab != _DetailTab.moves,
                  child: TickerMode(
                    enabled: tab == _DetailTab.moves,
                    child: Padding(
                      padding: _movesPadding,
                      child: _Panel(
                        padding: _movesPanelPadding,
                        child: PokemonMovesSection(
                          key: ValueKey(movesId),
                          pokemonId: movesId,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// «Información», sin desplazarse: la imagen (que se ajusta al alto que
  /// queda), las acciones, el nombre, los tipos y los botones que abren las
  /// hojas de Formas, Datos y Evoluciones.
  Widget _info(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required String number,
  }) {
    final pokemon = detail.pokemon;
    final text = Theme.of(context).textTheme;
    final regi = RegiTheme.of(context);
    final l10n = context.l10n;
    final artwork = pokemon.artworkUrl ?? pokemon.spriteUrl;
    final art = detail.genderArt;
    final shownFemale = female && art != null;
    final image = _image;
    final hasForms = forms.length > 1;
    final maxArt = hasForms ? _artSizeWithForms : _artSize;
    final cacheManager = ref.watch(imageCacheManagerProvider);
    final noEvolution = switch (ref.watch(
      pokemonEvolutionsProvider(pokemon.id),
    )) {
      AsyncData(value: final chain?) => !chain.evolves,
      _ => false,
    };

    Widget artworkAt(double size) => Hero(
      tag: PokemonImage.heroTag(heroId),
      child: PokemonImage(
        url: image ?? artwork,
        size: size,
        label: [
          name,
          if (shownFemale) l10n.female,
          if (shiny) 'shiny',
        ].join(' '),
        cacheManager: cacheManager,
        plateColor: pokemon.types.isEmpty
            ? null
            : RegiTypeColors.of(pokemon.types.first.name),
      ),
    );

    return FitOrScroll(
      minHeight: _infoMinHeight,
      builder: (context, bounded) => Padding(
        padding: _padding,
        child: Column(
          children: [
            if (bounded)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Center(
                    child: artworkAt(
                      math.max(
                        0,
                        math.min(maxArt, math.min(box.maxHeight, box.maxWidth)),
                      ),
                    ),
                  ),
                ),
              )
            else
              Center(child: artworkAt(maxArt * .7)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FavoriteButton(pokemonId: heroId),
                IconButton(
                  tooltip: shiny ? l10n.showNormal : l10n.showShiny,
                  isSelected: shiny,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  selectedIcon: const Icon(Icons.auto_awesome),
                  onPressed: detail.shinyUrl == null ? null : onShiny,
                ),
                if (art != null)
                  IconButton(
                    tooltip: female ? l10n.showMale : l10n.showFemale,
                    isSelected: female,
                    icon: const Icon(Icons.male),
                    selectedIcon: const Icon(Icons.female),
                    onPressed: onGender,
                  ),
                IconButton(
                  tooltip: l10n.share,
                  icon: const Icon(Icons.share),
                  onPressed: () => showPokemonCard(
                    context,
                    detail: detail,
                    name: name,
                    number: number,
                    imageUrl: image ?? artwork,
                  ),
                ),
              ],
            ),
            Text(number, textAlign: TextAlign.center, style: text.labelMedium),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: text.headlineMedium,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              children: [
                for (final type in pokemon.types)
                  TypeChip(
                    typeKey: type.name,
                    label: l10n.pick(type.name, type.nameEs),
                  ),
              ],
            ),
            if (missingForm)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  l10n.formNeedsConnection,
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: regi.onScreen),
                ),
              ),
            const SizedBox(height: 12),
            // Cada botón toma una parte igual del ancho: con el texto grande los
            // nombres se reducen en vez de desbordar.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                if (hasForms)
                  Expanded(
                    child: HexIconButton(
                      icon: Icons.auto_awesome_motion_outlined,
                      label: l10n.detailForms,
                      labelColor: readableOn(regi.screen),
                      note: forms
                          .where((form) => form.id == formId)
                          .firstOrNull
                          ?.label,
                      onPressed: () => _openForms(context),
                    ),
                  ),
                Expanded(
                  child: HexIconButton(
                    icon: Icons.straighten,
                    label: l10n.detailData,
                    labelColor: readableOn(regi.screen),
                    onPressed: () => _openData(context),
                  ),
                ),
                Expanded(
                  child: HexIconButton(
                    icon: Icons.account_tree_outlined,
                    label: l10n.evolutions,
                    labelColor: readableOn(regi.screen),
                    note: noEvolution ? l10n.doesNotEvolve : null,
                    onPressed: noEvolution
                        ? null
                        : () => _openEvolutions(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Hoja para elegir la forma: la base y las regionales, y las demás de la
  /// región elegida (otras, Mega, Gigamax y disfraces).
  void _openForms(BuildContext context) => showRegiSheet<void>(
    context,
    title: context.l10n.detailForms,
    builder: (sheet) => _FormsPanel(
      forms: forms,
      formId: formId,
      onForm: (id) {
        Navigator.of(sheet).pop();
        onForm(id);
      },
    ),
  );

  /// Hoja con la altura, el peso y los grupos huevo.
  void _openData(BuildContext context) => showRegiSheet<void>(
    context,
    title: context.l10n.detailData,
    builder: (_) => _Profile(detail: detail),
  );

  /// Hoja con la línea evolutiva.
  void _openEvolutions(BuildContext context) => showRegiSheet<void>(
    context,
    title: context.l10n.evolutions,
    builder: (_) => PokemonEvolutionsSection(
      pokemonId: detail.pokemon.id,
      showTitle: false,
      inSheet: true,
    ),
  );
}

/// Encabezado reducido de «Combate» y «Movimientos», fijo arriba: imagen,
/// número, nombre y tipos, para no perder de qué Pokémon se habla.
class _CompactHeader extends StatelessWidget {
  const _CompactHeader({
    required this.pokemon,
    required this.name,
    required this.number,
    required this.imageUrl,
    required this.cacheManager,
  });

  final Pokemon pokemon;
  final String name;
  final String number;
  final String? imageUrl;
  final BaseCacheManager cacheManager;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    return Row(
      spacing: 12,
      children: [
        PokemonImage(
          url: imageUrl,
          size: 52,
          label: name,
          cacheManager: cacheManager,
          plateColor: pokemon.types.isEmpty
              ? null
              : RegiTypeColors.of(pokemon.types.first.name),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '$number  ', style: text.labelMedium),
                    TextSpan(text: name, style: text.titleLarge),
                  ],
                ),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final type in pokemon.types)
                    TypeChip(
                      typeKey: type.name,
                      label: l10n.pick(type.name, type.nameEs),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Una sección de una tarjeta, con su título.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: regi.onShell),
        ),
        child,
      ],
    );
  }
}

/// Contenido de la hoja de Formas. Arriba, la forma base y las regionales; debajo,
/// las demás formas de la región elegida en grupos: otras, Megaevoluciones,
/// Gigamax y disfraces. Elegir una la cambia y cierra la hoja.
class _FormsPanel extends StatelessWidget {
  const _FormsPanel({
    required this.forms,
    required this.formId,
    required this.onForm,
  });

  final List<PokemonFormRef> forms;
  final int formId;
  final ValueChanged<int> onForm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bases = <String?, PokemonFormRef>{};
    for (final form in forms) {
      bases.putIfAbsent(form.region, () => form);
    }
    final region = forms.where((f) => f.id == formId).firstOrNull?.region;
    final base = bases[region] ?? forms.first;
    final others = [
      for (final form in forms)
        if (form.region == region && form != base) form,
    ];
    List<PokemonFormRef> where(bool Function(PokemonFormRef form) test) => [
      for (final form in others)
        if (test(form)) form,
    ];
    final groups = [
      (l10n.formsOther, where((f) => !f.isCostume && !f.isMega && !f.isGmax)),
      (l10n.formsMega, where((f) => f.isMega)),
      (l10n.formsGigantamax, where((f) => f.isGmax)),
      (l10n.costumes, where((f) => f.isCostume)),
    ];

    Widget chips(Iterable<PokemonFormRef> options) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final form in options)
          RegiFilterChip(
            label: form.label,
            selected: form.id == formId,
            onTap: () => onForm(form.id),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        chips(bases.values),
        for (final (title, options) in groups)
          if (options.isNotEmpty) ...[
            const SizedBox(height: 20),
            Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: RegiInk.onShellMuted, letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 10),
            chips(options),
          ],
      ],
    );
  }
}

/// Tarjeta oscura: los textos y las barras de las secciones están pensados
/// para fondo oscuro.
class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.padding = const EdgeInsets.all(14)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: RegiInk.shell,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: RegiInk.onShellMuted),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class _Profile extends StatelessWidget {
  const _Profile({required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final eggGroups = l10n.localeName == 'es'
        ? detail.eggGroups.map(_capitalize).join(', ')
        : detail.eggGroupSlugs.map(titleCase).join(', ');
    // PokéAPI da decímetros y hectogramos; 0 es que aún no se descargó.
    String measure(int tenths, String unit) => tenths == 0
        ? '—'
        : '${(tenths / 10).toStringAsFixed(1).replaceAll('.', l10n.decimalSeparator)} $unit';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        for (final (label, value) in [
          (l10n.height, measure(detail.height, 'm')),
          (l10n.weight, measure(detail.weight, 'kg')),
          (l10n.eggGroups, eggGroups.isEmpty ? '—' : eggGroups),
        ])
          Expanded(
            child: Semantics(
              container: true,
              child: Column(
                children: [
                  Text(
                    label,
                    style: text.labelSmall?.copyWith(
                      color: RegiInk.onShellMuted,
                    ),
                  ),
                  Text(
                    value,
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(color: RegiInk.onShell),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Las seis estadísticas base en dos columnas que se reparten el ancho, con un
/// hueco entre ellas para que sus barras no se toquen.
class _Stats extends StatelessWidget {
  const _Stats({required this.stats});

  final Map<int, int> stats;

  static const _columns = 2;

  /// Espacio entre las dos columnas y entre filas.
  static const _columnGap = 24.0;
  static const _rowGap = 12.0;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) {
      return _Notice(context.l10n.statsNeedConnection);
    }
    const all = RegiStat.values;
    return Column(
      spacing: _rowGap,
      children: [
        for (var first = 0; first < all.length; first += _columns)
          Row(
            spacing: _columnGap,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = first; i < first + _columns; i++)
                Expanded(
                  child: i < all.length
                      ? StatBar(
                          stat: all[i],
                          value: stats[all[i].index + 1] ?? 0,
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}

class _Abilities extends StatelessWidget {
  const _Abilities({required this.abilities});

  final List<PokemonAbilityRef> abilities;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (final ability in abilities)
          Semantics(
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_capitalize(context.l10n.pick(ability.name, ability.nameEs))}'
                  '${ability.isHidden ? ' · ${context.l10n.hiddenAbility}' : ''}',
                  style: text.titleSmall?.copyWith(color: RegiInk.onShell),
                ),
                if (ability.summary != null)
                  Text(
                    ability.summary!,
                    style: text.bodySmall?.copyWith(
                      color: RegiInk.onShellMuted,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: RegiInk.onShellMuted),
      ),
    ),
  );
}

String _capitalize(String name) =>
    name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
