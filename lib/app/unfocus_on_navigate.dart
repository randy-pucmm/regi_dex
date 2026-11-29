import 'package:flutter/widgets.dart';

/// Cierra el teclado cada vez que cambia la pantalla, la ventana o la hoja que
/// se muestra, para que nunca se abra solo al entrar en una vista. También
/// evita que, al cerrar una ventana, el foco vuelva al campo anterior y reabra
/// el teclado.
///
/// Uso: un observador por navegador (`GoRouter.observers` y
/// `ShellRoute.observers`); un mismo observador no puede estar en dos.
class UnfocusOnNavigate extends NavigatorObserver {
  void _unfocus() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusManager.instance.primaryFocus?.unfocus();
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _unfocus();

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _unfocus();

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _unfocus();

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _unfocus();
}
