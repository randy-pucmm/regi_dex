import 'dart:async';

/// Llamadas de primer plano en curso: lo que el usuario abrió y espera ver.
///
/// Uso: el código de primer plano envuelve su llamada con `track`; los
/// trabajos de fondo esperan con `idle()` entre lotes para ceder el paso.
class ForegroundActivity {
  var _active = 0;
  final _waiting = <Completer<void>>[];

  /// Hay al menos una llamada de primer plano en curso.
  bool get isBusy => _active > 0;

  /// Ejecuta [action] contándola como actividad de primer plano y devuelve su
  /// resultado; un error se propaga y la cuenta se libera igual.
  Future<T> track<T>(Future<T> Function() action) async {
    _active++;
    try {
      return await action();
    } finally {
      _active--;
      if (_active == 0) {
        final waiting = List.of(_waiting);
        _waiting.clear();
        for (final completer in waiting) {
          completer.complete();
        }
      }
    }
  }

  /// Se completa cuando no hay ninguna llamada de primer plano en curso; si ya
  /// no hay, de inmediato.
  Future<void> idle() {
    if (!isBusy) return Future.value();
    final completer = Completer<void>();
    _waiting.add(completer);
    return completer.future;
  }
}
