import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:file/file.dart' as fs;
import 'package:file/local.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/favorite_pins.dart';
import 'package:regi_dex/app/image_providers.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/images/pinned_images.dart';
import 'package:regi_dex/core/images/static_sprites.dart';
import 'package:regi_dex/features/pokemon/domain/pokemon.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/ui/tokens/regi_sprites.dart';

import '../helpers/fake_image_cache.dart';

const _bulbasaur = Pokemon(
  id: 1,
  name: 'bulbasaur',
  baseStatTotal: 318,
  types: [],
  spriteUrl: 'https://img.test/sprite/1.png',
  artworkUrl: 'https://img.test/art/1.png',
);

const _ditto = Pokemon(
  id: 132,
  name: 'ditto',
  baseStatTotal: 288,
  types: [],
  spriteUrl: 'https://img.test/sprite/132.png',
);

Team _team(String name, List<String> items) => Team(
  name: name,
  format: TeamFormat.doubles,
  regulationId: 'M-B',
  members: [
    for (final item in items) TeamMember(showdownId: 'garchomp', item: item),
  ],
);

String _pinName(String url) => sha1.convert(utf8.encode(url)).toString();

/// Caché que "descarga" siempre el mismo archivo y anota qué se pidió.
class _Cache extends FakeImageCache {
  _Cache(this.file);

  final fs.File file;
  final requested = <String>[];

  @override
  Future<fs.File> getSingleFile(
    String url, {
    String? key,
    Map<String, String>? headers,
  }) async {
    requested.add(url);
    return file;
  }
}

void main() {
  group('pinnedUrls', () {
    test('junta favoritos, Regis y objetos de los equipos', () {
      final urls = pinnedUrls(
        favorites: const [_bulbasaur, _ditto],
        teams: [
          _team('A', ['Life Orb', 'Focus Sash']),
          _team('B', ['Leftovers']),
        ],
      );

      expect(
        urls,
        containsAll([
          'https://img.test/sprite/1.png',
          'https://img.test/art/1.png',
          'https://img.test/sprite/132.png',
          ...RegiSprites.all,
          itemSpriteUrl('Life Orb'),
          itemSpriteUrl('Focus Sash'),
          itemSpriteUrl('Leftovers'),
        ]),
      );
      expect(urls, hasLength(3 + 1 + 6 + 3 - 1));
    });

    test('sin nada más, fija solo los Regis', () {
      expect(pinnedUrls(favorites: const [], teams: const []), {
        ...RegiSprites.all,
      });
    });

    test('un miembro sin objeto no aporta ninguna URL', () {
      final urls = pinnedUrls(
        favorites: const [],
        teams: [
          _team('A', ['', '  ']),
        ],
      );

      expect(urls, RegiSprites.all.toSet());
    });

    test('un objeto repetido en varios miembros se fija una vez', () {
      final urls = pinnedUrls(
        favorites: const [],
        teams: [
          _team('A', ['Life Orb', 'life orb']),
          _team('B', ['Life Orb']),
        ],
      );

      expect(urls.length, 6 + 1);
    });
  });

  group('favoritePinsProvider', () {
    late Directory dir;
    late fs.File downloaded;
    late _Cache cache;
    late StreamController<List<Team>> teams;
    late StreamController<ConnectivitySnapshot> connectivity;
    late ProviderContainer container;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('pins_test');
      downloaded = const LocalFileSystem().file('${dir.path}/fuente')
        ..writeAsStringSync('x');
      cache = _Cache(downloaded);
      teams = StreamController<List<Team>>();
      connectivity = StreamController<ConnectivitySnapshot>();
      container = ProviderContainer(
        overrides: [
          pinnedImagesProvider.overrideWithValue(
            PinnedImages(() async => Directory('${dir.path}/pinned')),
          ),
          imageCacheManagerProvider.overrideWithValue(cache),
          favoritePokemonProvider.overrideWithValue(const [_bulbasaur]),
          teamsProvider.overrideWith((ref) => teams.stream),
          serviceStatusProvider.overrideWith((ref) => connectivity.stream),
        ],
      );
      container.listen(favoritePinsProvider, (_, _) {});
    });
    tearDown(() async {
      container.dispose();
      await teams.close();
      await connectivity.close();
      await dir.delete(recursive: true);
    });

    Set<String> pinned() {
      final pinnedDir = Directory('${dir.path}/pinned');
      if (!pinnedDir.existsSync()) return {};
      return {
        for (final entry in pinnedDir.listSync())
          entry.uri.pathSegments.where((s) => s.isNotEmpty).last,
      };
    }

    // Copiar los archivos usa el disco de verdad: hace falta dejar pasar tiempo.
    Future<void> settle() async {
      await pumpEventQueue(times: 80);
      await Future<void>.delayed(const Duration(milliseconds: 400));
    }

    test('no fija nada mientras los equipos no hayan cargado', () async {
      await settle();

      expect(cache.requested, isEmpty);
      expect(pinned(), isEmpty);
    });

    test('al cargar los equipos fija favoritos, Regis y objetos', () async {
      teams.add([
        _team('A', ['Life Orb']),
      ]);
      await settle();

      final expected = pinnedUrls(
        favorites: const [_bulbasaur],
        teams: [
          _team('A', ['Life Orb']),
        ],
      );
      expect(pinned(), {for (final url in expected) _pinName(url)});
    });

    test(
      'un objeto nuevo en un equipo se fija y uno quitado se suelta',
      () async {
        teams.add([
          _team('A', ['Life Orb']),
        ]);
        await settle();
        expect(pinned(), contains(_pinName(itemSpriteUrl('Life Orb')!)));

        teams.add([
          _team('A', ['Focus Sash']),
        ]);
        await settle();

        expect(pinned(), contains(_pinName(itemSpriteUrl('Focus Sash')!)));
        expect(pinned(), isNot(contains(_pinName(itemSpriteUrl('Life Orb')!))));
        // Los Regis y el favorito siguen fijados.
        expect(pinned(), contains(_pinName(RegiSprites.all.first)));
        expect(pinned(), contains(_pinName(_bulbasaur.spriteUrl!)));
      },
    );

    test('borrar todos los equipos conserva favoritos y Regis', () async {
      teams.add([
        _team('A', ['Life Orb']),
      ]);
      await settle();

      teams.add(const []);
      await settle();

      expect(pinned(), {
        for (final url in pinnedUrls(
          favorites: const [_bulbasaur],
          teams: const [],
        ))
          _pinName(url),
      });
    });

    test('al volver el servicio baja lo que había quedado pendiente', () async {
      teams.add(const []);
      await settle();
      final before = cache.requested.length;
      cache.requested.clear();
      // Se pierde una copia, como si no se hubiera podido bajar sin red.
      Directory('${dir.path}/pinned')
          .listSync()
          .whereType<File>()
          .first
          .deleteSync();

      connectivity.add(
        const ConnectivitySnapshot(status: ServiceStatus.offline),
      );
      await settle();
      connectivity.add(
        const ConnectivitySnapshot(status: ServiceStatus.online),
      );
      await settle();

      expect(before, greaterThan(0));
      expect(cache.requested, hasLength(1));
    });
  });
}
