import 'dart:async';

import '../error/failure.dart';

/// Estado de un servicio externo según sus últimas llamadas reales.
enum ApiHealth {
  /// Aún no se ha llamado: no cuenta como fallo.
  unknown,

  /// La última llamada fue bien.
  ok,

  /// La última llamada no pudo llegar al servicio.
  down,
}

/// Salud de Pokémon Champions Battle Data (ADR-008) para el indicador global.
///
/// No hace llamadas propias: `ChampionsRemoteSource` informa cada resultado.
/// Cuenta como caído lo que indica un problema del servicio (red, tiempo,
/// 429 o error de servidor); un 404 de un Pokémon sin datos significa que el
/// servicio responde y cuenta como bueno.
class ChampionsHealth {
  var _current = ApiHealth.unknown;
  Failure? _lastFailure;
  final _controller = StreamController<ApiHealth>.broadcast();

  /// Estado actual.
  ApiHealth get current => _current;

  /// Último fallo que dejó el servicio caído; null si no está caído.
  Failure? get lastFailure => _lastFailure;

  /// Estados: emite el actual al suscribirse y luego cada cambio.
  Stream<ApiHealth> get changes async* {
    yield _current;
    yield* _controller.stream;
  }

  /// Una llamada terminó bien.
  void reportSuccess() => _set(ApiHealth.ok, null);

  /// Una llamada falló con [failure].
  void reportFailure(Failure failure) {
    if (_isNotFound(failure)) {
      _set(ApiHealth.ok, null);
    } else {
      _set(ApiHealth.down, failure);
    }
  }

  /// Vuelve a «desconocido»: un fallo anterior ya no se sabe si sigue vigente
  /// (p. ej. al volver la conexión) hasta que haya otra llamada.
  void reset() => _set(ApiHealth.unknown, null);

  /// Cierra el flujo de estados.
  void dispose() => unawaited(_controller.close());

  void _set(ApiHealth health, Failure? failure) {
    _lastFailure = failure;
    if (health == _current) return;
    _current = health;
    if (!_controller.isClosed) _controller.add(health);
  }

  bool _isNotFound(Failure failure) =>
      failure is ServiceUnavailableFailure && failure.statusCode == 404;
}
