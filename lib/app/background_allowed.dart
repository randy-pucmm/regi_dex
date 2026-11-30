import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/sync/background_policy.dart';
import '../features/settings/presentation/background_sync_controller.dart';
import 'providers.dart';

/// Indica si una descarga masiva de [BackgroundKind] puede correr ahora según
/// los interruptores de Ajustes y la red activa. Cambia al tocar un
/// interruptor o al pasar de Wi-Fi a datos móviles, y los servicios de fondo
/// lo observan para arrancar o pausarse.
final backgroundAllowedProvider = Provider.family<bool, BackgroundKind>((
  ref,
  kind,
) {
  final prefs = ref.watch(backgroundSyncProvider);
  final network = ref.watch(
    serviceStatusProvider.select(
      (status) => status.value?.networkKind ?? NetworkKind.none,
    ),
  );
  return prefs.allows(kind, network);
});

/// Lo mismo que [backgroundAllowedProvider] pero calculado en el momento desde
/// los interruptores y la red actual. Los servicios de fondo lo usan dentro de
/// un `ref.listen` de la conectividad: ahí el provider derivado aún puede
/// tener el valor anterior.
bool backgroundAllowedNow(Ref ref, BackgroundKind kind) {
  final network =
      ref.read(serviceStatusProvider).value?.networkKind ?? NetworkKind.none;
  return ref.read(backgroundSyncProvider).allows(kind, network);
}
