import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/image_providers.dart';
import '../../../ui/components/cached_sprite.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/themes/regi_theme.dart';
import '../../../ui/tokens/contrast.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../../../ui/tokens/regi_palette.dart';
import '../../../ui/tokens/regi_sprites.dart';
import '../debug/api_outage.dart';
import 'appearance_controller.dart';
import 'background_sync_controller.dart';
import '../../../l10n/l10n.dart';

/// Ajustes en una ventana bajo la cabecera, para ver el cambio de tema en vivo.
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  /// Alto de la cabecera de la carcasa, sin contar la barra de estado.
  static const _headerHeight = 136.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appearance = ref.watch(appearanceProvider);
    final controller = ref.read(appearanceProvider.notifier);
    final background = ref.watch(backgroundSyncProvider);
    final backgroundController = ref.read(backgroundSyncProvider.notifier);
    final top = MediaQuery.paddingOf(context).top + _headerHeight;

    return RegiDialog(
      title: context.l10n.settings,
      alignment: Alignment.topCenter,
      insetPadding: EdgeInsets.fromLTRB(20, top, 20, 16),
      // Fijo abajo y a todo el ancho: solo se desplazan los ajustes.
      footer: HexChoice(
        label: context.l10n.done,
        onPressed: () => Navigator.of(context).pop(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionLabel(context.l10n.settingsTheme),
          const SizedBox(height: 10),
          GridView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 92,
            ),
            children: [
              for (final variant in RegiVariant.values)
                HexChoice(
                  label: variant.displayName,
                  selected: appearance.variant == variant,
                  vertical: true,
                  // El borde lleva el color del tema, aclarado lo justo para
                  // verse sobre el fondo oscuro de la ventana.
                  accent: lightenForContrast(
                    RegiTheme.forVariant(
                      variant,
                      Theme.of(context).brightness,
                    ).frame,
                    RegiInk.panel,
                  ),
                  // El sprite del Regi; mientras carga, o sin red ni copia en
                  // el dispositivo, la muestra del borde del tema en el modo
                  // actual.
                  leading: CachedSprite(
                    url: RegiSprites.urlOf(variant),
                    size: 40,
                    cacheManager: ref.watch(imageCacheManagerProvider),
                    fallback: _Swatch(
                      RegiTheme.forVariant(
                        variant,
                        Theme.of(context).brightness,
                      ).frame,
                    ),
                  ),
                  onPressed: () => controller.selectVariant(variant),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionLabel(context.l10n.settingsMode),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: HexChoice(
                  label: context.l10n.settingsLight,
                  filled: true,
                  selected: appearance.mode == ThemeMode.light,
                  onPressed: () => controller.selectMode(ThemeMode.light),
                ),
              ),
              Expanded(
                child: HexChoice(
                  label: context.l10n.settingsDark,
                  filled: true,
                  selected: appearance.mode == ThemeMode.dark,
                  onPressed: () => controller.selectMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionLabel(context.l10n.settingsLanguage),
          const SizedBox(height: 10),
          Row(
            spacing: 8,
            children: [
              // Cada idioma se nombra a sí mismo: no se traducen.
              for (final (code, name) in const [
                ('es', 'Español'),
                ('en', 'English'),
              ])
                Expanded(
                  child: HexChoice(
                    label: name,
                    filled: true,
                    selected: appearance.language == code,
                    onPressed: () => controller.selectLanguage(code),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionLabel(context.l10n.settingsData),
          const SizedBox(height: 10),
          // Interruptores de las descargas en segundo plano.
          for (final (label, value, onChanged) in [
            (
              context.l10n.settingsMobileData,
              background.allowMobileData,
              backgroundController.setAllowMobileData,
            ),
            (
              context.l10n.settingsBgSprites,
              background.sprites,
              backgroundController.setSprites,
            ),
            (
              context.l10n.settingsBgArtworks,
              background.artworks,
              backgroundController.setArtworks,
            ),
            (
              context.l10n.settingsBgPokemonData,
              background.pokemonData,
              backgroundController.setPokemonData,
            ),
          ]) ...[
            HexChoice(
              label: label,
              multiple: true,
              selected: value,
              onPressed: () => onChanged(!value),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),
          HexChoice(
            label: context.l10n.settingsClearImages,
            onPressed: () => _clearImages(context, ref),
          ),
          const SizedBox(height: 8),
          const _CacheSize(),
          if (!kReleaseMode) ...[
            const SizedBox(height: 22),
            _SectionLabel(context.l10n.settingsDebug),
            const SizedBox(height: 10),
            HexChoice(
              label: context.l10n.settingsSimulateOutage,
              multiple: true,
              selected: ref.watch(apiOutageProvider),
              onPressed: ref.read(apiOutageProvider.notifier).toggle,
            ),
          ],
        ],
      ),
    );
  }
}

/// Pide confirmación y, si el usuario acepta, vacía la caché de imágenes y lo
/// avisa. Las fijadas de favoritos están en otra carpeta y no se tocan (ADR-004).
Future<void> _clearImages(BuildContext context, WidgetRef ref) async {
  // Los MB que la pantalla ya muestra; vacía solo mientras aún se calculan.
  final size = _megabytes(
    ref.read(imageCacheSizeProvider).value ?? 0,
    Localizations.localeOf(context).toString(),
  );
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => RegiDialog(
      title: context.l10n.settingsClearImagesTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            context.l10n.settingsClearImagesConfirm(size),
            style: const TextStyle(color: RegiInk.onShell),
          ),
          HexChoice(
            label: context.l10n.settingsClearImagesAction,
            filled: true,
            selected: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          HexChoice(
            label: context.l10n.cancel,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  if (confirmed != true) return;

  await ref.read(imageCacheManagerProvider).emptyCache();
  PaintingBinding.instance.imageCache.clear();
  ref.invalidate(imageCacheSizeProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.settingsImagesCleared)));
  }
}

/// Los MB de [bytes] con un decimal y la coma o el punto del idioma [locale].
String _megabytes(int bytes, String locale) {
  final value = NumberFormat('0.0', locale).format(bytes / (1024 * 1024));
  return '$value MB';
}

/// Cuántos MB hay en la caché de imágenes, bajo el botón que la borra.
class _CacheSize extends ConsumerWidget {
  const _CacheSize();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(imageCacheSizeProvider);
    final bytes = size.value;
    final text = bytes != null
        ? context.l10n.settingsImagesSize(
            _megabytes(bytes, Localizations.localeOf(context).toString()),
          )
        : size.hasError
        ? '—'
        : context.l10n.settingsImagesSizeLoading;
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: RegiInk.onShellMuted),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: RegiInk.onShellMuted, letterSpacing: 2),
      ),
    );
  }
}

/// Muestra de color con aro blanco para verse sobre fondo oscuro.
class _Swatch extends StatelessWidget {
  const _Swatch(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: RegiInk.onShell, width: 1.5),
      ),
      child: const SizedBox.square(dimension: 18),
    );
  }
}

/// Sin oscurecer el fondo, para ver el cambio mientras se elige.
Future<void> showSettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    barrierLabel: context.l10n.close,
    builder: (context) => const SettingsDialog(),
  );
}
