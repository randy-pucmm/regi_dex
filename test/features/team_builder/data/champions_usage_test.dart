import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/images/static_sprites.dart';
import 'package:regi_dex/core/sync/backoff_policy.dart';
import 'package:regi_dex/core/sync/sync_coordinator.dart';
import 'package:regi_dex/features/team_builder/data/champions_local_source.dart';
import 'package:regi_dex/features/team_builder/data/champions_remote_source.dart';
import 'package:regi_dex/features/team_builder/data/champions_repository_impl.dart';
import 'package:regi_dex/features/team_builder/data/champions_sync.dart';
import 'package:regi_dex/features/team_builder/data/champions_usage_mapper.dart';
import 'package:regi_dex/features/team_builder/data/champions_usage_sync.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';

import '../../../core/database/database_test_helpers.dart';
import '../../../core/sync/fake_time.dart';

/// Una fila de `GET /api/battle` con todas las columnas que trae el servicio.
Map<String, dynamic> _row(
  String category,
  int rank,
  String name, {
  Object? percentage = 10.0,
  String statUp = '',
  String statDown = '',
  Object hp = '',
  Object attack = '',
  Object defense = '',
  Object spAttack = '',
  Object spDefense = '',
  Object speed = '',
}) => {
  'pokemon': 'Garchomp',
  'column_position': 3,
  'category': category,
  'rank': rank,
  'name': name,
  'percentage': percentage == null ? '' : '$percentage%',
  'stat_up': statUp,
  'stat_down': statDown,
  'hp_points': hp,
  'attack_points': attack,
  'defense_points': defense,
  'sp_atk_points': spAttack,
  'sp_def_points': spDefense,
  'speed_points': speed,
  'percentage_value': percentage,
};

Map<String, dynamic> _battle({
  String season = 'Current',
  List<Map<String, dynamic>>? rows,
}) => {
  'pokemon': 'Garchomp',
  'showdownId': 'garchomp',
  'format': 'Doubles',
  'season': season,
  'rows':
      rows ??
      [
        // Desordenadas a propósito: el rank manda.
        _row('move', 2, 'Rock Slide', percentage: 64),
        _row('move', 1, 'Protect', percentage: 67.5),
        _row('held_item', 1, 'Life Orb', percentage: 31.1),
        _row('ability', 1, 'Rough Skin', percentage: 97.1),
        _row('ability', 2, 'Sand Veil', percentage: 2.9),
        _row('teammate', 1, 'Charizard', percentage: null),
        _row(
          'stat_alignment',
          1,
          'Jolly',
          percentage: 35.4,
          statUp: 'Speed',
          statDown: 'Sp. Atk',
        ),
        _row('stat_alignment', 2, 'Rara', percentage: 1),
        _row(
          'stat_points',
          1,
          '',
          percentage: 33.5,
          hp: 2,
          attack: 32,
          defense: 0,
          spAttack: 0,
          spDefense: 0,
          speed: 32,
        ),
        _row('mystery', 1, 'ignorada'),
      ],
};

