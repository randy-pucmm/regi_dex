import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/connectivity/champions_health.dart';
import 'package:regi_dex/core/error/failure.dart';

void main() {
  late ChampionsHealth health;

  setUp(() => health = ChampionsHealth());
  tearDown(() => health.dispose());

  test('empieza desconocido: no cuenta como fallo', () {
    expect(health.current, ApiHealth.unknown);
    expect(health.lastFailure, isNull);
  });

  test('una llamada buena lo deja en ok', () {
    health.reportSuccess();
    expect(health.current, ApiHealth.ok);
  });

  test('un fallo de red, tiempo, 429 o servidor lo deja caído', () {
    for (final failure in <Failure>[
      const NetworkFailure(),
      const TimeoutFailure(),
      const RateLimitFailure('429', retryAfter: Duration(seconds: 60)),
      const ServiceUnavailableFailure('caída', statusCode: 503),
    ]) {
      health.reportSuccess();
      health.reportFailure(failure);
      expect(health.current, ApiHealth.down, reason: '$failure');
      expect(health.lastFailure, failure);
    }
  });

  test('un 404 de un Pokémon sin datos significa que el servicio responde', () {
    health.reportFailure(const NetworkFailure());
    health.reportFailure(
      const ServiceUnavailableFailure('sin datos', statusCode: 404),
    );

    expect(health.current, ApiHealth.ok);
    expect(health.lastFailure, isNull);
  });

  test('reset() lo devuelve a desconocido', () {
    health.reportFailure(const NetworkFailure());

    health.reset();

    expect(health.current, ApiHealth.unknown);
    expect(health.lastFailure, isNull);
  });

  test('se recupera con la siguiente llamada buena', () {
    health.reportFailure(const NetworkFailure());
    health.reportSuccess();

    expect(health.current, ApiHealth.ok);
    expect(health.lastFailure, isNull);
  });

  test('emite el estado actual al suscribirse y solo los cambios', () async {
    final seen = <ApiHealth>[];
    final subscription = health.changes.listen(seen.add);
    await pumpEventQueue();

    health.reportSuccess();
    health.reportSuccess(); // sin cambio
    health.reportFailure(const NetworkFailure());
    await pumpEventQueue();

    expect(seen, [ApiHealth.unknown, ApiHealth.ok, ApiHealth.down]);
    await subscription.cancel();
  });
}
