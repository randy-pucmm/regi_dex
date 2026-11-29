import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../ui/components/hexagon_border.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/champions_pokemon.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';

/// Nombre del formato para mostrar.
String teamFormatLabel(TeamFormat format) => switch (format) {
  TeamFormat.singles => 'Singles',
  TeamFormat.doubles => 'Dobles',
};

/// Acciones del menú de un equipo.
enum TeamAction { duplicate, export, delete }

/// Ficha de un equipo en la lista: nombre, formato, miembros y un menú de
/// acciones. Tocarla abre el editor.
class TeamTile extends StatelessWidget {
  const TeamTile({
    super.key,
    required this.team,
    required this.pool,
    required this.cacheManager,
    required this.onOpen,
    required this.onAction,
    required this.maxMembers,
  });

  final Team team;

  /// Plantel por `showdownId`, para los nombres y las imágenes.
  final Map<String, ChampionsPokemon> pool;
  final BaseCacheManager cacheManager;
  final VoidCallback onOpen;
  final void Function(TeamAction action) onAction;
  final int maxMembers;

  static const _depth = 18.0;
  static const _menuWidth = 48.0;

  /// Alto de cada casilla de Pokémon y separación entre casillas.
  static const slotSize = 30.0;
  static const slotGap = 4.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final count = team.members.length;
    final name = team.name.isEmpty ? 'Sin nombre' : team.name;
    final summary =
        '${teamFormatLabel(team.format)} · $count de $maxMembers Pokémon';
    final members = [
      for (final member in team.members)
        pool[member.showdownId]?.name ?? member.showdownId,
    ];

    final tile = Semantics(
      button: true,
      excludeSemantics: true,
      label:
          '$name, $summary${members.isEmpty ? '' : ': ${members.join(', ')}'}',
      onTap: onOpen,
      child: GestureDetector(
        onTap: onOpen,
        behavior: HitTestBehavior.opaque,
        // Ocupa todo el ancho; el menú «⋮» queda dentro de la ficha.
        child: SizedBox(
          width: double.infinity,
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
                _depth + _menuWidth,
                8,
              ),
              // Misma estructura en todas las fichas (nombre y resumen de una
              // sola línea, siempre todas las casillas): todas miden igual.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      color: RegiInk.onShell,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                      color: RegiInk.onShellMuted,
                    ),
                  ),
                  Row(
                    spacing: slotGap,
                    children: [
                      for (var slot = 0; slot < maxMembers; slot++)
                        slot < team.members.length
                            ? PokemonImage(
                                url: pool[team.members[slot].showdownId]
                                    ?.spriteUrl,
                                size: slotSize,
                                cacheManager: cacheManager,
                                label:
                                    pool[team.members[slot].showdownId]?.name,
                              )
                            : const EmptyTeamSlot(size: slotSize),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Stack(
      children: [
        tile,
        Positioned(
          right: _depth - 6,
          top: 0,
          bottom: 0,
          child: Center(
            child: PopupMenuButton<TeamAction>(
              tooltip: 'Acciones de $name',
              iconColor: RegiInk.onShell,
              style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
              onSelected: onAction,
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: TeamAction.duplicate,
                  child: Text('Duplicar'),
                ),
                PopupMenuItem(
                  value: TeamAction.export,
                  child: Text('Exportar'),
                ),
                PopupMenuItem(
                  value: TeamAction.delete,
                  child: Text('Eliminar'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Casilla de un Pokémon que aún no está en el equipo: el contorno de su placa.
class EmptyTeamSlot extends StatelessWidget {
  const EmptyTeamSlot({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size * .866,
      height: size,
      child: const DecoratedBox(
        decoration: ShapeDecoration(
          shape: HexagonBorder(
            side: BorderSide(color: RegiInk.onShellMuted, width: 1),
          ),
        ),
      ),
    ),
  );
}
