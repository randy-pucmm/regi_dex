import 'package:clock/clock.dart';

import '../database/daos/api_call_log_dao.dart';
import '../error/failure.dart';
import 'foreground_activity.dart';

/// Reserva de una llamada a PokéAPI dentro del presupuesto.
class BudgetPermit {
  BudgetPermit._(this._log, this.id);

  final ApiCallLogDao _log;

  /// Id de la fila en `api_call_log`.
  final int id;

  /// Guarda el estado HTTP de la llamada al terminar.
  Future<void> complete(int? httpStatus) => _log.setHttpStatus(id, httpStatus);
}

/// Carril de una llamada: lo que el usuario abre (primer plano) o las descargas
/// masivas que corren solas (segundo plano).
enum BudgetLane { foreground, background }

/// Presupuesto de llamadas a PokéAPI (ADR-005, RNF-API-01): como máximo
/// [limit] por ventana móvil de [window], registradas en `api_call_log` para
/// que sobrevivan a un reinicio. Ante un 429 se pausa hasta `Retry-After`.
///
/// El segundo plano tiene un tope propio ([backgroundLimit] por ventana) y deja
/// [foregroundReserve] llamadas libres para el primer plano; sus filas se
/// registran como `bg:<operación>` y esperan a que no haya llamadas de primer
/// plano en curso ([activity]).
class ApiBudget {
  ApiBudget({
    required this._log,
    this.limit = 90,
    this.window = const Duration(minutes: 60),
    this.retention = const Duration(hours: 24),
    this.backgroundLimit = 30,
    this.foregroundReserve = 30,
    ForegroundActivity? activity,
  }) : activity = activity ?? ForegroundActivity();

  /// Prefijo de la operación de las llamadas de segundo plano en el registro.
  static const backgroundPrefix = 'bg:';

  final ApiCallLogDao _log;

  /// Llamadas de primer plano en curso, para que el fondo ceda el paso.
  final ForegroundActivity activity;

  /// Llamadas máximas de segundo plano por ventana.
  final int backgroundLimit;

  /// Llamadas de la ventana que el segundo plano nunca toca: queda libre solo
  /// para lo que abre el usuario.
  final int foregroundReserve;

  /// Llamadas máximas por ventana (el 90 % del límite de 100 por hora).
  final int limit;

  /// Ventana móvil del presupuesto.
  final Duration window;

  /// Tiempo que se conservan las filas del registro, para inspección.
  final Duration retention;

  DateTime? _pausedUntil;
  Future<void> _tail = Future.value();

  /// Reserva una llamada de [operation] y la registra, o devuelve null si el
  /// presupuesto está agotado o en pausa. Las reservas se serializan, así que
  /// la llamada número [limit] + 1 nunca pasa.
  Future<BudgetPermit?> tryAcquire(
    String operation, {
    BudgetLane lane = BudgetLane.foreground,
  }) => _serialized(() async {
    final now = clock.now();
    if (_isPaused(now)) return null;
    await _log.purgeBefore(now.subtract(retention));
    final since = now.subtract(window);
    final used = await _log.countSince(since);
    final background = lane == BudgetLane.background;
    if (used >= (background ? limit - foregroundReserve : limit)) return null;
    if (background &&
        await _log.countSinceWithPrefix(since, backgroundPrefix) >=
            backgroundLimit) {
      return null;
    }
    final id = await _log.record(
      background ? '$backgroundPrefix$operation' : operation,
      calledAt: now,
    );
    return BudgetPermit._(_log, id);
  });

  /// Ejecuta [call] dentro del presupuesto y registra su estado HTTP.
  /// Lanza [BudgetExhaustedFailure] si no hay cupo; un [RateLimitFailure] de
  /// [call] pausa el presupuesto durante su `retryAfter`. En [lane] fondo
  /// espera antes a que no haya llamadas de primer plano en curso; en primer
  /// plano cuenta la llamada como actividad mientras dura.
  Future<T> guard<T>(
    String operation,
    Future<T> Function() call, {
    BudgetLane lane = BudgetLane.foreground,
  }) async {
    if (lane == BudgetLane.foreground) {
      return activity.track(() => _guarded(operation, call, lane));
    }
    await activity.idle();
    return _guarded(operation, call, lane);
  }

  Future<T> _guarded<T>(
    String operation,
    Future<T> Function() call,
    BudgetLane lane,
  ) async {
    final permit = await tryAcquire(operation, lane: lane);
    if (permit == null) {
      final wait = await timeUntilAvailable(lane: lane);
      throw BudgetExhaustedFailure(
        'Presupuesto de llamadas a PokéAPI agotado (${wait.inSeconds} s para tener cupo)',
        retryAfter: wait,
      );
    }
    try {
      final result = await call();
      await permit.complete(200);
      return result;
    } on RateLimitFailure catch (failure) {
      pauseUntil(clock.now().add(failure.retryAfter));
      await permit.complete(429);
      rethrow;
    } on ServiceUnavailableFailure catch (failure) {
      await permit.complete(failure.statusCode);
      rethrow;
    } catch (_) {
      await permit.complete(null);
      rethrow;
    }
  }

  /// Llamadas hechas dentro de la ventana actual.
  Future<int> used() => _log.countSince(clock.now().subtract(window));

  /// Llamadas de segundo plano hechas dentro de la ventana actual.
  Future<int> backgroundUsed() =>
      _log.countSinceWithPrefix(clock.now().subtract(window), backgroundPrefix);

  /// Tiempo que falta para poder hacer otra llamada en [lane]; cero si ya hay
  /// cupo.
  Future<Duration> timeUntilAvailable({
    BudgetLane lane = BudgetLane.foreground,
  }) async {
    final now = clock.now();
    final paused = _pausedUntil;
    var wait = paused != null && paused.isAfter(now)
        ? paused.difference(now)
        : Duration.zero;
    final since = now.subtract(window);
    final background = lane == BudgetLane.background;

    Future<void> waitForCount(int maximum, {String? prefix}) async {
      final times = await _log.callTimesSince(since, prefix: prefix);
      if (times.length < maximum) return;
      final release = times[times.length - maximum].add(window).difference(now);
      if (release > wait) wait = release;
    }

    await waitForCount(background ? limit - foregroundReserve : limit);
    if (background) {
      await waitForCount(backgroundLimit, prefix: backgroundPrefix);
    }
    return wait.isNegative ? Duration.zero : wait;
  }

  /// Bloquea toda llamada hasta [until] (respuesta 429 con `Retry-After`).
  void pauseUntil(DateTime until) {
    final current = _pausedUntil;
    if (current == null || until.isAfter(current)) _pausedUntil = until;
  }

  bool _isPaused(DateTime now) {
    final paused = _pausedUntil;
    return paused != null && now.isBefore(paused);
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final run = _tail.then((_) => action());
    _tail = run.then<void>((_) {}, onError: (_) {});
    return run;
  }
}