Uint8List _bytes(Map<String, dynamic> json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

http.Response _ok([Map<String, dynamic>? json]) =>
    http.Response.bytes(_bytes(json ?? _battle()), 200);

void main() {
  late AppDatabase db;
  late FakeTime time;
  late SyncCoordinator coordinator;
  late ChampionsLocalSource local;
  late ChampionsUsageSync usageSync;
  late ChampionsRepositoryImpl repository;
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request) handler;

  setUp(() {
    db = createTestDatabase();
    time = FakeTime();
    coordinator = SyncCoordinator(
      metadata: db.syncMetadataDao,
      backoff: BackoffPolicy(jitter: 0),
      log: (_) {},
    );
    requests = [];
    handler = (_) async => _ok();
    local = ChampionsLocalSource(db);
    final remote = ChampionsRemoteSource(
      endpoint: Uri.parse('https://champions.test'),
      client: MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
      log: (_) {},
    );
    usageSync = ChampionsUsageSync(
      remote: remote,
      local: local,
      coordinator: coordinator,
    );
    repository = ChampionsRepositoryImpl(
      local: local,
      sync: ChampionsSync(
        remote: remote,
        local: local,
        coordinator: coordinator,
        log: (_) {},
      ),
      usageSync: usageSync,
    );
  });
  tearDown(() async {
    coordinator.dispose();
    await db.close();
  });

  group('mapChampionsUsage', () {
    test('valida la respuesta y descarta las categorías desconocidas', () {
      final record = mapChampionsUsage(
        _bytes(_battle()),
        showdownId: 'garchomp',
        format: TeamFormat.doubles,
      );

      expect(record.season, 'Current');
      expect(record.rows, hasLength(9));
      final spread = record.rows.firstWhere(
        (r) => r.category.value == UsageCategory.statPoints,
      );
      expect(spread.format.value, 'Doubles');
      expect(spread.spHp.value, 2);
      expect(spread.spAttack.value, 32);
      expect(spread.spSpeed.value, 32);
      final alignment = record.rows.firstWhere(
        (r) => r.category.value == UsageCategory.statAlignment,
      );
      expect(alignment.statUp.value, 'Speed');
      expect(alignment.statDown.value, 'Sp. Atk');
    });

    test('los SP vacíos y el porcentaje vacío quedan nulos', () {
      final record = mapChampionsUsage(
        _bytes(_battle()),
        showdownId: 'garchomp',
        format: TeamFormat.doubles,
      );

      final move = record.rows.firstWhere(
        (r) => r.category.value == UsageCategory.move,
      );
      expect(move.spHp.value, isNull);
      expect(move.statUp.value, isNull);
      final teammate = record.rows.firstWhere(
        (r) => r.category.value == UsageCategory.teammate,
      );
      expect(teammate.percentage.value, isNull);
    });

    test('un cuerpo que no es JSON lanza ValidationFailure', () {
      expect(
        () => mapChampionsUsage(
          Uint8List.fromList(utf8.encode('<html>')),
          showdownId: 'x',
          format: TeamFormat.singles,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('sin rows o con un rank de otro tipo lanza ValidationFailure', () {
      expect(
        () => mapChampionsUsage(
          _bytes({'season': 'Current'}),
          showdownId: 'x',
          format: TeamFormat.singles,
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => mapChampionsUsage(
          _bytes(
            _battle(
              rows: [
                {..._row('move', 1, 'Protect'), 'rank': 'uno'},
              ],
            ),
          ),
          showdownId: 'x',
          format: TeamFormat.singles,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('unos SP con texto en vez de número lanzan ValidationFailure', () {
      expect(
        () => mapChampionsUsage(
          _bytes(
            _battle(rows: [_row('stat_points', 1, '', attack: 'treinta')]),
          ),
          showdownId: 'x',
          format: TeamFormat.singles,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('ChampionsRemoteSource.fetchUsage', () {
    test('pide la ruta con el formato exacto y el id codificado', () async {
      final remote = ChampionsRemoteSource(
        endpoint: Uri.parse('https://champions.test'),
        client: MockClient((request) async {
          requests.add(request);
          return _ok();
        }),
        log: (_) {},
      );

      await remote.fetchUsage(TeamFormat.singles, 'garchomp');
      await remote.fetchUsage(TeamFormat.doubles, 'a b');

      expect(
        requests[0].url.toString(),
        'https://champions.test/api/battle/Singles/garchomp',
      );
      expect(
        requests[1].url.toString(),
        'https://champions.test/api/battle/Doubles/a%20b',
      );
    });
  });

  group('ChampionsUsageSync', () {
    test(
      'descarga una vez y guarda las filas de ese Pokémon y formato',
      () async {
        final fetched = await time.run(
          () => usageSync.sync('garchomp', TeamFormat.doubles),
        );

        expect(fetched, isTrue);
        expect(requests.single.url.path, '/api/battle/Doubles/garchomp');
        expect(
          await db.championsDao.getUsage('garchomp', 'Doubles'),
          hasLength(9),
        );
        final entry = await db.syncMetadataDao.getEntry(
          'champions-usage:Doubles:garchomp',
        );
        expect(entry?.status, SyncMetadataStatus.completed);
      },
    );

    test('con el uso vigente no hace ninguna llamada', () async {
      await time.run(() => usageSync.sync('garchomp', TeamFormat.doubles));
      time.advance(const Duration(hours: 23, minutes: 59));

      final fetched = await time.run(
        () => usageSync.sync('garchomp', TeamFormat.doubles),
      );

      expect(fetched, isFalse);
      expect(requests, hasLength(1));
    });

    test('vencido a las 24 h vuelve a descargar y reemplaza', () async {
      await time.run(() => usageSync.sync('garchomp', TeamFormat.doubles));
      handler = (_) async =>
          _ok(_battle(rows: [_row('move', 1, 'Earthquake', percentage: 90.3)]));
      time.advance(const Duration(hours: 24));

      final fetched = await time.run(
        () => usageSync.sync('garchomp', TeamFormat.doubles),
      );

      expect(fetched, isTrue);
      final rows = await db.championsDao.getUsage('garchomp', 'Doubles');
      expect(rows.map((r) => r.name), ['Earthquake']);
    });

    test('cada formato y cada Pokémon tienen su propia vigencia', () async {
      await time.run(() => usageSync.sync('garchomp', TeamFormat.doubles));

      await time.run(() => usageSync.sync('garchomp', TeamFormat.singles));
      await time.run(() => usageSync.sync('mimikyu', TeamFormat.doubles));

      expect(requests, hasLength(3));
      expect(await db.championsDao.getUsage('garchomp', 'Singles'), isNotEmpty);
      // Reemplazar un Pokémon no toca a los demás.
      expect(
        await db.championsDao.getUsage('garchomp', 'Doubles'),
        hasLength(9),
      );
    });

    test('un fallo conserva el uso anterior y queda registrado', () async {
      await time.run(() => usageSync.sync('garchomp', TeamFormat.doubles));
      handler = (_) async => throw const SocketException('sin red');
      time.advance(const Duration(days: 2));

      await expectLater(
        time.run(() => usageSync.sync('garchomp', TeamFormat.doubles)),
        throwsA(isA<NetworkFailure>()),
      );

      expect(
        await db.championsDao.getUsage('garchomp', 'Doubles'),
        hasLength(9),
      );
      final entry = await db.syncMetadataDao.getEntry(
        'champions-usage:Doubles:garchomp',
      );
      expect(entry?.status, SyncMetadataStatus.failed);
      // Sigue sabiéndose cuándo fue la última descarga buena.
      expect(entry?.lastSuccessAt, isNotNull);
    });

    test('una respuesta inválida no toca el uso guardado', () async {
      await time.run(() => usageSync.sync('garchomp', TeamFormat.doubles));
      handler = (_) async => http.Response('{"season": "Current"}', 200);

      await expectLater(
        time.run(
          () => usageSync.sync('garchomp', TeamFormat.doubles, force: true),
        ),
        throwsA(isA<ValidationFailure>()),
      );

      expect(
        await db.championsDao.getUsage('garchomp', 'Doubles'),
        hasLength(9),
      );
    });

    test('un 404 (Pokémon sin estadísticas) falla sin dejar filas', () async {
      handler = (_) async => http.Response('', 404);

      await expectLater(
        time.run(() => usageSync.sync('nadie', TeamFormat.singles)),
        throwsA(isA<ServiceUnavailableFailure>()),
      );

      expect(await db.championsDao.getUsage('nadie', 'Singles'), isEmpty);
    });
  });

  group('imágenes de los objetos', () {
    ChampionsUsageSync build(
      List<List<String>> batches, {
      bool fails = false,
    }) => ChampionsUsageSync(
      remote: ChampionsRemoteSource(
        endpoint: Uri.parse('https://champions.test'),
        client: MockClient((request) => handler(request)),
        log: (_) {},
      ),
      local: local,
      coordinator: coordinator,
      prefetchImages: (urls) async {
        batches.add(urls);
        if (fails) throw StateError('sin red');
      },
    );

    test('al guardar el uso baja los sprites de los objetos', () async {
      final batches = <List<String>>[];

      await time.run(() => build(batches).sync('garchomp', TeamFormat.doubles));

      expect(batches.single, [itemSpriteUrl('Life Orb')]);
    });

    test('no descarga nada si el uso no trae objetos', () async {
      handler = (_) async => _ok(_battle(rows: [_row('move', 1, 'Protect')]));
      final batches = <List<String>>[];

      await time.run(() => build(batches).sync('garchomp', TeamFormat.doubles));

      expect(batches, isEmpty);
    });

    test('si la descarga de imágenes falla, el uso se guarda igual', () async {
      final batches = <List<String>>[];

      final fetched = await time.run(
        () => build(batches, fails: true).sync('garchomp', TeamFormat.doubles),
      );
      await pumpEventQueue();

      expect(fetched, isTrue);
      expect(
        await db.championsDao.getUsage('garchomp', 'Doubles'),
        hasLength(9),
      );
    });

    test('con el uso vigente no vuelve a pedir imágenes', () async {
      final batches = <List<String>>[];
      final sync = build(batches);
      await time.run(() => sync.sync('garchomp', TeamFormat.doubles));

      await time.run(() => sync.sync('garchomp', TeamFormat.doubles));

      expect(batches, hasLength(1));
    });
  });

  group('sugerencias del repositorio', () {
    test('sin consultar antes emite sugerencias vacías', () async {
      final usage = await repository
          .watchUsage('garchomp', TeamFormat.doubles)
          .first;

      expect(usage.isEmpty, isTrue);
    });

    test('ordena por popularidad y traduce cada categoría', () async {
      await time.run(
        () => repository.refreshUsage('garchomp', TeamFormat.doubles),
      );

      final usage = await repository
          .watchUsage('garchomp', TeamFormat.doubles)
          .first;

      expect(usage.moves.map((m) => m.name), ['Protect', 'Rock Slide']);
      expect(usage.moves.first.percentage, 67.5);
      expect(usage.items.single.name, 'Life Orb');
      expect(usage.abilities.map((a) => a.name), ['Rough Skin', 'Sand Veil']);
      expect(usage.teammates.single.name, 'Charizard');
      expect(usage.teammates.single.percentage, isNull);
      // «Rara» no es una naturaleza: se omite.
      expect(usage.natures.single.nature, Nature.jolly);
      expect(usage.natures.single.percentage, 35.4);
      expect(
        usage.spreads.single.points,
        const StatPoints(hp: 2, attack: 32, speed: 32),
      );
      expect(usage.spreads.single.percentage, 33.5);
    });

    test('las sugerencias de cada formato no se mezclan', () async {
      await time.run(
        () => repository.refreshUsage('garchomp', TeamFormat.doubles),
      );

      final singles = await repository
          .watchUsage('garchomp', TeamFormat.singles)
          .first;

      expect(singles.isEmpty, isTrue);
    });

    test('siguen disponibles sin conexión si se consultaron antes', () async {
      await time.run(
        () => repository.refreshUsage('garchomp', TeamFormat.doubles),
      );
      handler = (_) async => throw const SocketException('sin red');
      time.advance(const Duration(days: 3));

      await expectLater(
        time.run(() => repository.refreshUsage('garchomp', TeamFormat.doubles)),
        throwsA(isA<NetworkFailure>()),
      );

      final usage = await repository
          .watchUsage('garchomp', TeamFormat.doubles)
          .first;
      expect(usage.moves, isNotEmpty);
      expect(usage.spreads, hasLength(1));
    });

    test('el flujo se actualiza cuando llegan datos nuevos', () async {
      final emissions = <int>[];
      final subscription = repository
          .watchUsage('garchomp', TeamFormat.doubles)
          .listen((u) => emissions.add(u.moves.length));
      await Future<void>.delayed(Duration.zero);

      await time.run(
        () => repository.refreshUsage('garchomp', TeamFormat.doubles),
      );
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(emissions.first, 0);
      expect(emissions.last, 2);
    });
  });
}
