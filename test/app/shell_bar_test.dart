import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:regi_dex/app/app_shell.dart';
import 'package:regi_dex/app/favorite_pins.dart';
import 'package:regi_dex/app/providers.dart';
import 'package:regi_dex/app/shell_bar.dart';
import 'package:regi_dex/app/shell_status.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/database/app_database.dart';
import 'package:regi_dex/core/sync/sync_status.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../core/connectivity/connectivity_fakes.dart';
import '../core/database/database_test_helpers.dart';
import '../helpers/ui_test_helpers.dart';

import 'package:regi_dex/l10n/l10n.dart';

/// Pantalla de prueba que publica acciones en la barra inferior.
class _Page extends StatefulWidget {
  const _Page({
    required this.log,
    this.guard,
    this.secondEnabled = true,
    this.showAll = true,
  });

  final List<String> log;
  final Future<bool> Function()? guard;
  final bool secondEnabled;
  final bool showAll;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  var _count = 0;

  @override
  Widget build(BuildContext context) => ShellBarScope(
    homeGuard: widget.guard,
    left: [
      ShellBarAction(
        icon: Icons.add,
        label: 'Agregar',
        onPressed: () => widget.log.add('agregar'),
      ),
      if (widget.showAll)
        ShellBarAction(
          icon: Icons.save_outlined,
          label: 'Guardar',
          onPressed: widget.secondEnabled
              ? () => widget.log.add('guardar')
              : null,
        ),
    ],
    right: [
      ShellBarAction(
        icon: Icons.edit_outlined,
        label: 'Editar',
        onPressed: () => setState(() => _count++),
      ),
    ],
    child: Center(child: Text('Cuenta $_count')),
  );
}

/// Pantalla que se reconstruye cuando cambia [_tick] y publica su cuenta.
final _tick = ValueNotifier<int>(0);

class _Ticker extends StatelessWidget {
  const _Ticker();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: _tick,
    builder: (context, value, _) => ShellBarScope(
      left: [ShellBarAction(icon: Icons.timer, label: 'Cuenta$value')],
      child: const Center(child: Text('Reloj')),
    ),
  );
}

