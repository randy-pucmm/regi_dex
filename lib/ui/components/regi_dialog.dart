import 'package:flutter/material.dart';

import '../tokens/regi_colors.dart';

/// Ventana emergente oscura. Sin botón de cierre: el contenido ofrece el suyo y
/// `showDialog` ya cierra al tocar fuera. Si el contenido crece, se desplaza.
/// Lo que devuelva [footer], si se da, queda fijo abajo, siempre visible y a
/// todo el ancho: solo se desplaza el contenido.
class RegiDialog extends StatelessWidget {
  const RegiDialog({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.alignment = Alignment.center,
    this.insetPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 24,
    ),
  });

  final String title;
  final Widget child;

  /// Acción que debe verse siempre, como «Listo» o «Cerrar».
  final Widget? footer;

  final AlignmentGeometry alignment;
  final EdgeInsets insetPadding;

  static const _maxWidth = 420.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shape = BeveledRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: RegiInk.onShellMuted, width: 1.5),
    );
    return Dialog(
      backgroundColor: RegiInk.panel,
      shadowColor: Colors.black,
      elevation: 12,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      alignment: alignment,
      insetPadding: insetPadding,
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: RegiInk.onShell),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      20,
                      20,
                      footer == null ? 20 : 12,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title.toUpperCase(),
                            style: text.headlineSmall?.copyWith(
                              color: RegiInk.onShell,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        child,
                      ],
                    ),
                  ),
                ),
                if (footer case final footer?)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: RegiInk.onShellMuted.withValues(alpha: .5),
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                      child: footer,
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
