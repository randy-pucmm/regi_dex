import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/settings/presentation/appearance_controller.dart';
import '../ui/themes/regi_themes.dart';
import 'catalog_auto_sync.dart';
import 'favorite_pins.dart';
import 'artwork_auto_sync.dart';
import 'champions_auto_sync.dart';
import 'detail_bulk_auto_sync.dart';
import 'image_auto_sync.dart';
import 'integrity_auto_sync.dart';
import 'providers.dart';
import 'resume_recheck.dart';
import 'router.dart';
import 'static_image_auto_sync.dart';
import 'sync_retry.dart';
import '../l10n/l10n.dart';

/// Raíz de la aplicación: `MaterialApp.router` con el router del provider y el
/// tema Regi, el modo y el idioma que el usuario eligió en Ajustes.
/// Mantiene vivos el monitor de conectividad, la sincronización automática
/// del catálogo, la descarga de imágenes, la verificación de integridad y los
/// reintentos de lo que falló mientras la app esté abierta; y vuelve a
/// verificar el servicio al volver a primer plano si estaba caído.
class RegiDexApp extends ConsumerWidget {
  const RegiDexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(connectivityMonitorProvider);
    ref.watch(catalogAutoSyncProvider);
    ref.watch(imageAutoSyncProvider);
    ref.watch(artworkAutoSyncProvider);
    ref.watch(detailBulkAutoSyncProvider);
    ref.watch(championsAutoSyncProvider);
    ref.watch(staticImageAutoSyncProvider);
    ref.watch(integrityAutoSyncProvider);
    ref.watch(syncRetryProvider);
    ref.watch(resumeRecheckProvider);
    ref.watch(favoritePinsProvider);
    final appearance = ref.watch(appearanceProvider);
    return MaterialApp.router(
      title: 'RegiDex',
      theme: RegiThemes.build(appearance.variant, Brightness.light),
      darkTheme: RegiThemes.build(appearance.variant, Brightness.dark),
      themeMode: appearance.mode,
      locale: Locale(appearance.language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
