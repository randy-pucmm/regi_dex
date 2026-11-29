import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/routes.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/domain/usage_suggestions.dart';
import 'package:regi_dex/features/team_builder/presentation/team_draft.dart';
import 'package:regi_dex/features/team_builder/presentation/team_builder_page.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';

import '../../../helpers/ui_test_helpers.dart';
import '../fake_champions_repository.dart';
import 'team_builder_test_host.dart';

const _usage = UsageSuggestions(
  moves: [
    UsageEntry(name: 'Protect', percentage: 67.5),
    UsageEntry(name: 'Rock Slide', percentage: 64),
    UsageEntry(name: 'Surf', percentage: 50),
  ],
  items: [UsageEntry(name: 'Life Orb', percentage: 31.1)],
  abilities: [
    UsageEntry(name: 'Rough Skin', percentage: 97.1),
    UsageEntry(name: 'Sand Veil', percentage: 2.9),
  ],
  natures: [
    NatureUsage(nature: Nature.jolly, percentage: 35.4),
    NatureUsage(nature: Nature.adamant, percentage: 34.5),
  ],
  spreads: [
    SpreadUsage(
      points: StatPoints(hp: 2, attack: 32, speed: 32),
      percentage: 33.5,
    ),
    SpreadUsage(
      points: StatPoints(hp: 2, spAttack: 32, speed: 32),
      percentage: 12.2,
    ),
  ],
);

const _garchomp = TeamMember(showdownId: 'garchomp', ability: 'Sand Veil');

/// Tamaño alto: el reparto de SP está al final de la pantalla.
const _tall = Size(390, 3600);

DraftKey _key(int id) => (id: id, format: TeamFormat.doubles);

Finder _hex(String label) =>
    find.widgetWithText(HexButton, label.toUpperCase());

Finder _button(String tooltip) => find.ancestor(
  of: find.byTooltip(tooltip),
  matching: find.byType(IconButton),
);

bool _enabled(WidgetTester tester, String tooltip) =>
    tester.widget<IconButton>(_button(tooltip)).onPressed != null;

