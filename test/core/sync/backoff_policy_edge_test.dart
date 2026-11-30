// Casos límite de BackoffPolicy (RD-41): parámetros propios, extremos del jitter
// con un azar fijo y números de intento enormes.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';

/// Azar que siempre devuelve [value] en `nextDouble`.
class _FixedRandom implements Random {
  _FixedRandom(this.value);

  final double value;

  @override
  double nextDouble() => value;

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

void main() {
  group('parámetros propios', () {
    test('inicial, factor y tope cambian la escala de esperas', () {
      final policy = BackoffPolicy(
        initial: const Duration(milliseconds: 500),
        factor: 3,
        maxDelay: const Duration(seconds: 10),
        jitter: 0,
      );

      expect(
        [
          for (var attempt = 1; attempt <= 4; attempt++)
            policy.delayFor(attempt),
        ],
        const [
          Duration(milliseconds: 500),
          Duration(milliseconds: 1500),
          Duration(milliseconds: 4500),
          Duration(seconds: 10), // 13,5 s recortado al tope
        ],
      );
    });

    test('maxAttempts cambia cuántos reintentos quedan', () {
      final policy = BackoffPolicy(maxAttempts: 3);

      expect(
        [for (var made = 0; made <= 3; made++) policy.hasAttemptsLeft(made)],
        [true, true, true, false],
      );
      expect(policy.maxAttempts, 3);
    });
  });

  group('extremos del jitter', () {
    Duration delay(double random, int attempt, {double jitter = 0.2}) =>
        BackoffPolicy(
          jitter: jitter,
          random: _FixedRandom(random),
        ).delayFor(attempt);

    test('con el azar en el mínimo la espera es un 20 % menor', () {
      expect(delay(0, 1), const Duration(milliseconds: 1600));
      expect(delay(0, 3), const Duration(milliseconds: 6400));
    });

    test('con el azar en el medio no hay variación', () {
      expect(delay(0.5, 1), const Duration(seconds: 2));
      expect(delay(0.5, 4), const Duration(seconds: 16));
    });

    test('con el azar en el máximo la espera es un 20 % mayor', () {
      expect(delay(1, 1), const Duration(milliseconds: 2400));
      expect(delay(1, 3), const Duration(milliseconds: 9600));
    });

    test('con otro jitter varía en esa proporción', () {
      expect(delay(0, 1, jitter: 0.5), const Duration(seconds: 1));
      expect(delay(1, 1, jitter: 0.5), const Duration(seconds: 3));
    });

    test('el intento 6 llega al tope aunque el jitter lo baje un 20 %', () {
      // Base de 64 s: con el mínimo son 51,2 s y con el máximo se recorta a 60.
      expect(delay(0, 6), const Duration(milliseconds: 51200));
      expect(delay(0.5, 6), const Duration(seconds: 60));
      expect(delay(1, 6), const Duration(seconds: 60));
    });
  });

  test('un número de intento enorme no desborda: queda en el tope', () {
    final policy = BackoffPolicy(random: _FixedRandom(0.5));

    expect(policy.delayFor(2000), const Duration(seconds: 60));
  });
}
