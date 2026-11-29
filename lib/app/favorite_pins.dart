import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/service_status.dart';
import '../core/images/static_sprites.dart';
import '../features/pokemon/domain/pokemon.dart';
import '../features/team_builder/domain/team.dart';
import '../ui/tokens/regi_sprites.dart';
import 'image_providers.dart';
import 'providers.dart';

/// Imágenes que no se pueden perder aunque la caché LRU se llene: sprites y
/// artwork de los [favorites], los sprites de los Regis y los objetos que
/// llevan los miembros de los [teams] guardados.
Set<String> pinnedUrls({
  required Iterable<Pokemon> favorites,
  required Iterable<Team> teams,
}) => {
  for (final pokemon in favorites) ...[?pokemon.spriteUrl, ?pokemon.artworkUrl],
  ...RegiSprites.all,
  for (final team in teams)
    for (final member in team.members) ?itemSpriteUrl(member.item),
};

/// Mantiene fijadas las imágenes de [pinnedUrls]; al volver el servicio baja
/// las pendientes. Es el único que escribe en la carpeta de pines: lo que no
/// esté en el conjunto se borra, así que todo lo que deba fijarse entra aquí.
final favoritePinsProvider = Provider<void>((ref) {
  void pin() {
    final favorites = ref.read(favoritePokemonProvider);
    final teams = ref.read(teamsProvider);
    // Sin los dos datos el conjunto estaría incompleto y se borrarían pines.
    if (favorites == null || teams.isLoading) return;
    final urls = pinnedUrls(
      favorites: favorites,
      teams: teams.value ?? const [],
    );
    unawaited(
      ref
          .read(pinnedImagesProvider)
          .keep(
            urls,
            (url) => ref.read(imageCacheManagerProvider).getSingleFile(url),
          )
          // Sin carpeta de la app no hay dónde fijar; la caché sigue sirviendo.
          .catchError((_) {}),
    );
  }

  ref.listen(favoritePokemonProvider, (_, _) => pin(), fireImmediately: true);
  ref.listen(teamsProvider, (_, _) => pin());
  ref.listen(serviceStatusProvider, (previous, next) {
    final wasOnline = previous?.value?.status == ServiceStatus.online;
    if (next.value?.status == ServiceStatus.online && !wasOnline) pin();
  });
});
