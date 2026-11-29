import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/themes/regi_themes.dart';
import '../../../ui/tokens/regi_palette.dart';
import '../../../l10n/l10n.dart';

/// Tema Regi, modo e idioma elegidos por el usuario.
@immutable
class Appearance {
  const Appearance({
    this.variant = RegiThemes.defaultVariant,
    this.mode = ThemeMode.light,
    this.language = 'es',
  });

  final RegiVariant variant;
  final ThemeMode mode;

  /// Código de uno de `AppLocalizations.supportedLocales`.
  final String language;

  Appearance copyWith({
    RegiVariant? variant,
    ThemeMode? mode,
    String? language,
  }) => Appearance(
    variant: variant ?? this.variant,
    mode: mode ?? this.mode,
    language: language ?? this.language,
  );

  @override
  bool operator ==(Object other) =>
      other is Appearance &&
      other.variant == variant &&
      other.mode == mode &&
      other.language == language;

  @override
  int get hashCode => Object.hash(variant, mode, language);
}

const themePreferenceKey = 'theme';
const themeModePreferenceKey = 'theme_mode';
const languagePreferenceKey = 'language';

/// Guarda el tema, el modo y el idioma en `user_preference` y los restaura al
/// abrir la app (RF-TEM-03).
class AppearanceController extends Notifier<Appearance> {
  var _touched = false;

  @override
  Appearance build() {
    _restore();
    return const Appearance();
  }

  Future<void> _restore() async {
    final preferences = ref.read(appDatabaseProvider).preferenceDao;
    final variant = await preferences.getValue(themePreferenceKey);
    final mode = await preferences.getValue(themeModePreferenceKey);
    final language = await preferences.getValue(languagePreferenceKey);
    if (_touched || !ref.mounted) return;
    state = Appearance(
      variant: RegiVariant.values.asNameMap()[variant] ?? state.variant,
      mode: ThemeMode.values.asNameMap()[mode] ?? state.mode,
      language: language ?? state.language,
    );
  }

  void selectVariant(RegiVariant variant) {
    _touched = true;
    state = state.copyWith(variant: variant);
    ref
        .read(appDatabaseProvider)
        .preferenceDao
        .setValue(themePreferenceKey, variant.name);
  }

  void selectMode(ThemeMode mode) {
    _touched = true;
    state = state.copyWith(mode: mode);
    ref
        .read(appDatabaseProvider)
        .preferenceDao
        .setValue(themeModePreferenceKey, mode.name);
  }

  void selectLanguage(String language) {
    _touched = true;
    state = state.copyWith(language: language);
    ref
        .read(appDatabaseProvider)
        .preferenceDao
        .setValue(languagePreferenceKey, language);
  }
}

final appearanceProvider = NotifierProvider<AppearanceController, Appearance>(
  AppearanceController.new,
);

/// Textos del idioma elegido, para lo que se arma sin `BuildContext`.
final l10nProvider = Provider<AppLocalizations>(
  (ref) => lookupAppLocalizations(
    Locale(ref.watch(appearanceProvider.select((a) => a.language))),
  ),
);
