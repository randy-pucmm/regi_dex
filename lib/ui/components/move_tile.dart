import 'package:flutter/material.dart';

import '../tokens/contrast.dart';
import '../tokens/regi_colors.dart';
import '../tokens/regi_type_icons.dart';
import 'hexagon_border.dart';

/// Fila de un movimiento al estilo de Pokémon Champions, adaptada a pantalla
/// vertical y al tema Regi: placa hexagonal del color de su tipo con su icono,
/// el nombre, un resumen y los PP. Con [onTap] es un botón de al menos 48 dp;
/// [trailing] va al final (por ejemplo, un botón de quitar).
class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.name,
    this.typeKey,
    this.typeLabel,
    this.detail,
    this.pp,
    this.trailing,
    this.onTap,
  });

  final String name;

  /// Clave del tipo en PokéAPI (`fire`); null si no se conoce.
  final String? typeKey;

  /// Nombre del tipo para el lector de pantalla (`Fuego`).
  final String? typeLabel;

  /// Texto bajo el nombre, por ejemplo categoría, potencia y precisión.
  final String? detail;
  final int? pp;
  final Widget? trailing;
  final VoidCallback? onTap;

  static const _depth = 14.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = RegiTypeColors.of(typeKey ?? '');
    final spoken = [
      name,
      if (typeLabel != null) 'tipo $typeLabel',
      if (pp != null) 'PP $pp',
      if (detail != null && detail!.isNotEmpty) detail!,
    ].join(', ');

    // Con el texto muy grande, los PP bajan al detalle para dejarle ancho al
    // nombre.
    final compact = MediaQuery.textScalerOf(context).scale(16) > 24;
    final body = Row(
      spacing: 12,
      children: [
        _TypeBadge(color: color, icon: RegiTypeIcons.of(typeKey)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                name,
                style: text.titleMedium?.copyWith(
                  color: RegiInk.onShell,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (typeLabel != null)
                Text(
                  typeLabel!.toUpperCase(),
                  style: text.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8,
                  ),
                ),
              if (detail != null && detail!.isNotEmpty)
                Text(
                  detail!,
                  style: text.labelSmall?.copyWith(color: RegiInk.onShellMuted),
                ),
              if (compact && pp != null)
                Text(
                  'PP $pp',
                  style: text.labelMedium?.copyWith(
                    color: RegiInk.onShell,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        if (!compact && pp != null) _PpCapsule(pp: pp!),
      ],
    );

    final info = Semantics(
      container: true,
      excludeSemantics: true,
      button: onTap != null,
      label: spoken,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: body,
        ),
      ),
    );

    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: RegiInk.shell,
        shape: HexagonBorder(
          pointAxis: Axis.horizontal,
          depth: _depth,
          side: BorderSide(color: RegiInk.onShellMuted, width: 1.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _depth + 2,
          6,
          trailing == null ? _depth + 8 : 2,
          6,
        ),
        child: Row(
          children: [
            Expanded(child: info),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Placa hexagonal con el icono del tipo.
class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: color,
      shape: const HexagonBorder(
        side: BorderSide(color: RegiInk.onShell, width: 1.5),
      ),
    ),
    child: SizedBox(
      width: 44,
      height: 50,
      child: Icon(icon, size: 26, color: readableOn(color)),
    ),
  );
}

/// Los PP del movimiento, en una cápsula como en Champions.
class _PpCapsule extends StatelessWidget {
  const _PpCapsule({required this.pp});

  final int pp;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: RegiInk.onShellMuted, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'PP',
              style: text.labelSmall?.copyWith(color: RegiInk.onShellMuted),
            ),
            Text(
              '$pp',
              style: text.titleMedium?.copyWith(
                color: RegiInk.onShell,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
