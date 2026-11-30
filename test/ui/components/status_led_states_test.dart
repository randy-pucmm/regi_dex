// El indicador de conexión en sus cuatro estados (RD-41, PA-12, IND-05): el
// lente, su detalle y las marcas de la cabecera salen de la misma función que
// usa la app (`buildShellStatus`), en español y en inglés.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:regi_dex/app/shell_status.dart';
import 'package:regi_dex/core/connectivity/service_status.dart';
import 'package:regi_dex/core/error/failure.dart';
import 'package:regi_dex/core/sync/sync_status.dart';
import 'package:regi_dex/l10n/l10n.dart';
import 'package:regi_dex/ui/components/hub_buttons.dart';
import 'package:regi_dex/ui/components/indicator_glyph.dart';
import 'package:regi_dex/ui/components/led_eyes.dart';
import 'package:regi_dex/ui/components/pokedex_shell.dart';
import 'package:regi_dex/ui/components/shell_status_band.dart';
import 'package:regi_dex/ui/components/status_led.dart';
import 'package:regi_dex/ui/components/status_popover.dart';
import 'package:regi_dex/ui/themes/regi_theme.dart';
import 'package:regi_dex/ui/themes/regi_themes.dart';
import 'package:regi_dex/ui/tokens/contrast.dart';
import 'package:regi_dex/ui/tokens/led_state.dart';
import 'package:regi_dex/ui/tokens/regi_colors.dart';
import 'package:regi_dex/ui/tokens/regi_palette.dart';

import '../../helpers/ui_test_helpers.dart';

final _now = DateTime(2026, 11, 6, 15);
final _lastSync = DateTime(2026, 11, 6, 9, 15);

/// Los cuatro estados, con lo que hay que ver en la app para llegar a cada uno.
final _cases =
    <({LedState led, ConnectivitySnapshot connectivity, SyncStatus sync})>[
      (
        led: LedState.online,
        connectivity: const ConnectivitySnapshot(
          status: ServiceStatus.online,
          networkKind: NetworkKind.wifi,
        ),
        sync: SyncStatus.inactiva,
      ),
      (
        led: LedState.offline,
        connectivity: const ConnectivitySnapshot(status: ServiceStatus.offline),
        sync: SyncStatus.inactiva,
      ),
      (
        led: LedState.down,
        connectivity: const ConnectivitySnapshot(
          status: ServiceStatus.servicioNoDisponible,
          networkKind: NetworkKind.wifi,
          lastFailure: TimeoutFailure(),
        ),
        sync: SyncStatus.inactiva,
      ),
      (
        led: LedState.sync,
        connectivity: const ConnectivitySnapshot(
          status: ServiceStatus.online,
          networkKind: NetworkKind.wifi,
        ),
        sync: SyncStatus.sincronizando,
      ),
    ];

ShellStatus _statusOf(
  ({LedState led, ConnectivitySnapshot connectivity, SyncStatus sync}) c,
  AppLocalizations l10n,
) => buildShellStatus(
  l10n: l10n,
  connectivity: c.connectivity,
  sync: c.sync,
  lastSyncAt: _lastSync,
  now: _now,
);

StatusDetails _detailsOf(ShellStatus status, {VoidCallback? onSyncNow}) =>
    StatusDetails(
      title: status.title,
      subtitle: status.subtitle,
      message: status.message,
      rows: status.rows,
      syncing: status.isSyncing,
      onSyncNow: status.canSyncNow ? onSyncNow : null,
    );

Widget _lensHost(
  Widget Function(BuildContext) builder, {
  Locale locale = const Locale('es'),
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: locale,
  theme: RegiThemes.build(RegiVariant.regirock, Brightness.dark),
  home: Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 68,
          height: 68,
          child: Builder(builder: builder),
        ),
      ),
    ),
  ),
);

RegiTheme _regi(WidgetTester tester) =>
    RegiTheme.of(tester.element(find.byType(StatusLed)));

