import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/resume_recheck.dart';
import 'package:regi_dex/core/connectivity/connectivity_monitor.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';

import '../core/connectivity/connectivity_fakes.dart';

const _down = ServiceUnavailableFailure(
  'PokéAPI respondió HTTP 503',
  statusCode: 503,
);

/// Contenedor con un monitor real sobre una red y un health-check falsos.
ProviderContainer _container(FakeHealthChecker checker) {
  final container = ProviderContainer(
    overrides: [
      connectivityMonitorProvider.overrideWith((ref) {
        final monitor = ConnectivityMonitor(
          network: FakeNetworkSource(),
          healthChecker: checker,
          calls: const Stream.empty(),
          backoff: BackoffPolicy(jitter: 0),
          log: (_) {},
        );
        unawaited(monitor.start());
        ref.onDispose(monitor.dispose);
        return monitor;
      }),
    ],
  );
  container
    ..listen(serviceStatusProvider, (_, _) {})
    ..read(resumeRecheckProvider);
  return container;
}

ServiceStatus? _status(ProviderContainer container) =>
    container.read(serviceStatusProvider).value?.status;

/// Bloquea y desbloquea el teléfono: la app pasa a segundo plano y vuelve.
void _background(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

void main() {
  testWidgets('al volver a primer plano con el servicio caído lo verifica de '
      'nuevo y vuelve a «en línea»', (tester) async {
    final checker = FakeHealthChecker()..failure = _down;
    final container = _container(checker);
    await tester.pump();
    expect(_status(container), ServiceStatus.servicioNoDisponible);

    // Con el teléfono bloqueado se agotan los 5 reintentos (2+4+8+16+32 s).
    _background(tester);
    await tester.pump(const Duration(seconds: 62));
    final calls = checker.calls;
    expect(calls, 6);
    await tester.pump(const Duration(minutes: 5));
    expect(checker.calls, calls, reason: 'ya no reintenta solo');

    // Al desbloquear la red ya funciona.
    checker.failure = null;
    _resume(tester);
    await tester.pump();
    expect(checker.calls, calls + 1);
    await tester.pump(const Duration(seconds: 2)); // histéresis de 1.5 s
    expect(_status(container), ServiceStatus.online);

    container.dispose();
  });

  testWidgets('si sigue caído al volver, queda caído y retoma los reintentos', (
    tester,
  ) async {
    final checker = FakeHealthChecker()..failure = _down;
    final container = _container(checker);
    await tester.pump();
    _background(tester);
    await tester.pump(const Duration(seconds: 62));
    final calls = checker.calls;

    _resume(tester);
    await tester.pump();

    expect(checker.calls, calls + 1);
    expect(_status(container), ServiceStatus.servicioNoDisponible);
    // La cuenta de reintentos empezó de nuevo: el primero llega a los 2 s.
    await tester.pump(const Duration(seconds: 2));
    expect(checker.calls, calls + 2);

    container.dispose();
  });

  testWidgets('con el servicio bien no gasta ninguna llamada al volver', (
    tester,
  ) async {
    final checker = FakeHealthChecker();
    final container = _container(checker);
    await tester.pump();
    expect(_status(container), ServiceStatus.online);
    final calls = checker.calls;

    _background(tester);
    _resume(tester);
    await tester.pump(const Duration(seconds: 5));

    expect(checker.calls, calls);
    container.dispose();
  });
}
