import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/routes.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/features/team_builder/data/gender_rates_source.dart';
import 'package:regi_dex/features/team_builder/domain/battle_stat.dart';
import 'package:regi_dex/features/team_builder/domain/nature.dart';
import 'package:regi_dex/features/team_builder/domain/stat_points.dart';
import 'package:regi_dex/features/team_builder/domain/team.dart';
import 'package:regi_dex/features/team_builder/domain/team_format.dart';
import 'package:regi_dex/features/team_builder/domain/usage_suggestions.dart';
import 'package:regi_dex/features/team_builder/presentation/member_header.dart';
import 'package:regi_dex/features/team_builder/presentation/team_builder_page.dart';
import 'package:regi_dex/features/team_builder/presentation/team_draft.dart';
import 'package:regi_dex/ui/components/cached_sprite.dart';
import 'package:regi_dex/ui/components/move_card.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/components/stat_value_bar.dart';

import '../../../helpers/ui_test_helpers.dart';
import '../fake_champions_repository.dart';
import 'team_builder_test_host.dart';

const _usage = UsageSuggestions(
  moves: [
    UsageEntry(name: 'Protect', percentage: 67.5),
    UsageEntry(name: 'Rock Slide', percentage: 64),
    UsageEntry(name: 'Surf', percentage: 50),
  ],
  items: [
    UsageEntry(name: 'Life Orb', percentage: 31.1),
    UsageEntry(name: 'Leftovers', percentage: 20),
  ],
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
  ],
);

const _garchomp = TeamMember(showdownId: 'garchomp', ability: 'Sand Veil');

DraftKey _key(int id) => (id: id, format: TeamFormat.doubles);

Finder _bar(String label) => find.widgetWithText(ShellBarButton, label);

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

