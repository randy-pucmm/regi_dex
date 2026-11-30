import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import 'providers.dart';

/// Al volver a primer plano con el servicio caído, lo verifica de nuevo (IND-02).
///
/// Con el teléfono bloqueado o la app en segundo plano la red o el DNS suelen
/// cortarse, y los 5 reintentos con backoff se agotan en menos de un minuto: al
/// volver, el LED seguía en «servicio no disponible» hasta el ping de los 10
/// minutos aunque la red ya funcionara. Si la verificación responde, el monitor
/// pasa a «en línea» y de ahí el catálogo y los reintentos pendientes se
/// retoman solos. No hace nada si el servicio estaba bien. Mientras la app esté
/// abierta basta con observarlo.
final resumeRecheckProvider = Provider<void>((ref) {
  final listener = AppLifecycleListener(
    onResume: () {
      if (!ref.mounted) return;
      final status = ref.read(serviceStatusProvider).value?.status;
      if (status == ServiceStatus.servicioNoDisponible) {
        unawaited(ref.read(connectivityMonitorProvider).checkNow());
      }
    },
  );
  ref.onDispose(listener.dispose);
});