void main() {
  for (final locale in ['es', 'en']) {
    final l10n = lookupAppLocalizations(Locale(locale));

    group('StatusLed ($locale)', () {
      for (final c in _cases) {
        final status = _statusOf(c, l10n);

        group(c.led.name, () {
          Future<void> pumpLed(WidgetTester tester, {VoidCallback? onSync}) =>
              tester.pumpWidget(
                _lensHost(
                  (context) => StatusLed(
                    state: status.led,
                    semanticsLabel: status.semanticsLabel,
                    details: _detailsOf(status, onSyncNow: onSync),
                  ),
                  locale: Locale(locale),
                ),
              );

          testWidgets(
            'el lente, los ojos y el aro llevan el color del estado',
            (tester) async {
              reduceMotion(tester);
              await pumpLed(tester);

              expect(status.led, c.led);
              expect(
                tester.widget<ShellLens>(find.byType(ShellLens)).ringColor,
                _regi(tester).ledColor(c.led),
              );
              expect(tester.widget<LedEyes>(find.byType(LedEyes)).state, c.led);
            },
          );

          testWidgets('se anuncia como botón con el estado y el subtítulo', (
            tester,
          ) async {
            reduceMotion(tester);
            final handle = tester.ensureSemantics();
            await pumpLed(tester);

            expect(
              tester.getSemantics(find.byType(StatusLed)),
              isSemantics(
                label: status.semanticsLabel,
                hint: l10n.connectionDetailHint,
                isButton: true,
                hasTapAction: true,
              ),
            );
            expect(status.semanticsLabel, contains(status.title));
            handle.dispose();
          });

          testWidgets('el detalle trae el título, la banda y el borde del '
              'estado', (tester) async {
            reduceMotion(tester);
            await pumpLed(tester);

            await tester.tap(find.byType(StatusLed));
            await tester.pumpAndSettle();

            expect(find.text(status.title.toUpperCase()), findsOneWidget);
            expect(find.text(status.subtitle), findsOneWidget);
            expect(find.text(status.message), findsOneWidget);
            final tone = _regi(tester).ledColor(c.led);
            final panel = tester.widget<Material>(
              find
                  .descendant(
                    of: find.byType(SizeTransition),
                    matching: find.byType(Material),
                  )
                  .first,
            );
            expect((panel.shape! as BeveledRectangleBorder).side.color, tone);
            expect(
              tester.widget<HexButton>(find.byType(HexButton)).color,
              tone,
            );
            // Los ojos del lente y los dos del detalle muestran el mismo estado.
            for (final eyes in tester.widgetList<LedEyes>(
              find.byType(LedEyes),
            )) {
              expect(eyes.state, c.led);
            }
          });

          testWidgets('la barra de progreso solo sale mientras sincroniza', (
            tester,
          ) async {
            reduceMotion(tester);
            await pumpLed(tester);

            await tester.tap(find.byType(StatusLed));
            await tester.pumpAndSettle();

            expect(
              tester
                  .widget<ShellStatusBand>(find.byType(ShellStatusBand))
                  .progress,
              c.led == LedState.sync,
            );
          });

          testWidgets(
            '«${l10n.syncNow}» ${status.canSyncNow ? 'está habilitado' : 'está deshabilitado'}',
            (tester) async {
              reduceMotion(tester);
              var syncs = 0;
              await pumpLed(tester, onSync: () => syncs++);
              await tester.tap(find.byType(StatusLed));
              await tester.pumpAndSettle();

              final button = tester.widget<HexButton>(find.byType(HexButton));
              // Solo con servicio y sin sincronizar (online o servicio caído).
              expect(
                button.onPressed != null,
                c.led == LedState.online || c.led == LedState.down,
              );
              await tester.tap(
                find.text(l10n.syncNow.toUpperCase()),
                warnIfMissed: false,
              );
              await tester.pumpAndSettle();
              expect(syncs, status.canSyncNow ? 1 : 0);
            },
          );
        });
      }

      testWidgets('un mismo lente cambia de estado sin volver a montarse', (
        tester,
      ) async {
        reduceMotion(tester);
        final state = ValueNotifier(LedState.online);
        addTearDown(state.dispose);
        final byState = {for (final c in _cases) c.led: _statusOf(c, l10n)};
        await tester.pumpWidget(
          _lensHost(
            (context) => ValueListenableBuilder(
              valueListenable: state,
              builder: (context, led, _) => StatusLed(
                state: led,
                semanticsLabel: byState[led]!.semanticsLabel,
                details: _detailsOf(byState[led]!),
              ),
            ),
            locale: Locale(locale),
          ),
        );
        final element = tester.element(find.byType(StatusLed));

        for (final led in [
          LedState.sync,
          LedState.down,
          LedState.offline,
          LedState.online,
        ]) {
          state.value = led;
          await tester.pump();

          expect(tester.element(find.byType(StatusLed)), same(element));
          expect(
            tester.widget<ShellLens>(find.byType(ShellLens)).ringColor,
            _regi(tester).ledColor(led),
            reason: led.name,
          );
        }
      });
    });

    group('marcas de la cabecera ($locale)', () {
      Widget shell(ShellStatus status) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale(locale),
        theme: RegiThemes.build(RegiVariant.regirock, Brightness.dark),
        home: Builder(
          builder: (context) {
            final regi = RegiTheme.of(context);
            return PokedexShell(
              updatedLabel: status.updatedLabel,
              indicators: [
                for (final indicator in status.indicators)
                  ShellIndicator(
                    label: indicator.label,
                    glyph: indicator.glyph,
                    color: indicator.tone == null
                        ? regi.onShell
                        : regi.ledColor(indicator.tone!),
                    semanticsLabel: indicator.semantics,
                  ),
              ],
              lens: const SizedBox(),
              child: const SizedBox(),
            );
          },
        ),
      );

      // La marca de cada indicador: la forma, no solo el color.
      const expectedGlyphs = {
        LedState.online: [
          IndicatorGlyph.solid,
          IndicatorGlyph.solid,
          IndicatorGlyph.solid,
        ],
        LedState.offline: [
          IndicatorGlyph.hollow,
          IndicatorGlyph.hollow,
          IndicatorGlyph.solid,
        ],
        LedState.down: [
          IndicatorGlyph.solid,
          IndicatorGlyph.target,
          IndicatorGlyph.solid,
        ],
        LedState.sync: [
          IndicatorGlyph.solid,
          IndicatorGlyph.syncing,
          IndicatorGlyph.syncing,
        ],
      };

      for (final c in _cases) {
        testWidgets('${c.led.name}: RED, API y DATOS con su forma y su texto', (
          tester,
        ) async {
          reduceMotion(tester);
          useScreen(tester, const Size(390, 844));
          final handle = tester.ensureSemantics();
          final status = _statusOf(c, l10n);

          await tester.pumpWidget(shell(status));

          final marks = tester.widgetList<IndicatorMark>(
            find.byType(IndicatorMark),
          );
          expect([for (final m in marks) m.glyph], expectedGlyphs[c.led]);
          for (final indicator in status.indicators) {
            expect(
              find.bySemanticsLabel(indicator.semantics),
              findsOneWidget,
              reason: indicator.semantics,
            );
          }
          handle.dispose();
        });
      }

      testWidgets('cada estado dice algo distinto de la API', (tester) async {
        final apiTexts = {
          for (final c in _cases)
            c.led: _statusOf(
              c,
              l10n,
            ).indicators.singleWhere((i) => i.label == 'API').semantics,
        };

        expect(apiTexts.values.toSet(), hasLength(4));
      });
    });
  }

  group('colores del LED en los doce temas', () {
    for (final variant in RegiVariant.values) {
      for (final brightness in Brightness.values) {
        test('${variant.displayName} ${brightness.name}: cuatro colores '
            'distintos que se ven sobre el ojo apagado', () {
          final regi = RegiThemes.build(
            variant,
            brightness,
          ).extension<RegiTheme>()!;

          final colors = [for (final s in LedState.values) regi.ledColor(s)];
          expect(colors.toSet(), hasLength(4));
          for (final state in LedState.values) {
            expect(
              contrastRatio(regi.ledColor(state), RegiLedColors.off),
              greaterThanOrEqualTo(3),
              reason: state.name,
            );
          }
        });
      }
    }
  });
}