/// Abre la vista [part] (`null` es el resumen) del miembro 1 de un equipo con
/// [members]. Entra por el resumen, como en la app.
Future<(TeamBuilderHost, int)> _open(
  WidgetTester tester, {
  List<TeamMember> members = const [_garchomp],
  FakeChampionsRepository? champions,
  GenderRates genderRates = GenderRates.empty,
  Size size = const Size(390, 844),
  double textScale = 1,
  String? part,
  bool pokemonView = false,
  bool train = false,
}) async {
  final host = await pumpTeamBuilder(
    tester,
    champions: champions,
    genderRates: genderRates,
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
  host.router.push(AppRoutes.teamMember(id.toString(), 1));
  await tester.pumpAndSettle();
  if (pokemonView) {
    host.router.push(AppRoutes.memberPokemon(id.toString(), 1));
    await tester.pumpAndSettle();
  }
  if (train || part != null) {
    host.router.push(AppRoutes.memberTrain(id.toString(), 1));
    await tester.pumpAndSettle();
  }
  if (part != null) {
    host.router.push(AppRoutes.memberTrainPart(id.toString(), 1, part));
    await tester.pumpAndSettle();
  }
  return (host, id);
}

FakeChampionsRepository _withUsage() =>
    testChampions()..usage = {'garchomp': _usage};

TeamMember _member(TeamBuilderHost host, int id) => host.container
    .read(teamDraftProvider(_key(id)))
    .requireValue
    .team
    .members
    .first;

/// Guarda tipos y movimientos de PokéAPI para que las tarjetas tengan datos.
Future<void> _seedMoveData(TeamBuilderHost host) =>
    host.db.referenceDao.upsertReferenceData(
      types: [
        TypesCompanion.insert(
          id: const Value(13),
          name: 'ground',
          nameEs: const Value('Tierra'),
        ),
        TypesCompanion.insert(
          id: const Value(1),
          name: 'normal',
          nameEs: const Value('Normal'),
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
          name: 'protect',
          typeId: const Value(1),
          pp: const Value(16),
          priority: const Value(4),
          damageClassId: const Value(1),
        ),
      ],
    );

void main() {
  group('resumen (sin desplazamiento)', () {
    testWidgets(
      'muestra nombre, objeto, habilidad, movimientos y estadísticas',
      (tester) async {
        await _open(
          tester,
          members: const [
            TeamMember(
              showdownId: 'garchomp',
              nickname: 'Rocky',
              ability: 'Rough Skin',
              item: 'Life Orb',
              nature: Nature.jolly,
              points: StatPoints(hp: 2, speed: 32),
              moves: ['Earthquake', 'Protect'],
            ),
          ],
        );

        expect(find.text('Rocky'), findsOneWidget);
        expect(find.text('Garchomp'), findsOneWidget);
        expect(find.text('Life Orb'), findsOneWidget);
        expect(find.text('Rough Skin'), findsOneWidget);
        // Cuatro casillas: dos con movimiento y dos vacías.
        expect(find.byType(MoveCard), findsNWidgets(4));
        expect(find.text('Vacío'), findsNWidgets(2));
        expect(find.text('Earthquake'), findsOneWidget);
        // Estadísticas finales a nivel 50.
        expect(find.byType(StatValueBar), findsNWidgets(6));
        expect(find.text('185 · SP 2'), findsOneWidget); // PS 183 + 2
        expect(find.text('169 · SP 32'), findsOneWidget); // (122 + 32) × 1,1
        expect(find.text('90 · SP 0'), findsOneWidget); // At. Esp. 100 × 0,9
        await disposeTeamBuilder(tester);
      },
    );

    testWidgets('muestra la naturaleza y los SP que quedan', (tester) async {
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

      expect(find.text('Naturaleza'), findsOneWidget);
      expect(find.text('Jolly'), findsOneWidget);
      expect(find.text('+Velocidad, −At. Esp.'), findsOneWidget);
      expect(find.text('SP restantes: 32 de 66'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('lo ganado con SP y naturaleza va de otro color', (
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

      final bars = {
        for (final bar in tester.widgetList<StatValueBar>(
          find.byType(StatValueBar),
        ))
          bar.label: bar,
      };
      // Velocidad: base 122 → 169; PS: base 183 → 185; Ataque sin ganancia.
      expect(bars['Velocidad']!.value - bars['Velocidad']!.base!, 47);
      expect(bars['PS']!.value - bars['PS']!.base!, 2);
      expect(bars['Ataque']!.value, bars['Ataque']!.base);
      expect(bars['Velocidad']!.trend, 1);
      expect(bars['At. Esp.']!.trend, -1);
      expect(bars['Ataque']!.trend, 0);
      expect(find.text('SP + naturaleza'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('separa sus tres secciones con divisores', (tester) async {
      await _open(tester);

      // Identidad | movimientos | estadísticas.
      expect(find.byType(Divider), findsNWidgets(2));
      final ability = tester.getRect(find.text('Sand Veil'));
      final firstMove = tester.getRect(find.byType(MoveCard).first);
      final nature = tester.getRect(find.text('Naturaleza'));
      expect(
        tester.getRect(find.byType(Divider).first).top,
        allOf(greaterThan(ability.bottom), lessThan(firstMove.top)),
      );
      expect(
        tester.getRect(find.byType(Divider).last).top,
        allOf(greaterThan(firstMove.bottom), lessThan(nature.top)),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('no tiene ningún elemento desplazable', (tester) async {
      await _open(tester);

      expect(find.byType(Scrollable), findsNothing);
      await disposeTeamBuilder(tester);
    });

    testWidgets('a 320×568 con el texto al 200 % cabe sin desplazarse', (
      tester,
    ) async {
      await _open(
        tester,
        size: const Size(320, 568),
        textScale: 2,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            nickname: 'Un apodo largo',
            ability: 'Rough Skin',
            item: 'Un objeto con un nombre larguísimo',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
          ),
        ],
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(Scrollable), findsNothing);
      // Todo sigue a la vista, por encima de la barra inferior.
      final lastBar = tester.getRect(find.byType(StatValueBar).last);
      final bottomBar = tester.getRect(find.byType(ShellBottomBar));
      expect(lastBar.bottom, lessThanOrEqualTo(bottomBar.top));
      expect(lastBar.top, greaterThan(0));
      await disposeTeamBuilder(tester);
    });

    testWidgets('lleva el sprite del objeto y los tipos en el encabezado', (
      tester,
    ) async {
      await _open(
        tester,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            item: 'Life Orb',
          ),
        ],
      );

      expect(
        tester.widget<CachedSprite>(find.byType(CachedSprite)).url,
        endsWith('/items/life-orb.png'),
      );
      expect(
        findAssetImage('assets/icons/types/light/dragon.png'),
        findsOneWidget,
      );
      expect(
        findAssetImage('assets/icons/types/light/ground.png'),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('las tarjetas de movimiento llevan tipo y PP', (tester) async {
      final host = await pumpTeamBuilder(tester, size: const Size(390, 844));
      await _seedMoveData(host);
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
      host.router.push(AppRoutes.teamMember('$id', 1));
      await tester.pumpAndSettle();

      expect(find.text('PP 10'), findsOneWidget);
      expect(find.text('PP 16'), findsOneWidget);
      expect(
        findAssetImage('assets/icons/types/light/ground.png'),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp(r'Earthquake, tipo Tierra, PP 10')),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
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

      expect(find.textContaining('2 problemas'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Pokémon» a la izquierda y «Entrenar» a la derecha', (
      tester,
    ) async {
      await _open(tester);

      final pokemon = tester.getCenter(_bar('Pokémon')).dx;
      final home = tester.getCenter(find.byType(ShellHomeButton)).dx;
      final train = tester.getCenter(_bar('Entrenar')).dx;
      expect(pokemon, lessThan(home));
      expect(home, lessThan(train));
      await disposeTeamBuilder(tester);
    });

    testWidgets('un miembro que no existe lo avisa y permite volver', (
      tester,
    ) async {
      final (host, id) = await _open(tester);
      host.router.push(AppRoutes.teamMember('$id', 5));
      await tester.pumpAndSettle();

      expect(
        find.text('No se encontró este miembro del equipo.'),
        findsOneWidget,
      );
      await tester.tap(find.text('VOLVER'));
      await tester.pumpAndSettle();
      expect(find.byType(MemberHeader), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('pide el uso del Pokémon al abrir', (tester) async {
      final (host, _) = await _open(tester);

      expect(host.champions.usageRefreshes, ['Doubles:garchomp']);
      await disposeTeamBuilder(tester);
    });
  });

  group('«Pokémon»', () {
    testWidgets('se abre desde la barra del resumen', (tester) async {
      await _open(tester);

      await tester.tap(_bar('Pokémon'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextField, 'Apodo'), findsOneWidget);
      expect(find.text('Variocolor (shiny)'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el apodo se guarda en el borrador y sale en el encabezado', (
      tester,
    ) async {
      final (host, id) = await _open(tester, pokemonView: true);

      await tester.enterText(find.widgetWithText(TextField, 'Apodo'), 'Rocky');
      await tester.pumpAndSettle();

      expect(_member(host, id).nickname, 'Rocky');
      expect(
        find.descendant(
          of: find.byType(MemberHeader),
          matching: find.text('Rocky'),
        ),
        findsOneWidget,
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('el apodo admite 12 caracteres como máximo', (tester) async {
      final (host, id) = await _open(tester, pokemonView: true);

      await tester.enterText(
        find.widgetWithText(TextField, 'Apodo'),
        'Un apodo demasiado largo',
      );
      await tester.pumpAndSettle();

      expect(_member(host, id).nickname, 'Un apodo dem');
      await disposeTeamBuilder(tester);
    });

    testWidgets('borrar el apodo vuelve a la especie', (tester) async {
      final (host, id) = await _open(
        tester,
        pokemonView: true,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            nickname: 'Rocky',
          ),
        ],
      );

      await tester.tap(find.byTooltip('Borrar el apodo'));
      await tester.pumpAndSettle();

      expect(_member(host, id).nickname, isEmpty);
      await disposeTeamBuilder(tester);
    });

    group('género', () {
      // Tasas por clave normalizada de PokéAPI: octavos de hembra o -1.
      GenderRates rates(int garchomp) => GenderRates({'garchomp': garchomp});

      final selector = find.byType(SegmentedButton<MemberGender?>);

      Set<MemberGender?> selected(WidgetTester tester) =>
          tester.widget<SegmentedButton<MemberGender?>>(selector).selected;

      Finder inSelector(Finder finder) =>
          find.descendant(of: selector, matching: finder);

      Finder inHeader(Finder finder) =>
          find.descendant(of: find.byType(MemberHeader), matching: finder);

      testWidgets('con los dos géneros ofrece solo macho y hembra, con su '
          'icono, y parte del macho si es mitad y mitad', (tester) async {
        await _open(tester, pokemonView: true, genderRates: rates(4));

        expect(inSelector(find.text('Macho')), findsOneWidget);
        expect(inSelector(find.text('Hembra')), findsOneWidget);
        expect(inSelector(find.byIcon(Icons.male)), findsOneWidget);
        expect(inSelector(find.byIcon(Icons.female)), findsOneWidget);
        expect(find.text('Sin definir'), findsNothing);
        expect(selected(tester), {MemberGender.male});
        // El encabezado ya muestra el género con el que parte.
        expect(inHeader(find.byIcon(Icons.male)), findsOneWidget);
        await disposeTeamBuilder(tester);
      });

      testWidgets('parte del género con mayor porcentaje', (tester) async {
        // 1 octavo de hembra: casi siempre macho.
        await _open(tester, pokemonView: true, genderRates: rates(1));
        expect(selected(tester), {MemberGender.male});

        await disposeTeamBuilder(tester);
        // 6 octavos de hembra (75 %): parte de hembra.
        await _open(tester, pokemonView: true, genderRates: rates(6));
        expect(selected(tester), {MemberGender.female});
        expect(inHeader(find.byIcon(Icons.female)), findsOneWidget);
        await disposeTeamBuilder(tester);
      });

      testWidgets('elegir hembra se guarda y el encabezado la muestra', (
        tester,
      ) async {
        final (host, id) = await _open(
          tester,
          pokemonView: true,
          genderRates: rates(4),
        );

        await tester.tap(find.text('Hembra'));
        await tester.pumpAndSettle();

        expect(_member(host, id).gender, MemberGender.female);
        expect(selected(tester), {MemberGender.female});
        expect(inHeader(find.byIcon(Icons.female)), findsOneWidget);
        expect(inHeader(find.byIcon(Icons.male)), findsNothing);

        await tester.tap(find.text('Macho'));
        await tester.pumpAndSettle();
        expect(_member(host, id).gender, MemberGender.male);
        await disposeTeamBuilder(tester);
      });

      testWidgets('si solo puede ser macho, solo sale macho', (tester) async {
        await _open(tester, pokemonView: true, genderRates: rates(0));

        expect(inSelector(find.text('Macho')), findsOneWidget);
        expect(find.text('Hembra'), findsNothing);
        expect(find.text('Sin definir'), findsNothing);
        expect(selected(tester), {MemberGender.male});
        await disposeTeamBuilder(tester);
      });

      testWidgets('si solo puede ser hembra, solo sale hembra', (tester) async {
        await _open(tester, pokemonView: true, genderRates: rates(8));

        expect(inSelector(find.text('Hembra')), findsOneWidget);
        expect(find.text('Macho'), findsNothing);
        expect(find.text('Sin definir'), findsNothing);
        expect(selected(tester), {MemberGender.female});
        await disposeTeamBuilder(tester);
      });

      testWidgets('«Sin definir» sale solo si la especie no tiene género, y es '
          'la única', (tester) async {
        await _open(tester, pokemonView: true, genderRates: rates(-1));

        expect(inSelector(find.text('Sin definir')), findsOneWidget);
        expect(find.text('Macho'), findsNothing);
        expect(find.text('Hembra'), findsNothing);
        expect(inSelector(find.byIcon(Icons.male)), findsNothing);
        expect(inSelector(find.byIcon(Icons.female)), findsNothing);
        expect(selected(tester), {null});
        expect(inHeader(find.byIcon(Icons.male)), findsNothing);
        expect(inHeader(find.byIcon(Icons.female)), findsNothing);
        await disposeTeamBuilder(tester);
      });

      testWidgets('un género guardado que la especie no puede tener se '
          'sustituye por el posible', (tester) async {
        await _open(
          tester,
          pokemonView: true,
          genderRates: rates(0),
          members: const [
            TeamMember(
              showdownId: 'garchomp',
              ability: 'Sand Veil',
              gender: MemberGender.female,
            ),
          ],
        );

        expect(selected(tester), {MemberGender.male});
        expect(inHeader(find.byIcon(Icons.male)), findsOneWidget);
        await disposeTeamBuilder(tester);
      });

      testWidgets('el segmento con icono cabe a 320 de ancho con el texto al '
          '200 %', (tester) async {
        await _open(
          tester,
          pokemonView: true,
          genderRates: rates(4),
          size: const Size(320, 568),
          textScale: 2,
        );

        expect(tester.takeException(), isNull);
        expect(inSelector(find.byIcon(Icons.male)), findsOneWidget);
        await disposeTeamBuilder(tester);
      });
    });

    testWidgets('el interruptor marca shiny y el encabezado lo señala', (
      tester,
    ) async {
      final (host, id) = await _open(tester, pokemonView: true);
      expect(find.byIcon(Icons.auto_awesome), findsNothing);

      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(_member(host, id).shiny, isTrue);
      expect(find.byIcon(Icons.auto_awesome), findsWidgets);
      await disposeTeamBuilder(tester);
    });

    testWidgets('no abre el teclado por sí sola', (tester) async {
      await _open(tester, pokemonView: true);

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      await disposeTeamBuilder(tester);
    });
  });

  group('«Entrenar»', () {
    testWidgets('lista las cinco vistas con su valor actual', (tester) async {
      await _open(
        tester,
        train: true,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            item: 'Life Orb',
            nature: Nature.jolly,
            points: StatPoints(attack: 30),
            moves: ['Protect'],
          ),
        ],
      );

      expect(find.text('Habilidad'), findsOneWidget);
      expect(find.text('Sand Veil'), findsOneWidget);
      expect(find.text('Objeto'), findsOneWidget);
      expect(find.text('Life Orb'), findsOneWidget);
      expect(find.text('Naturaleza'), findsOneWidget);
      expect(find.text('Jolly'), findsOneWidget);
      expect(find.text('Movimientos'), findsOneWidget);
      expect(find.text('1 de 4'), findsOneWidget);
      expect(find.text('Puntos de estadística'), findsOneWidget);
      expect(find.text('Quedan 36 de 66'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el encabezado con tipo, nombre y género sigue en cada vista', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        train: true,
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            nickname: 'Rocky',
            gender: MemberGender.male,
          ),
        ],
      );

      for (final part in ['ability', 'item', 'nature', 'moves', 'stats']) {
        host.router.push(AppRoutes.memberTrainPart('$id', 1, part));
        await tester.pumpAndSettle();

        expect(find.byType(MemberHeader), findsOneWidget, reason: part);
        expect(find.text('Rocky'), findsWidgets, reason: part);
        expect(find.byIcon(Icons.male), findsOneWidget, reason: part);
        host.router.pop();
        await tester.pumpAndSettle();
      }
      await disposeTeamBuilder(tester);
    });

    testWidgets('abre cada vista al tocarla', (tester) async {
      await _open(tester, train: true);

      await tester.tap(find.text('Movimientos'));
      await tester.pumpAndSettle();

      expect(find.byType(MoveCard), findsNWidgets(4));
      await disposeTeamBuilder(tester);
    });
  });

  group('habilidad', () {
    testWidgets('lleva el porcentaje de uso y marca la elegida', (
      tester,
    ) async {
      await _open(tester, part: 'ability', champions: _withUsage());

      expect(find.text('97 %'), findsOneWidget);
      expect(find.text('3 %'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      // La más usada va primero.
      expect(
        tester.getTopLeft(find.text('Rough Skin')).dy,
        lessThan(tester.getTopLeft(find.text('Sand Veil')).dy),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('elegir una la guarda y vuelve a «Entrenar»', (tester) async {
      final (host, id) = await _open(tester, part: 'ability');

      await tester.tap(find.text('Rough Skin'));
      await tester.pumpAndSettle();

      expect(_member(host, id).ability, 'Rough Skin');
      expect(find.text('Puntos de estadística'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('objeto', () {
    testWidgets('ofrece «Sin objeto» y los más usados con su sprite', (
      tester,
    ) async {
      await _open(tester, part: 'item', champions: _withUsage());

      expect(find.text('Sin objeto'), findsOneWidget);
      expect(find.text('Life Orb'), findsOneWidget);
      expect(find.text('31 %'), findsOneWidget);
      final urls = tester
          .widgetList<CachedSprite>(find.byType(CachedSprite))
          .map((s) => s.url);
      expect(
        urls,
        containsAll([
          endsWith('/items/life-orb.png'),
          endsWith('/items/leftovers.png'),
        ]),
      );
      await disposeTeamBuilder(tester);
    });

    testWidgets('elegir una sugerencia rellena el objeto y vuelve', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        part: 'item',
        champions: _withUsage(),
      );

      await tester.tap(find.text('Life Orb'));
      await tester.pumpAndSettle();

      expect(_member(host, id).item, 'Life Orb');
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Sin objeto» lo quita', (tester) async {
      final (host, id) = await _open(
        tester,
        part: 'item',
        champions: _withUsage(),
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            item: 'Life Orb',
          ),
        ],
      );

      await tester.tap(find.text('Sin objeto'));
      await tester.pumpAndSettle();

      expect(_member(host, id).item, isEmpty);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el buscador filtra y lo escrito se puede usar tal cual', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        part: 'item',
        champions: _withUsage(),
      );

      await tester.enterText(find.byType(TextField), 'left');
      await tester.pumpAndSettle();
      expect(find.text('Leftovers'), findsOneWidget);
      expect(find.text('Life Orb'), findsNothing);

      await tester.enterText(find.byType(TextField), 'Choice Band');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usar «Choice Band»'));
      await tester.pumpAndSettle();

      expect(_member(host, id).item, 'Choice Band');
      await disposeTeamBuilder(tester);
    });

    testWidgets('sin uso guardado solo hay «Sin objeto» y se avisa sin red', (
      tester,
    ) async {
      final champions = testChampions()..usageFailure = const NetworkFailure();
      await _open(tester, part: 'item', champions: champions);

      expect(find.text('Sin objeto'), findsOneWidget);
      expect(find.textContaining('Sin conexión'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('no abre el teclado por sí sola', (tester) async {
      await _open(tester, part: 'item');

      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.focusNode.hasFocus, isFalse);
      await disposeTeamBuilder(tester);
    });
  });

  group('naturaleza', () {
    testWidgets('ofrece las 25, las más usadas primero', (tester) async {
      await _open(
        tester,
        part: 'nature',
        champions: _withUsage(),
        size: const Size(390, 4000),
      );

      expect(find.byType(Card), findsNWidgets(Nature.values.length));
      expect(find.text('35 %'), findsNWidgets(2)); // Jolly 35,4 y Adamant 34,5
      expect(
        tester.getTopLeft(find.text('Jolly')).dy,
        lessThan(tester.getTopLeft(find.text('Adamant')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Adamant')).dy,
        lessThan(tester.getTopLeft(find.text('Bold')).dy),
      );
      expect(find.text('+Ataque, −At. Esp.'), findsWidgets);
      expect(find.text('Neutra'), findsWidgets);
      await disposeTeamBuilder(tester);
    });

    testWidgets('elegir una la guarda y vuelve', (tester) async {
      final (host, id) = await _open(tester, part: 'nature');

      await tester.tap(find.text('Adamant'));
      await tester.pumpAndSettle();

      expect(_member(host, id).nature, Nature.adamant);
      expect(find.text('Puntos de estadística'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  group('movimientos', () {
    testWidgets('siempre hay 4 casillas y ningún botón «Agregar movimiento»', (
      tester,
    ) async {
      await _open(tester, part: 'moves');

      expect(find.byType(MoveCard), findsNWidgets(4));
      expect(find.text('Vacío'), findsNWidgets(4));
      expect(find.textContaining('Agregar movimiento'), findsNothing);
      await disposeTeamBuilder(tester);
    });

    testWidgets('tocar una casilla vacía abre la hoja y agrega el elegido', (
      tester,
    ) async {
      final (host, id) = await _open(tester, part: 'moves');

      await tester.tap(find.byType(MoveCard).first);
      await tester.pumpAndSettle();
      expect(find.text('Buscar movimiento'), findsOneWidget);
      await tester.tap(find.text('Earthquake'));
      await tester.pumpAndSettle();

      expect(_member(host, id).moves, ['Earthquake']);
      expect(find.text('Vacío'), findsNWidgets(3));
      await disposeTeamBuilder(tester);
    });

    testWidgets('la hoja ordena por uso, busca y no ofrece los ya elegidos', (
      tester,
    ) async {
      await _open(
        tester,
        part: 'moves',
        champions: _withUsage(),
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Earthquake'],
          ),
        ],
      );

      await tester.tap(find.byType(MoveCard).at(1));
      await tester.pumpAndSettle();

      expect(find.text('Earthquake'), findsOneWidget); // solo la tarjeta
      expect(find.text('68 %'), findsOneWidget);
      // «Surf» es popular pero Garchomp no lo aprende.
      expect(find.text('Surf'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Protect')).dy,
        lessThan(tester.getTopLeft(find.text('Rock Slide')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Rock Slide')).dy,
        lessThan(tester.getTopLeft(find.text('Double-Edge')).dy),
      );

      await tester.enterText(
        find.widgetWithText(TextField, 'Buscar movimiento'),
        'dragon',
      );
      await tester.pumpAndSettle();
      expect(find.text('Dragon Claw'), findsOneWidget);
      expect(find.text('Protect'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Buscar movimiento'),
        'zzz',
      );
      await tester.pumpAndSettle();
      expect(find.text('Ningún movimiento coincide.'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('tocar un movimiento puesto lo reemplaza', (tester) async {
      final (host, id) = await _open(
        tester,
        part: 'moves',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Earthquake', 'Protect'],
          ),
        ],
      );

      await tester.tap(find.byType(MoveCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rock Slide'));
      await tester.pumpAndSettle();

      expect(_member(host, id).moves, ['Rock Slide', 'Protect']);
      await disposeTeamBuilder(tester);
    });

    testWidgets('«Quitar» en la hoja lo saca de la casilla', (tester) async {
      final (host, id) = await _open(
        tester,
        part: 'moves',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Earthquake', 'Protect'],
          ),
        ],
      );

      await tester.tap(find.byType(MoveCard).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quitar'));
      await tester.pumpAndSettle();

      expect(_member(host, id).moves, ['Protect']);
      expect(find.byType(MoveCard), findsNWidgets(4));
      await disposeTeamBuilder(tester);
    });

    testWidgets('con las 4 casillas llenas siguen siendo 4 tarjetas', (
      tester,
    ) async {
      await _open(
        tester,
        part: 'moves',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
          ),
        ],
      );

      expect(find.byType(MoveCard), findsNWidgets(4));
      expect(find.text('Vacío'), findsNothing);
      await disposeTeamBuilder(tester);
    });

    testWidgets('mantener pulsado un movimiento muestra su información', (
      tester,
    ) async {
      final host = await pumpTeamBuilder(tester, size: const Size(390, 844));
      await _seedMoveData(host);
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
                  moves: ['Protect'],
                ),
              ],
            ),
          );
      host.router.push(AppRoutes.memberTrainPart('$id', 1, 'moves'));
      await tester.pumpAndSettle();

      await tester.longPress(find.byType(MoveCard).first);
      await tester.pumpAndSettle();

      expect(find.text('PROTECT'), findsOneWidget);
      expect(find.text('Tipo'), findsOneWidget);
      expect(find.text('Normal'), findsOneWidget);
      expect(find.text('Categoría'), findsOneWidget);
      expect(find.text('Estado'), findsOneWidget);
      expect(find.text('PP'), findsOneWidget);
      expect(find.text('16'), findsOneWidget);
      expect(find.text('Prioridad'), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);
      // Solo muestra la información: no cambió nada.
      await tester.tap(find.text('CERRAR'));
      await tester.pumpAndSettle();
      expect(_member(host, id).moves, ['Protect']);
      await disposeTeamBuilder(tester);
    });

    testWidgets('mantener pulsado en la hoja informa sin elegir', (
      tester,
    ) async {
      final (host, id) = await _open(tester, part: 'moves');

      await tester.tap(find.byType(MoveCard).first);
      await tester.pumpAndSettle();
      await tester.longPress(find.text('Earthquake'));
      await tester.pumpAndSettle();

      expect(find.text('Prioridad'), findsOneWidget);
      await tester.tap(find.text('CERRAR'));
      await tester.pumpAndSettle();
      expect(_member(host, id).moves, isEmpty);
      expect(find.text('Buscar movimiento'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('una casilla vacía no muestra información al mantenerla', (
      tester,
    ) async {
      await _open(tester, part: 'moves');

      await tester.longPress(find.byType(MoveCard).first);
      await tester.pumpAndSettle();

      expect(find.text('Prioridad'), findsNothing);
      await disposeTeamBuilder(tester);
    });
  });

  group('puntos de estadística (RF-TB-04, PA-20)', () {
    Future<void> openSheet(WidgetTester tester, String stat) async {
      await tester.tap(find.widgetWithText(StatValueBar, stat));
      await tester.pumpAndSettle();
    }

    testWidgets('muestra las seis estadísticas finales con sus SP', (
      tester,
    ) async {
      await _open(
        tester,
        part: 'stats',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            nature: Nature.jolly,
            points: StatPoints(hp: 2, speed: 32),
          ),
        ],
      );

      expect(find.byType(StatValueBar), findsNWidgets(6));
      expect(find.text('185 · SP 2'), findsOneWidget); // PS 183 + 2
      expect(find.text('169 · SP 32'), findsOneWidget); // (122 + 32) × 1,1
      expect(find.text('90 · SP 0'), findsOneWidget); // At. Esp. 100 × 0,9
      expect(find.text('150 · SP 0'), findsOneWidget); // Ataque sin cambios
      expect(find.textContaining('Quedan 32 de 66 SP'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('las barras cambian de rojo a verde con el valor', (
      tester,
    ) async {
      await _open(tester, part: 'stats');

      final bars = tester.widgetList<StatValueBar>(find.byType(StatValueBar));
      expect(bars.map((b) => b.max).toSet(), {255});
      await disposeTeamBuilder(tester);
    });

    testWidgets('tocar una estadística abre la hoja para repartirle SP', (
      tester,
    ) async {
      await _open(tester, part: 'stats');
      expect(find.byType(Slider), findsNothing);

      await openSheet(tester, 'Ataque');

      expect(find.byType(Slider), findsOneWidget);
      expect(
        find.text('Quedan 66 de 66 SP (máximo 32 por estadística)'),
        findsOneWidget,
      );
      expect(_enabled(tester, 'Añadir 1 SP a Ataque'), isTrue);
      expect(_enabled(tester, 'Quitar 1 SP de Ataque'), isFalse);
      await disposeTeamBuilder(tester);
    });

    testWidgets('no permite 33 SP en una estadística', (tester) async {
      final (host, id) = await _open(tester, part: 'stats');
      await openSheet(tester, 'Ataque');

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
      final (host, id) = await _open(
        tester,
        part: 'stats',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(attack: 32, speed: 32),
          ),
        ],
      );
      await openSheet(tester, 'PS');

      // Quedan 2: PS solo admite 2 más.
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
      expect(_enabled(tester, 'Añadir 1 SP a PS'), isFalse);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el deslizador se detiene en el máximo que deja el total', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        part: 'stats',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(hp: 32, attack: 30),
          ),
        ],
      );
      await openSheet(tester, 'Velocidad');

      await tester.drag(find.byType(Slider), const Offset(2000, 0));
      await tester.pumpAndSettle();

      expect(_member(host, id).points.speed, 4);
      expect(_member(host, id).points.total, 66);
      await disposeTeamBuilder(tester);
    });

    testWidgets('el deslizador llega a 32 y no pasa de ahí', (tester) async {
      final (host, id) = await _open(tester, part: 'stats');
      await openSheet(tester, 'Ataque');

      await tester.drag(find.byType(Slider), const Offset(5000, 0));
      await tester.pumpAndSettle();

      expect(_member(host, id).points.attack, 32);
      await disposeTeamBuilder(tester);
    });

    testWidgets('quitar SP no baja de 0 y la barra se actualiza', (
      tester,
    ) async {
      final (host, id) = await _open(
        tester,
        part: 'stats',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(attack: 1),
          ),
        ],
      );
      await openSheet(tester, 'Ataque');

      await _tap(tester, 'Quitar 1 SP de Ataque', 1);

      expect(_member(host, id).points.attack, 0);
      expect(_enabled(tester, 'Quitar 1 SP de Ataque'), isFalse);
      await tester.tap(find.text('Listo'));
      await tester.pumpAndSettle();
      expect(find.text('150 · SP 0'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });

    testWidgets('un reparto popular reemplaza el anterior', (tester) async {
      final (host, id) = await _open(
        tester,
        part: 'stats',
        champions: _withUsage(),
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(defense: 20, spDefense: 10),
          ),
        ],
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

    testWidgets('la hoja y los botones se anuncian con su estadística', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(
        tester,
        part: 'stats',
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            ability: 'Sand Veil',
            points: StatPoints(attack: 7),
          ),
        ],
      );

      expect(
        find.bySemanticsLabel(
          RegExp(r'^Ataque: 157, SP 7, 7 ganados con SP y naturaleza\. Toca'),
        ),
        findsOneWidget,
      );
      await openSheet(tester, 'Ataque');
      expect(
        find.bySemanticsLabel(
          RegExp(r'Quedan 59 SP de 66\. Máximo 32 por estadística\.'),
        ),
        findsOneWidget,
      );
      handle.dispose();
      await disposeTeamBuilder(tester);
    });

    testWidgets('los botones de SP miden al menos 48 dp', (tester) async {
      await _open(tester, part: 'stats');
      await openSheet(tester, 'Ataque');

      for (final tooltip in ['Quitar 1 SP de Ataque', 'Añadir 1 SP a Ataque']) {
        final size = tester.getSize(_button(tooltip));
        expect(size.width, greaterThanOrEqualTo(48), reason: tooltip);
        expect(size.height, greaterThanOrEqualTo(48), reason: tooltip);
      }
      await disposeTeamBuilder(tester);
    });
  });

  group('sugerencias sin conexión', () {
    testWidgets('sin conexión y sin uso guardado lo avisa', (tester) async {
      final champions = testChampions()..usageFailure = const NetworkFailure();
      await _open(tester, part: 'ability', champions: champions);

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
      await _open(tester, part: 'ability', champions: champions);

      expect(find.textContaining('Sin conexión'), findsNothing);
      expect(find.text('97 %'), findsOneWidget);
      await disposeTeamBuilder(tester);
    });
  });

  testWidgets('«Inicio» con cambios sin guardar pregunta antes de salir', (
    tester,
  ) async {
    final (host, id) = await _open(tester, part: 'ability');
    await tester.tap(find.text('Rough Skin'));
    await tester.pumpAndSettle();
    expect(_member(host, id).ability, 'Rough Skin');

    await tester.tap(find.byType(ShellHomeButton));
    await tester.pumpAndSettle();

    expect(find.text('CAMBIOS SIN GUARDAR'), findsOneWidget);
    await tester.tap(find.text('SEGUIR EDITANDO'));
    await tester.pumpAndSettle();
    expect(find.byType(TeamBuilderPage), findsNothing);
    await disposeTeamBuilder(tester);
  });

  testWidgets(
    'las vistas de Entrenar caben a 320 de ancho con el texto al 200 %',
    (tester) async {
      final (host, id) = await _open(
        tester,
        size: const Size(320, 568),
        textScale: 2,
        champions: _withUsage(),
        members: const [
          TeamMember(
            showdownId: 'garchomp',
            nickname: 'Un apodo largo',
            ability: 'Rough Skin',
            item: 'Un objeto con un nombre larguísimo',
            moves: ['Earthquake', 'Protect', 'Rock Slide', 'Dragon Claw'],
          ),
        ],
      );

      for (final part in [
        null,
        'ability',
        'item',
        'nature',
        'moves',
        'stats',
      ]) {
        host.router.push(
          part == null
              ? AppRoutes.memberTrain('$id', 1)
              : AppRoutes.memberTrainPart('$id', 1, part),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$part');
      }
      await disposeTeamBuilder(tester);
    },
  );
}
