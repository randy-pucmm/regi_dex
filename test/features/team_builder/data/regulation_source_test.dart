import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/data/regulation_source.dart';
import 'package:regi_dex/features/team_builder/domain/regulation.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';

/// Un [AssetBundle] que responde con un texto fijo y cuenta las lecturas.
class _FakeBundle extends CachingAssetBundle {
  _FakeBundle(this.text);

  final String text;
  var loads = 0;

  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    loads++;
    return text;
  }
}

const _valid = '''
{
  "id": "M-X",
  "level": 50,
  "teamSize": 6,
  "moveSlots": 4,
  "statPoints": { "perStat": 32, "total": 66 },
  "clauses": ["species", "item"],
  "bring": { "singles": 3, "doubles": 4 }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'el regulation.json empaquetado coincide con las reglas del enunciado',
    () async {
      final regulation = await RegulationSource().load();

      expect(regulation.id, 'M-B');
      expect(regulation.level, 50);
      expect(regulation.teamSize, 6);
      expect(regulation.moveSlots, 4);
      expect(regulation.maxPointsPerStat, 32);
      expect(regulation.maxPointsTotal, 66);
      expect(regulation.clauses, {
        RegulationClause.species,
        RegulationClause.item,
      });
      expect(regulation.bringFor(TeamFormat.singles), 3);
      expect(regulation.bringFor(TeamFormat.doubles), 4);
    },
  );

  test('el archivo empaquetado y Regulation.standard dicen lo mismo', () async {
    final loaded = await RegulationSource().load();
    const standard = Regulation.standard;

    expect(loaded.id, standard.id);
    expect(loaded.level, standard.level);
    expect(loaded.teamSize, standard.teamSize);
    expect(loaded.moveSlots, standard.moveSlots);
    expect(loaded.maxPointsPerStat, standard.maxPointsPerStat);
    expect(loaded.maxPointsTotal, standard.maxPointsTotal);
    expect(loaded.clauses, standard.clauses);
    expect(loaded.bringSingles, standard.bringSingles);
    expect(loaded.bringDoubles, standard.bringDoubles);
  });

  test('load lee el archivo una sola vez', () async {
    final bundle = _FakeBundle(_valid);
    final source = RegulationSource(bundle: bundle);

    final first = await source.load();
    final second = await source.load();

    expect(identical(first, second), isTrue);
    expect(bundle.loads, 1);
  });

  test('parseRegulation acepta cualquier combinación de cláusulas', () {
    final regulation = parseRegulation(
      _valid.replaceAll('["species", "item"]', '["item"]'),
    );

    expect(regulation.clauses, {RegulationClause.item});
  });

  group('parseRegulation rechaza un archivo inválido', () {
    test('que no es JSON', () {
      expect(
        () => parseRegulation('no es json'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('que no es un objeto', () {
      expect(() => parseRegulation('[1]'), throwsA(isA<ValidationFailure>()));
    });

    test('con un campo ausente, y dice cuál', () {
      expect(
        () => parseRegulation(_valid.replaceAll('"teamSize": 6,', '')),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            contains('teamSize'),
          ),
        ),
      );
    });

    test('con un tipo equivocado', () {
      expect(
        () => parseRegulation(
          _valid.replaceAll('"perStat": 32', '"perStat": "32"'),
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('con una cláusula desconocida', () {
      expect(
        () => parseRegulation(_valid.replaceAll('"item"]', '"color"]')),
        throwsA(
          isA<ValidationFailure>().having(
            (f) => f.message,
            'message',
            contains('color'),
          ),
        ),
      );
    });
  });
}
