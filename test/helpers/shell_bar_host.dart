import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:regi_dex/app/shell_bar.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';

/// La pantalla [page] con la barra inferior de la carcasa, como en la app: las
/// acciones que publica con `ShellBarScope` salen a los lados de «Inicio». Con
/// [homeLocation], «Inicio» navega a esa ruta (hace falta un `GoRouter`).
///
/// Con [nested], la pantalla vive en un Navigator propio, como en la carcasa de
/// la app (`ShellRoute`): una hoja o ventana que sube por el navegador raíz no
/// la deja de ser la ruta actual, así que sigue publicando en la barra.
Widget shellBarFrame(
  Widget page, {
  String? homeLocation,
  bool nested = false,
}) => Scaffold(
  body: Column(
    children: [
      Expanded(
        child: nested
            ? Navigator(
                onGenerateRoute: (_) =>
                    MaterialPageRoute<void>(builder: (_) => page),
              )
            : page,
      ),
      TestBottomBar(homeLocation: homeLocation),
    ],
  ),
);

/// Barra inferior de prueba: dibuja lo que hay en `shellBarProvider`, igual que
/// `AppShell` pero sin cabecera ni enrutador propio.
class TestBottomBar extends ConsumerWidget {
  const TestBottomBar({super.key, this.homeLocation});

  final String? homeLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bar = ref.watch(shellBarProvider);
    Widget button(ShellBarAction action) => ShellBarButton(
      icon: action.icon,
      label: action.label,
      onPressed: action.onPressed,
      badge: action.badge,
      semanticsLabel: action.semanticsLabel,
    );
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: ShellBottomBar(
        home: ShellHomeButton(
          onPressed: () async {
            final guard = bar.homeGuard;
            if (guard != null && !await guard()) return;
            final location = homeLocation;
            if (location != null && context.mounted) context.go(location);
          },
        ),
        left: [for (final action in bar.left) button(action)],
        right: [for (final action in bar.right) button(action)],
      ),
    );
  }
}
