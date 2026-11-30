import 'package:flutter/material.dart';

import '../tokens/regi_colors.dart';

/// Abre una hoja inferior oscura con el estilo de [RegiDialog]: [title] en
/// mayúsculas y el contenido de [builder], que se desplaza si no cabe. Sube
/// sobre el navegador raíz, así que tapa la barra inferior de la carcasa y la
/// pantalla de debajo sigue siendo la actual. Se cierra al tocar fuera o con
/// `Navigator.pop`. Devuelve lo que se pase a `pop`, o null si se descarta.
Future<T?> showRegiSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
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
  builder: (context) => RegiSheet(title: title, child: builder(context)),
);

/// Contenido de una hoja inferior de Regi. Ocupa como mucho [maxHeightFactor]
/// del alto de la pantalla, para que se siga viendo lo de atrás, y deja sitio al
/// teclado cuando está abierto.
class RegiSheet extends StatelessWidget {
  const RegiSheet({
    super.key,
    required this.title,
    required this.child,
    this.maxHeightFactor = 0.75,
  });

  final String title;
  final Widget child;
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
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
        ),
      ),
    );
  }
}
