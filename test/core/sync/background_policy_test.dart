import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/sync/background_policy.dart';

void main() {
  test('por defecto: datos móviles apagados y lo demás encendido', () {
    const prefs = BackgroundSyncPrefs();
    expect(prefs.allowMobileData, isFalse);
    expect(prefs.sprites, isTrue);
    expect(prefs.artworks, isTrue);
    expect(prefs.pokemonData, isTrue);
  });

  test('con Wi-Fi permite todo lo que esté activado', () {
    const prefs = BackgroundSyncPrefs();
    for (final kind in BackgroundKind.values) {
      expect(prefs.allows(kind, NetworkKind.wifi), isTrue);
    }
  });

  test('con datos móviles apagados bloquea todo en red móvil', () {
    const prefs = BackgroundSyncPrefs();
    for (final kind in BackgroundKind.values) {
      expect(prefs.allows(kind, NetworkKind.mobile), isFalse);
    }
  });

  test('con datos móviles permitidos descarga en red móvil', () {
    const prefs = BackgroundSyncPrefs(allowMobileData: true);
    expect(
      prefs.allows(BackgroundKind.pokemonData, NetworkKind.mobile),
      isTrue,
    );
  });

  test('un tipo apagado no corre ni con Wi-Fi', () {
    const prefs = BackgroundSyncPrefs(artworks: false);
    expect(prefs.allows(BackgroundKind.artworks, NetworkKind.wifi), isFalse);
    expect(prefs.allows(BackgroundKind.sprites, NetworkKind.wifi), isTrue);
  });
}
