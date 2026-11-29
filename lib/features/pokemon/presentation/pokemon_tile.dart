import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../ui/components/hexagon_border.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/components/type_chip.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../domain/pokemon.dart';
import '../../../l10n/l10n.dart';

class PokemonTile extends StatelessWidget {
  const PokemonTile({
    super.key,
    required this.pokemon,
    required this.cacheManager,
  });

  final Pokemon pokemon;
  final BaseCacheManager cacheManager;

  static const _depth = 18.0;
  static const _favoriteWidth = 48.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final name = _capitalize(pokemon.name);
    final l10n = context.l10n;
    final types = [
      for (final type in pokemon.types) l10n.pick(type.name, type.nameEs),
    ];
    final kinds = types.isEmpty
        ? ''
        : ', ${l10n.tileTypes(types.length, types.join(' ${l10n.and} '))}';
    void open() => context.push(AppRoutes.pokemon(pokemon.id), extra: pokemon);

    final tile = Semantics(
      label: '${l10n.tileSemantics(name, pokemon.id)}$kinds',
      button: true,
      excludeSemantics: true,
      onTap: open,
      child: GestureDetector(
        onTap: open,
        child: DecoratedBox(
          decoration: const ShapeDecoration(
            color: RegiInk.shell,
            shape: HexagonBorder(
              pointAxis: Axis.horizontal,
              depth: _depth,
              side: BorderSide(color: RegiInk.onShellMuted, width: 1.5),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              _depth + 4,
              8,
              _depth + _favoriteWidth,
              8,
            ),
            child: Row(
              spacing: 12,
              children: [
                Hero(
                  tag: PokemonImage.heroTag(pokemon.id),
                  child: PokemonImage(
                    url: pokemon.spriteUrl,
                    size: 56,
                    cacheManager: cacheManager,
                    plateColor: pokemon.types.isEmpty
                        ? null
                        : RegiTypeColors.of(pokemon.types.first.name),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.end,
                        spacing: 8,
                        children: [
                          Text(
                            name,
                            style: text.titleMedium?.copyWith(
                              color: RegiInk.onShell,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l10n.dexNumber(
                              pokemon.id.toString().padLeft(4, '0'),
                            ),
                            style: text.labelSmall?.copyWith(
                              color: RegiInk.onShellMuted,
                            ),
                          ),
                        ],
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
            ),
          ),
        ),
      ),
    );
    // Fuera del nodo de la ficha, para que el lector llegue al corazón.
    return Stack(
      children: [
        tile,
        Positioned(
          right: _depth,
          top: 0,
          bottom: 0,
          child: Center(
            child: FavoriteButton(
              pokemonId: pokemon.id,
              color: RegiInk.onShell,
            ),
          ),
        ),
      ],
    );
  }

  static String _capitalize(String name) =>
      name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}
