import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/preference_keys.dart';
import '../../../core/sync/background_policy.dart';

/// Guarda en `user_preference` los interruptores de descarga en segundo plano
/// (Ajustes → Datos) y los restaura al abrir la app. Por defecto: datos móviles
/// apagados y el resto encendido.
class BackgroundSyncController extends Notifier<BackgroundSyncPrefs> {
  var _touched = false;

  @override
  BackgroundSyncPrefs build() {
    _restore();
    return const BackgroundSyncPrefs();
  }

  Future<void> _restore() async {
    final dao = ref.read(appDatabaseProvider).preferenceDao;
    final mobile = await dao.getValue(PreferenceKeys.allowMobileData);
    final sprites = await dao.getValue(PreferenceKeys.backgroundSprites);
    final artworks = await dao.getValue(PreferenceKeys.backgroundArtworks);
    final data = await dao.getValue(PreferenceKeys.backgroundPokemonData);
    if (_touched || !ref.mounted) return;
    bool read(String? raw, bool fallback) => switch (raw) {
      'true' => true,
      'false' => false,
      _ => fallback,
    };
    state = BackgroundSyncPrefs(
      allowMobileData: read(mobile, state.allowMobileData),
      sprites: read(sprites, state.sprites),
      artworks: read(artworks, state.artworks),
      pokemonData: read(data, state.pokemonData),
    );
  }

  void _save(String key, bool value) {
    ref.read(appDatabaseProvider).preferenceDao.setValue(key, '$value');
  }

  /// Cambia el permiso de descargas en segundo plano con datos móviles.
  void setAllowMobileData(bool value) {
    _touched = true;
    state = state.copyWith(allowMobileData: value);
    _save(PreferenceKeys.allowMobileData, value);
  }

  /// Cambia la descarga de sprites en segundo plano.
  void setSprites(bool value) {
    _touched = true;
    state = state.copyWith(sprites: value);
    _save(PreferenceKeys.backgroundSprites, value);
  }

  /// Cambia la descarga de artworks en segundo plano.
  void setArtworks(bool value) {
    _touched = true;
    state = state.copyWith(artworks: value);
    _save(PreferenceKeys.backgroundArtworks, value);
  }

  /// Cambia la sincronización de datos de Pokémon en segundo plano.
  void setPokemonData(bool value) {
    _touched = true;
    state = state.copyWith(pokemonData: value);
    _save(PreferenceKeys.backgroundPokemonData, value);
  }
}

final backgroundSyncProvider =
    NotifierProvider<BackgroundSyncController, BackgroundSyncPrefs>(
      BackgroundSyncController.new,
    );