Future<void> _tap(WidgetTester tester, String tooltip, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(_button(tooltip));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Abre el editor del miembro 1 de un equipo con [members].
Future<(TeamBuilderHost, int)> _open(
  WidgetTester tester, {
  List<TeamMember> members = const [_garchomp],
  FakeChampionsRepository? champions,
  Size size = _tall,
  double textScale = 1,
  int slot = 1,
}) async {
  final host = await pumpTeamBuilder(
    tester,
    champions: champions,
    size: size,
    textScale: textScale,
  );
  final id = await host.container
      .read(teamRepositoryProvider)
      .save(
        Team(
          name: 'Mi equipo',
          format: TeamFormat.doubles,
          regulationId: 'M-B',
          members: members,
        ),
      );
  host.router.push(AppRoutes.teamMember(id.toString(), slot));
  await tester.pumpAndSettle();
  return (host, id);
}

FakeChampionsRepository _withUsage() =>
    testChampions()..usage = {'garchomp': _usage};

TeamMember _member(TeamBuilderHost host, int id, {int slot = 1}) => host
    .container
    .read(teamDraftProvider(_key(id)))
    .requireValue
    .team
    .members[slot - 1];

void main() {
  testWidgets('muestra el Pokémon, sus tipos y sus habilidades', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('Garchomp'), findsOneWidget);
    expect(find.text('Sand Veil'), findsOneWidget);
    expect(find.text('Rough Skin'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Sand Veil'))
          .selected,
      isTrue,
    );
    await disposeTeamBuilder(tester);
  });

  testWidgets('pide el uso del Pokémon al abrir', (tester) async {
    final (host, _) = await _open(tester);

    expect(host.champions.usageRefreshes, ['Doubles:garchomp']);
    await disposeTeamBuilder(tester);
  });

  testWidgets('un miembro que no existe lo avisa y permite volver', (
    tester,
  ) async {
    await _open(tester, slot: 5);

    expect(
      find.text('No se encontró este miembro del equipo.'),
      findsOneWidget,
    );
    await tester.tap(_hex('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(TeamBuilderPage), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  group('habilidad', () {
    testWidgets('elegir una habilidad la guarda en el borrador', (
      tester,
    ) async {
      final (host, id) = await _open(tester);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Rough Skin'));
      await tester.pumpAndSettle();

      expect(_member(host, id).ability, 'Rough Skin');
      await disposeTeamBuilder(tester);
    });

    testWidgets('las habilidades llevan el porcentaje de uso', (tester) async {
      await _open(tester, champions: _withUsage());

      expect(find.text('Rough Skin · 97 %'), findsOneWidget);
      expect(find.text('Sand Veil · 3 %'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('objeto', () {
    testWidgets('escribir un objeto lo guarda y vaciarlo lo quita', (
      tester,
    ) async {
      final (host, id) = await _open(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Objeto'),
        'Focus Sash',
      );
      await tester.pump();
      expect(_member(host, id).item, 'Focus Sash');

      await tester.enterText(find.widgetWithText(TextField, 'Objeto'), '');
      await tester.pump();
      expect(_member(host, id).item, '');
      await disposeTeamBuilder(tester);
    });

    testWidgets('una sugerencia de uso rellena el objeto', (tester) async {
      final (host, id) = await _open(tester, champions: _withUsage());

      await tester.tap(find.widgetWithText(ActionChip, 'Life Orb · 31 %'));
      await tester.pumpAndSettle();

      expect(_member(host, id).item, 'Life Orb');
      expect(find.widgetWithText(TextField, 'Life Orb'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('sin uso no hay sugerencias de objeto', (tester) async {
      await _open(tester);

      expect(find.byType(ActionChip), findsNothing);
      await disposeTeamBuilder(tester);
    });
  });

  group('naturaleza', () {
    testWidgets('el desplegable ofrece las 25 y guarda la elegida', (
      tester,
    ) async {
      final (host, id) = await _open(tester);

      await tester.tap(find.byType(DropdownButtonFormField<Nature>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jolly (+Velocidad, −At. Esp.)').last);
      await tester.pumpAndSettle();

      expect(_member(host, id).nature, Nature.jolly);
      await disposeTeamBuilder(tester);
    });

    testWidgets('las neutras se marcan como tales', (tester) async {
      await _open(tester);

      await tester.tap(find.byType(DropdownButtonFormField<Nature>));
      await tester.pumpAndSettle();

      expect(find.text('Hardy (neutra)'), findsWidgets);
      await disposeTeamBuilder(tester);
    });

    testWidgets('una sugerencia de uso fija la naturaleza', (tester) async {
      final (host, id) = await _open(tester, champions: _withUsage());

      await tester.tap(find.widgetWithText(ActionChip, 'Adamant · 35 %'));
      await tester.pumpAndSettle();

      expect(_member(host, id).nature, Nature.adamant);
      await disposeTeamBuilder(tester);
    });
  });

  group('movimientos', () {
    testWidgets('agregar un movimiento del selector lo pone en la lista', (
      tester,
    ) async {
      final (host, id) = await _open(tester);

      await tester.tap(_hex('Agregar movimiento'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Earthquake'));
      await tester.pumpAndSettle();

      expect(_member(host, id).moves, ['Earthquake']);
      expect(find.text('Movimientos (1 de 4)'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      'el selector ordena por uso, busca y no ofrece los ya elegidos',
      (tester) async {
        await _open(
          tester,
          members: const [
            TeamMember(
              showdownId: 'garchomp',
              ability: 'Sand Veil',
              moves: ['Earthquake'],
            ),
          ],
          champions: _withUsage(),
        );

        await tester.tap(_hex('Agregar movimiento'));
        await tester.pumpAndSettle();

        expect(
          find.text('Earthquake'),
          findsOneWidget,
        ); // solo en la lista del miembro
        final protect = tester.getTopLeft(find.text('Protect').last).dy;
        final rock = tester.getTopLeft(find.text('Rock Slide').last).dy;
        final claw = tester.getTopLeft(find.text('Dragon Claw')).dy;
        expect(protect, lessThan(rock));
        expect(rock, lessThan(claw));
        expect(find.text('68 %'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Buscar movimiento'),
          'claw',
        );
        await tester.pumpAndSettle();
        expect(find.text('Dragon Claw'), findsOneWidget);
        expect(find.text('Rock Slide'), findsNothing);

        await tester.enterText(
          find.widgetWithText(TextField, 'Buscar movimiento'),
          'xyz',
        );
        await tester.pumpAndSettle();
        expect(find.text('Ningún movimiento coincide.'), findsOneWidget);
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('quitar un movimiento lo saca de la lista', (tester) async {
      final (host, id) = await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Protect', 'Earthquake'],
          ),
        ],
      );

      await tester.tap(find.byTooltip('Quitar Protect'));
      await tester.pumpAndSettle();

      expect(_member(host, id).moves, ['Earthquake']);
      await disposeTeamBuilder(tester);
    });

    testWidgets('con 4 movimientos no deja agregar más', (tester) async {
      await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Protect', 'Earthquake', 'Rock Slide', 'Dragon Claw'],
          ),
        ],
      );

      expect(find.text('Movimientos (4 de 4)'), findsOneWidget);
      expect(
        tester.widget<HexButton>(_hex('Agregar movimiento')).onPressed,
        isNull,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets(
      'las sugerencias solo ofrecen movimientos que aprende y agregan uno',
      (tester) async {
        final (host, id) = await _open(tester, champions: _withUsage());

        // «Surf» es popular pero Garchomp no lo aprende en Champions.
        expect(find.widgetWithText(ActionChip, 'Surf · 50 %'), findsNothing);
        await tester.tap(find.widgetWithText(ActionChip, 'Protect · 68 %'));
        await tester.pumpAndSettle();

        expect(_member(host, id).moves, ['Protect']);
        // Ya elegido: deja de sugerirse.
        expect(find.widgetWithText(ActionChip, 'Protect · 68 %'), findsNothing);
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('un movimiento que no aprende se señala', (tester) async {
      await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Surf'],
          ),
        ],
      );

      expect(
        find.text('«Surf» no lo aprende este Pokémon en Champions.'),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });
  });

  group('movimientos con tipo y PP', () {
    Future<TeamBuilderHost> openWithMoveData(WidgetTester tester) async {
      final host = await pumpTeamBuilder(tester, size: _tall);
      await host.db.referenceDao.upsertReferenceData(
        types: [
          TypesCompanion.insert(
            id: const Value(10),
            name: 'fire',
            nameEs: const Value('Fuego'),
          ),
          TypesCompanion.insert(
            id: const Value(13),
            name: 'ground',
            nameEs: const Value('Tierra'),
          ),
        ],
        moves: [
          MovesCompanion.insert(
            id: const Value(1),
            name: 'earthquake',
            typeId: const Value(13),
            power: const Value(100),
            accuracy: const Value(100),
            pp: const Value(10),
            damageClassId: const Value(2),
          ),
          MovesCompanion.insert(
            id: const Value(2),
            name: 'rock-slide',
            typeId: const Value(13),
            pp: const Value(10),
          ),
        ],
      );
      final id = await host.container
          .read(teamRepositoryProvider)
          .save(
            const Team(
              name: 'Mi equipo',
              format: TeamFormat.doubles,
              regulationId: 'M-B',
              members: [
                TeamMember(
                  showdownId: 'garchomp',
                  ability: 'Sand Veil',
                  moves: ['Earthquake', 'Protect'],
                ),
              ],
            ),
          );
      host.router.push(AppRoutes.teamMember(id.toString(), 1));
      await tester.pumpAndSettle();
      return host;
    }

    testWidgets('cada movimiento muestra su tipo, su resumen y sus PP', (
      tester,
    ) async {
      await openWithMoveData(tester);

      expect(find.text('TIERRA'), findsOneWidget);
      expect(find.text('Físico · Pot. 100 · Prec. 100'), findsOneWidget);
      expect(find.text('10'), findsWidgets);
      expect(
        findAssetImage('assets/icons/types/light/ground.png'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'Earthquake, tipo Tierra, PP 10, Físico'),
        ),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('un movimiento sin datos de PokéAPI sigue mostrándose', (
      tester,
    ) async {
      await openWithMoveData(tester);

      // «Protect» no está en la referencia de prueba.
      expect(find.text('Protect'), findsOneWidget);
      expect(find.byIcon(Icons.help_outline), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el selector ofrece el tipo de cada movimiento', (
      tester,
    ) async {
      await openWithMoveData(tester);

      await tester.tap(_hex('Agregar movimiento'));
      await tester.pumpAndSettle();

      expect(find.text('Rock Slide'), findsOneWidget);
      // «Earthquake» ya está en el equipo: el selector solo trae los demás.
      expect(
        findAssetImage('assets/icons/types/light/ground.png'),
        findsNWidgets(2),
      );
      await tester.tap(find.text('Rock Slide'));
      await tester.pumpAndSettle();
      expect(find.text('Movimientos (3 de 4)'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('reparto de SP (RF-TB-04, PA-20)', () {
    testWidgets('empieza con 66 por repartir y cada fila con 0', (
      tester,
    ) async {
      await _open(tester);

      expect(
        find.text('Quedan 66 de 66 SP (máximo 32 por estadística)'),
        findsOneWidget,
      );
      expect(_enabled(tester, 'Añadir 1 SP a Ataque'), isTrue);
      expect(_enabled(tester, 'Quitar 1 SP de Ataque'), isFalse);
      await disposeTeamBuilder(tester);
    });

    testWidgets('no permite 33 SP en una estadística', (tester) async {
      final (host, id) = await _open(tester);

      await _tap(tester, 'Añadir 1 SP a Ataque', 32);

      expect(_member(host, id).points.attack, 32);
      expect(_enabled(tester, 'Añadir 1 SP a Ataque'), isFalse);
      // Aunque se pida por otra vía, el borrador lo limita.
      await host.container
          .read(teamDraftProvider(_key(id)).notifier)
          .setPoints(1, BattleStat.attack, 33);
      expect(_member(host, id).points.attack, 32);
      await tester.pumpAndSettle();
      expect(
        find.text('Quedan 34 de 66 SP (máximo 32 por estadística)'),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('no permite más de 66 SP en total', (tester) async {
      final (host, id) = await _open(tester);
      await _tap(tester, 'Añadir 1 SP a Ataque', 32);
      await _tap(tester, 'Añadir 1 SP a Velocidad', 32);

      // Quedan 2: la tercera estadística solo admite 2 más.
      await _tap(tester, 'Añadir 1 SP a PS', 5);

      expect(
        _member(host, id).points,
        const StatPoints(attack: 32, speed: 32, hp: 2),
      );
      expect(_member(host, id).points.total, 66);
      expect(
        find.text('Quedan 0 de 66 SP (máximo 32 por estadística)'),
        findsOneWidget,
      );
      for (final stat in ['PS', 'Defensa', 'At. Esp.', 'Def. Esp.']) {
        expect(_enabled(tester, 'Añadir 1 SP a $stat'), isFalse, reason: stat);
      }
      // Quitar sigue disponible y devuelve margen.
      await _tap(tester, 'Quitar 1 SP de Ataque', 1);
      expect(_enabled(tester, 'Añadir 1 SP a Defensa'), isTrue);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el deslizador se detiene en el máximo que deja el total', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(hp: 32, attack: 30),
          ),
        ],
      );

      final slider = find.byType(Slider).at(5); // Velocidad
      await tester.drag(slider, const Offset(2000, 0));
      await tester.pumpAndSettle();

      expect(_member(host, id).points.speed, 4);
      expect(_member(host, id).points.total, 66);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el deslizador llega a 32 y no pasa de ahí', (tester) async {
      final (host, id) = await _open(tester);

      await tester.drag(find.byType(Slider).at(1), const Offset(5000, 0));
      await tester.pumpAndSettle();

      expect(_member(host, id).points.attack, 32);
      await disposeTeamBuilder(tester);
    });

    testWidgets('quitar SP no baja de 0', (tester) async {
      final (host, id) = await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(attack: 1),
          ),
        ],
      );

      await _tap(tester, 'Quitar 1 SP de Ataque', 1);

      expect(_member(host, id).points.attack, 0);
      expect(_enabled(tester, 'Quitar 1 SP de Ataque'), isFalse);
      await disposeTeamBuilder(tester);
    });

    testWidgets('muestra la estadística final a nivel 50 con SP y naturaleza', (
      tester,
    ) async {
      await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            nature: Nature.jolly,
            points: StatPoints(hp: 2, speed: 32),
          ),
        ],
      );

      expect(find.text('Final: 185'), findsOneWidget); // PS 183 + 2
      expect(find.text('Final: 169'), findsOneWidget); // (122 + 32) × 1,1
      expect(find.text('Final: 90'), findsOneWidget); // At. Esp. 100 × 0,9
      expect(find.text('Final: 150'), findsOneWidget); // Ataque sin cambios
      expect(find.text('Velocidad (sube un 10 %)'), findsOneWidget);
      expect(find.text('At. Esp. (baja un 10 %)'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('un reparto popular reemplaza el anterior', (tester) async {
      final (host, id) = await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(defense: 20, spDefense: 10),
          ),
        ],
        champions: _withUsage(),
      );

      await tester.tap(
        find.widgetWithText(ActionChip, '2 HP / 32 Atk / 32 Spe · 34 %'),
      );
      await tester.pumpAndSettle();

      expect(
        _member(host, id).points,
        const StatPoints(hp: 2, attack: 32, speed: 32),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('el deslizador y los botones se anuncian con su estadística', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(attack: 7),
          ),
        ],
      );

      expect(
        find.bySemanticsLabel(RegExp(r'^Ataque: 7 SP\. Final: 157\.')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(
          RegExp(r'Quedan 59 SP de 66\. Máximo 32 por estadística\.'),
        ),
        findsOneWidget,
      );
      handle.dispose();
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('muestra los problemas del miembro', (tester) async {
    await _open(
      tester,
      members: const [
        TeamMember(
          showdownId: 'garchomp',
          ability: 'Intimidate',
          points: StatPoints(attack: 33),
        ),
      ],
    );

    expect(
      find.text('«Intimidate» no es una habilidad válida para este Pokémon.'),
      findsOneWidget,
    );
    expect(
      find.text('33 SP en Ataque: cada estadística admite de 0 a 32.'),
      findsOneWidget,
    );
    await disposeTeamBuilder(tester);
  });

  testWidgets('sin conexión y sin uso guardado lo avisa', (tester) async {
    final champions = testChampions()..usageFailure = const NetworkFailure();
    await _open(tester, champions: champions);

    expect(
      find.text(
        'Sin conexión: aún no hay sugerencias de uso para este Pokémon.',
      ),
      findsOneWidget,
    );
    await disposeTeamBuilder(tester);
  });

  testWidgets('sin conexión pero con uso guardado no muestra el aviso', (
    tester,
  ) async {
    final champions = _withUsage()..usageFailure = const NetworkFailure();
    await _open(tester, champions: champions);

    expect(find.textContaining('Sin conexión'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'Life Orb · 31 %'), findsOneWidget);
    await disposeTeamBuilder(tester);
  });

  testWidgets('cabe a 320 de ancho con el texto al 200 % y se desplaza', (
    tester,
  ) async {
    await _open(
      tester,
      members: const [
        TeamMember(
          showdownId: 'garchomp',
          ability: 'Sand Veil',
          item: 'Un objeto con un nombre larguísimo',
          moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
          points: StatPoints(hp: 2, attack: 32, speed: 32),
        ),
      ],
      champions: _withUsage(),
      size: const Size(320, 568),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.textContaining('Repartos populares'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
    await disposeTeamBuilder(tester);
  });

  testWidgets('los botones de SP miden al menos 48 dp', (tester) async {
    await _open(tester);

    for (final tooltip in ['Añadir 1 SP a Ataque', 'Quitar 1 SP de Ataque']) {
      final size = tester.getSize(_button(tooltip));
      expect(size.width, greaterThanOrEqualTo(48), reason: tooltip);
      expect(size.height, greaterThanOrEqualTo(48), reason: tooltip);
    }
    await disposeTeamBuilder(tester);
  });
}
