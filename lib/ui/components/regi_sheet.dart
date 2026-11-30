import 'package:flutter/material.dart';

import '../tokens/regi_colors.dart';

/// Abre una hoja inferior oscura con el estilo de [RegiDialog]: [title] en
/// mayúsculas y el contenido de [builder], que se desplaza si no cabe. Lo que
/// devuelva [footerBuilder], si se da, queda fijo abajo y siempre visible: solo
/// se desplaza el contenido. Sube sobre el navegador raíz, así que tapa la
/// barra inferior de la carcasa y la pantalla de debajo sigue siendo la actual.
/// Se cierra al tocar fuera o con `Navigator.pop`. Devuelve lo que se pase a
/// `pop`, o null si se descarta.
Future<T?> showRegiSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  WidgetBuilder? footerBuilder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: RegiInk.panel,
  barrierColor: Colors.black38,
  clipBehavior: Clip.antiAlias,
  shape: BeveledRectangleBorder(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
    side: const BorderSide(color: RegiInk.onShellMuted, width: 1.5),
  ),
  constraints: const BoxConstraints(maxWidth: RegiSheet.maxWidth),
  builder: (context) => RegiSheet(
    title: title,
    footer: footerBuilder?.call(context),
    child: builder(context),
  ),
);

/// Contenido de una hoja inferior de Regi. Ocupa como mucho [maxHeightFactor]
/// del alto de la pantalla, para que se siga viendo lo de atrás, y deja sitio al
/// teclado cuando está abierto. El [footer] queda fijo bajo el contenido, que es
/// lo único que se desplaza.
class RegiSheet extends StatelessWidget {
  const RegiSheet({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.maxHeightFactor = 0.75,
  });

  final String title;
  final Widget child;

  /// Acciones que deben verse siempre, como «Listo».
  final Widget? footer;
  final double maxHeightFactor;

  static const maxWidth = 560.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Semantics(
        scopesRoute: true,
        namesRoute: true,
        explicitChildNodes: true,
        label: title,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: media.size.height * maxHeightFactor,
          ),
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
                      // Con el teclado abierto ya no hay barra de gestos debajo.
                      padding: EdgeInsets.fromLTRB(
                        20,
                        12,
                        20,
                        16 +
                            (media.viewInsets.bottom > 0
                                ? 0
                                : media.padding.bottom),
                      ),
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
