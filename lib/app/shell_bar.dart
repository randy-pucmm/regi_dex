import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Una acción de la barra inferior de la carcasa (junto a «Inicio»).
@immutable
class ShellBarAction {
  const ShellBarAction({
    required this.icon,
    required this.label,
    this.onPressed,
    this.badge,
    this.semanticsLabel,
  });

  final IconData icon;
  final String label;

  /// Null deshabilita la acción.
  final VoidCallback? onPressed;

  /// Número que se dibuja sobre el icono, por ejemplo los filtros activos. Null
  /// o 0 no dibuja nada.
  final int? badge;

  /// Lo que anuncia el lector de pantalla si es distinto de [label].
  final String? semanticsLabel;
}

/// Acciones que la pantalla visible publica en la barra inferior.
@immutable
class ShellBarState {
  const ShellBarState({
    this.left = const [],
    this.right = const [],
    this.homeGuard,
  });

  static const empty = ShellBarState();

  /// A la izquierda de «Inicio», de izquierda a derecha.
  final List<ShellBarAction> left;

  /// A la derecha de «Inicio», de izquierda a derecha.
  final List<ShellBarAction> right;

  /// Si existe, «Inicio» solo navega cuando devuelve true (por ejemplo, tras
  /// confirmar que se descartan cambios sin guardar).
  final Future<bool> Function()? homeGuard;
}

/// Estado de la barra inferior. Solo lo escribe [ShellBarScope].
class ShellBarController extends Notifier<ShellBarState> {
  Object? _owner;

  @override
  ShellBarState build() => ShellBarState.empty;

  /// Publica las acciones de [owner], la pantalla que está a la vista.
  void publish(Object owner, ShellBarState next) {
    _owner = owner;
    state = next;
  }

  /// Quita las acciones de [owner]; si otra pantalla ya publicó las suyas, no
  /// toca nada.
  void clear(Object owner) {
    if (!ref.mounted || _owner != owner) return;
    _owner = null;
    state = ShellBarState.empty;
  }
}

final shellBarProvider = NotifierProvider<ShellBarController, ShellBarState>(
  ShellBarController.new,
);

/// Envuelve una pantalla para publicar sus acciones en la barra inferior de la
/// carcasa mientras esté a la vista.
///
/// Uso: `ShellBarScope(left: [...], right: [...], child: pantalla)`. Las
/// acciones se vuelven a publicar en cada reconstrucción, así que sus
/// `onPressed` siempre ven el estado actual. Solo publica la pantalla que está
/// a la vista (la ruta actual): las que quedan debajo no tocan la barra.
class ShellBarScope extends ConsumerStatefulWidget {
  const ShellBarScope({
    super.key,
    required this.child,
    this.left = const [],
    this.right = const [],
    this.homeGuard,
  });

  final Widget child;
  final List<ShellBarAction> left;
  final List<ShellBarAction> right;
  final Future<bool> Function()? homeGuard;

  @override
  ConsumerState<ShellBarScope> createState() => _ShellBarScopeState();
}

class _ShellBarScopeState extends ConsumerState<ShellBarScope> {
  late final ShellBarController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ref.read(shellBarProvider.notifier);
  }

  @override
  void dispose() {
    // Fuera del desmontaje: no se puede escribir un provider mientras el árbol
    // se está desmontando.
    final controller = _controller;
    Future.microtask(() => controller.clear(this));
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Una pantalla tapada por otra (o por una ventana) no publica: si lo
    // hiciera, al reconstruirse pisaría la barra de la que está a la vista.
    // `ModalRoute.of` reconstruye esta pantalla cuando vuelve a ser la visible.
    if (ModalRoute.of(context)?.isCurrent ?? true) {
      final next = ShellBarState(
        left: widget.left,
        right: widget.right,
        homeGuard: widget.homeGuard,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.publish(this, next);
      });
    }
    return widget.child;
  }
}
