import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/type_icon.dart';
import '../../../ui/components/pokemon_image.dart';
import '../domain/champions_pokemon.dart';
import '../domain/team.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

/// Encabezado de las vistas de un miembro: su imagen, sus tipos, el apodo
/// sobre la especie y su género (el que eligió o, si no eligió, el más probable
/// de la especie). Un ✨ marca a los shiny.
class MemberHeader extends ConsumerWidget {
  const MemberHeader({
    super.key,
    required this.member,
    required this.pokemon,
    required this.cacheManager,
    this.imageSize = 52,
  });

  final TeamMember member;
  final ChampionsPokemon? pokemon;
  final BaseCacheManager cacheManager;
  final double imageSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final l10n = context.l10n;
    final species = pokemon?.name ?? member.showdownId;
    final hasNick = member.nickname.isNotEmpty;
    final gender = ref
        .watch(genderRuleProvider(member.showdownId))
        .resolve(member.gender);
    final spoken = [
      if (hasNick) member.nickname,
      species,
      if (gender != null) genderLabel(gender, l10n),
      if (member.shiny) l10n.shinySpoken,
      if (pokemon != null)
        l10n.memberTypes(pokemon!.types.join(' ${l10n.and} ')),
    ].join(', ');
    return Semantics(
      header: true,
      container: true,
      excludeSemantics: true,
      label: spoken,
      child: Row(
        spacing: 10,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              PokemonImage(
                url: pokemon?.spriteUrl,
                size: imageSize,
                cacheManager: cacheManager,
              ),
              if (member.shiny)
                const Positioned(
                  right: -4,
                  top: -4,
                  child: Icon(Icons.auto_awesome, size: 18),
                ),
            ],
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: 6,
                  children: [
                    Flexible(
                      child: Text(
                        hasNick ? member.nickname : species,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleLarge,
                      ),
                    ),
                    if (gender != null) Icon(genderIcon(gender), size: 20),
                  ],
                ),
                if (hasNick)
                  Text(
                    species,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium,
                  ),
                if (pokemon != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      spacing: 4,
                      children: [
                        for (final type in pokemon!.types)
                          TypeIcon(typeKey: type.toLowerCase(), size: 22),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
