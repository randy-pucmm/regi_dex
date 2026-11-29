import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/routes.dart';
import '../../../app/shell_bar.dart';
import '../../../core/images/static_sprites.dart';
import '../../../ui/components/cached_sprite.dart';
import '../../../ui/components/move_card.dart';
import '../../../ui/components/stat_value_bar.dart';
import '../../../ui/tokens/stat_value_color.dart';
import '../domain/battle_stat.dart';
import '../domain/stat_calculator.dart';
import 'member_scaffold.dart';
import 'nature_label.dart';
import 'team_draft.dart';

/// Resumen de un miembro (RF-TB-03), en tres secciones separadas: especie,
/// apodo, tipos, objeto y habilidad; movimientos; y estadísticas finales con
/// sus SP y la naturaleza (lo ganado con SP y naturaleza va de otro color).
/// **Nunca se desplaza**: si el contenido no cabe
/// (pantallas bajas o letra muy grande), se reduce. La barra inferior lleva
/// «Pokémon» (apodo, género y shiny) a la izquierda y «Entrenar» a la derecha.
/// [teamId] y [format] identifican el equipo como en `TeamEditorPage`; [slot]
/// es la posición del miembro, desde 1.
class MemberEditorPage extends ConsumerWidget {
  const MemberEditorPage({
    super.key,
    required this.teamId,
    required this.slot,
    this.format,
  });

  final String teamId;
  final int slot;
  final String? format;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = MemberArgs(teamId: teamId, slot: slot, format: format);
    return MemberScaffold(
      args: args,
      left: [
        ShellBarAction(
          icon: Icons.catching_pokemon,
          label: 'Pokémon',
          onPressed: () => context.push(
            AppRoutes.memberPokemon(teamId, slot, format: format),
          ),
        ),
      ],
      right: [
        ShellBarAction(
          icon: Icons.fitness_center,
          label: 'Entrenar',
          onPressed: () =>
              context.push(AppRoutes.memberTrain(teamId, slot, format: format)),
        ),
      ],
      builder: (context, member) => _Summary(member: member),
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.member});

  final MemberContext member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final data = member.member;
    final issues = [
      for (final issue in ref.watch(teamIssuesProvider(member.args.key)))
        if (issue.slot == member.args.slot) issue,
    ];
    final stats = member.pokemon?.stats;
    final finals = stats == null
        ? null
        : finalStats(stats, data.points, data.nature);
    final moves = [
      for (var i = 0; i < member.regulation.moveSlots; i++)
        i < data.moves.length ? data.moves[i] : null,
    ];
    final cache = ref.watch(imageCacheManagerProvider);

    Widget cell(String label, Widget value, {int flex = 2}) => Expanded(
      flex: flex,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelSmall),
          value,
        ],
      ),
    );

    Widget moveCard(String? move) {
      final info = move == null ? null : member.moveInfo.of(move);
      return Expanded(
        child: MoveCard(
          name: move,
          typeKey: info?.typeKey,
          typeLabel: info?.typeLabel,
          pp: info?.pp,
        ),
      );
    }

    final nature = data.nature;
    final remaining = data.points.remaining(member.regulation);

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              cell(
                'Objeto',
                Row(
                  spacing: 6,
                  children: [
                    if (data.item.isNotEmpty)
                      CachedSprite(
                        url: itemSpriteUrl(data.item),
                        size: 28,
                        cacheManager: cache,
                        fallback: const Icon(Icons.circle_outlined, size: 14),
                      ),
                    Expanded(
                      child: Text(
                        data.item.isEmpty ? 'Sin objeto' : data.item,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
              cell(
                'Habilidad',
                Text(
                  data.ability.isEmpty ? 'Sin habilidad' : data.ability,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          for (var i = 0; i < moves.length; i += 2)
            Row(
              spacing: 8,
              children: [
                moveCard(moves[i]),
                if (i + 1 < moves.length)
                  moveCard(moves[i + 1])
                else
                  const Spacer(),
              ],
            ),
          const Divider(height: 1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              cell(
                'Naturaleza',
                Text(
                  nature.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
              ),
              cell(
                'Efecto',
                Text(
                  natureEffectLabel(nature),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                flex: 3,
              ),
            ],
          ),
          Column(
            spacing: 4,
            children: [
              for (final stat in BattleStat.values)
                StatValueBar(
                  label: stat.label,
                  value: finals?[stat] ?? 0,
                  base: stats?[stat],
                  trend: nature.up == stat
                      ? 1
                      : nature.down == stat
                      ? -1
                      : 0,
                  note: 'SP ${data.points[stat]}',
                ),
            ],
          ),
          Row(
            spacing: 6,
            children: [
              const SizedBox.square(
                dimension: 10,
                child: ColoredBox(color: statGainColor),
              ),
              Expanded(
                child: Text(
                  'SP + naturaleza',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall,
                ),
              ),
              Flexible(
                child: Text(
                  'SP restantes: $remaining de ${member.regulation.maxPointsTotal}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall,
                ),
              ),
            ],
          ),
          if (issues.isNotEmpty)
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  const Icon(Icons.error_outline, size: 18),
                  Expanded(
                    child: Text(
                      '${issues.length} '
                      '${issues.length == 1 ? 'problema' : 'problemas'}: '
                      '${issues.first.detail}',
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    // Sin desplazamiento: lo que no cabe se reduce.
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.topCenter,
        child: SizedBox(width: constraints.maxWidth, child: content),
      ),
    );
  }
}
