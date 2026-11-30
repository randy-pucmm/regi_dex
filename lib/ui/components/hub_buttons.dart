import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../themes/regi_theme.dart';
import '../tokens/regi_colors.dart';
import 'haptic_tap.dart';
import 'hexagon_border.dart';

/// Botón hexagonal de destino de Inicio. Sin [onPressed] queda deshabilitado y
/// en gris. Al tocarlo da un toque háptico leve.
class HexButton extends StatelessWidget {
  const HexButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  static const _pointDepth = 16.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final enabled = onPressed != null;
    final onTap = hapticTap(onPressed);
    final tone = enabled ? color : RegiInk.onShellMuted;
    final shape = HexagonBorder(
      pointAxis: Axis.horizontal,
      depth: _pointDepth,
      side: BorderSide(color: tone, width: 2),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: RegiInk.shell,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: _pointDepth + 6,
                vertical: 8,
              ),
              // heightFactor: que no se estire al alto del contenedor.
              child: Center(
                heightFactor: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label.toUpperCase(),
                    style: text.titleSmall?.copyWith(
                      color: tone,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Hexágono con icono y nombre debajo; [labelColor] debe contrastar con el
/// fondo. Sin [onPressed] queda deshabilitado y en gris. [note] es un texto
/// breve bajo el nombre (por ejemplo, por qué está deshabilitado).
class HexIconButton extends StatelessWidget {
  const HexIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.labelColor,
    required this.onPressed,
    this.note,
  });

  final IconData icon;
  final String label;
  final Color labelColor;
  final VoidCallback? onPressed;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final enabled = onPressed != null;
    final onTap = hapticTap(onPressed);
    final tone = enabled ? RegiInk.onShell : RegiInk.onShellMuted;
    final shape = HexagonBorder(
      pointAxis: Axis.horizontal,
      depth: 15,
      side: BorderSide(color: tone, width: 2),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: note == null ? label : '$label, $note',
      excludeSemantics: true,
      onTap: onTap,
      // Material propio: el `Ink` pinta en el más cercano, que el fondo de
      // Inicio taparía.
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64, minHeight: 64),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Ink(
                  decoration: ShapeDecoration(
                    color: RegiInk.shell,
                    shape: shape,
                  ),
                  width: 68,
                  height: 58,
                  child: Icon(icon, color: tone),
                ),
                const SizedBox(height: 4),
                // Con el texto muy grande el nombre se reduce para caber en el
                // ancho que le toca, sin cortarse.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    style: text.labelSmall?.copyWith(
                      color: labelColor,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .8,
                    ),
                  ),
                ),
                if (note != null)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      note!,
                      maxLines: 1,
                      style: text.labelSmall?.copyWith(color: labelColor),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón octogonal regular de Inicio, sin bordes: [child] arriba (los ojos) y
/// el nombre debajo, dentro del mismo octógono.
class OctagonHubButton extends StatelessWidget {
  const OctagonHubButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = 220,
    this.child,
  });

  final String label;
  final VoidCallback onPressed;

  final double size;
  final Widget? child;

  /// Hace iguales los ocho lados: 1 / (2 + √2) del lado.
  static const chamferRatio = 1 / (2 + math.sqrt2);

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    final text = Theme.of(context).textTheme;
    final shape = BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(size * chamferRatio),
    );
    final onTap = hapticTap(onPressed);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: RegiInk.panel,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            customBorder: shape,
            child: Stack(
              children: [
                if (child != null)
                  Align(alignment: const Alignment(0, -.45), child: child),
                Align(
                  alignment: const Alignment(0, .62),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: size * .12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label.toUpperCase(),
                        style: text.titleLarge?.copyWith(
                          color: regi.onShell,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