Future<GoRouter> _pump(
  WidgetTester tester, {
  required List<String> log,
  Future<bool> Function()? guard,
  bool secondEnabled = true,
}) async {
  useScreen(tester, const Size(390, 844));
  reduceMotion(tester);
  final db = createTestDatabase();
  addTearDown(db.close);
  final router = GoRouter(
    initialLocation: '/a',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) =>
                const Center(child: Text('Inicio real')),
          ),
          GoRoute(
            path: '/a',
            builder: (context, state) =>
                _Page(log: log, guard: guard, secondEnabled: secondEnabled),
          ),
          GoRoute(
            path: '/b',
            builder: (context, state) =>
                const Center(child: Text('Otra pantalla')),
          ),
          GoRoute(path: '/d', builder: (context, state) => const _Ticker()),
          GoRoute(
            path: '/c',
            builder: (context, state) => _Page(log: log, showAll: false),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        networkSourceProvider.overrideWithValue(FakeNetworkSource()),
        healthCheckerProvider.overrideWithValue(FakeHealthChecker()),
        appDatabaseProvider.overrideWithValue(db),
        favoritePinsProvider.overrideWithValue(null),
        syncMetadataStreamProvider.overrideWithValue(
          const Stream<List<SyncMetadataRow>>.empty(),
        ),
        serviceStatusProvider.overrideWith(
          (ref) => Stream.value(
            const ConnectivitySnapshot(
              status: ServiceStatus.online,
              networkKind: NetworkKind.wifi,
            ),
          ),
        ),
        syncStatusProvider.overrideWith(
          (ref) => Stream.value(SyncStatus.inactiva),
        ),
        lastSyncAtProvider.overrideWith((ref) => Stream.value(null)),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        routerConfig: router,
        theme: RegiThemes.build(RegiVariant.regirock, Brightness.light),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

Finder _bar(String label) => find.bySemanticsLabel(label);

void main() {
  testWidgets(
    'las acciones de la pantalla salen a cada lado de «Inicio», en orden',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, log: []);

      final order = [
        for (final label in ['Agregar', 'Guardar', 'Inicio', 'Editar'])
          tester.getCenter(find.text(label)).dx,
      ];
      expect(order, [...order]..sort());
      // «Inicio» queda en el centro de la barra.
      expect(tester.getCenter(find.text('Inicio')).dx, closeTo(195, 20));
      expect(_bar('Agregar'), findsOneWidget);
      handle.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  testWidgets('tocar una acción la ejecuta y una deshabilitada no responde', (
    tester,
  ) async {
    final log = <String>[];
    await _pump(tester, log: log, secondEnabled: false);

    await tester.tap(find.text('Agregar'));
    await tester.tap(find.text('Guardar'), warnIfMissed: false);

    expect(log, ['agregar']);
    expect(
      tester
          .widget<ShellBarButton>(
            find.widgetWithText(ShellBarButton, 'Guardar'),
          )
          .onPressed,
      isNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('las acciones se vuelven a publicar con el estado actual', (
    tester,
  ) async {
    await _pump(tester, log: []);

    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar'));
    await tester.pumpAndSettle();

    expect(find.text('Cuenta 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('cambiar de pantalla quita las acciones y solo queda «Inicio»', (
    tester,
  ) async {
    final router = await _pump(tester, log: []);

    router.go('/b');
    await tester.pumpAndSettle();

    expect(find.text('Otra pantalla'), findsOneWidget);
    expect(find.text('Agregar'), findsNothing);
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Inicio'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('la pantalla nueva reemplaza a las acciones de la anterior', (
    tester,
  ) async {
    final router = await _pump(tester, log: []);

    router.go('/c');
    await tester.pumpAndSettle();

    expect(find.text('Agregar'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets(
    'una pantalla tapada por otra no pisa la barra de la que está a la vista',
    (tester) async {
      _tick.value = 0;
      final router = await _pump(tester, log: []);
      router.go('/d');
      await tester.pumpAndSettle();
      expect(find.text('Cuenta0'), findsOneWidget);

      unawaited(router.push('/c'));
      await tester.pumpAndSettle();
      expect(find.text('Agregar'), findsOneWidget);

      // La de abajo se reconstruye, pero no toca la barra.
      _tick.value = 1;
      await tester.pumpAndSettle();
      expect(find.text('Agregar'), findsOneWidget);
      expect(find.text('Cuenta1'), findsNothing);

      // Al volver, publica de nuevo con lo último.
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text('Cuenta1'), findsOneWidget);
      expect(find.text('Agregar'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  group('«Inicio»', () {
    testWidgets('sin guarda navega a Inicio', (tester) async {
      await _pump(tester, log: []);

      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();

      expect(find.text('Inicio real'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('con guarda que devuelve false se queda en la pantalla', (
      tester,
    ) async {
      var asked = 0;
      await _pump(
        tester,
        log: [],
        guard: () async {
          asked++;
          return false;
        },
      );

      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();

      expect(asked, 1);
      expect(find.text('Inicio real'), findsNothing);
      expect(find.text('Cuenta 0'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('con guarda que devuelve true navega', (tester) async {
      await _pump(tester, log: [], guard: () async => true);

      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();

      expect(find.text('Inicio real'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });

  group('vibración leve', () {
    late List<Object?> haptics;

    setUp(() {
      haptics = [];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'HapticFeedback.vibrate') {
              haptics.add(call.arguments);
            }
            return null;
          });
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('los botones de acción y «Inicio» vibran al tocarlos', (
      tester,
    ) async {
      await _pump(tester, log: []);

      await tester.tap(find.text('Agregar'));
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(haptics, [
        'HapticFeedbackType.lightImpact',
        'HapticFeedbackType.lightImpact',
      ]);

      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();
      expect(haptics, hasLength(3));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });

    testWidgets('una acción deshabilitada no vibra', (tester) async {
      await _pump(tester, log: [], secondEnabled: false);

      await tester.tap(find.text('Guardar'), warnIfMissed: false);

      expect(haptics, isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  });

  testWidgets('los botones de acción miden al menos 48 dp', (tester) async {
    await _pump(tester, log: []);

    for (final label in ['Agregar', 'Guardar', 'Editar']) {
      final size = tester.getSize(find.widgetWithText(ShellBarButton, label));
      expect(size.width, greaterThanOrEqualTo(48), reason: label);
      expect(size.height, greaterThanOrEqualTo(48), reason: label);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('la barra no desborda con el texto al 200 % en 320 de ancho', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 640), textScale: 2);
    await _pump(tester, log: []);
    useScreen(tester, const Size(320, 640), textScale: 2);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
