import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../ui/components/pokedex_shell.dart';
import '../ui/components/status_led.dart';
import '../ui/components/status_popover.dart';
import '../ui/themes/regi_theme.dart';
import 'routes.dart';
import 'shell_bar.dart';
import 'shell_status.dart';
import 'sync_now.dart';

/// Carcasa común de las pantallas. El texto del estado no está fijo: baja como
/// un desplegable al tocar el LED.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final regi = RegiTheme.of(context);
    final status = ref.watch(shellStatusProvider);
    final bar = ref.watch(shellBarProvider);
    final atHome = GoRouterState.of(context).uri.path == AppRoutes.home;

    return PokedexShell(
      statusLabel: status.title,
      statusColor: regi.ledColor(status.led),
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
      lens: StatusLed(
        state: status.led,
        semanticsLabel: status.semanticsLabel,
        details: StatusDetails(
          title: status.title,
          subtitle: status.subtitle,
          message: status.message,
          rows: status.rows,
          syncing: status.isSyncing,
          onSyncNow: status.canSyncNow
              ? () => unawaited(ref.read(syncNowProvider)())
              : null,
        ),
      ),
      bottomBar: atHome
          ? null
          : ShellBottomBar(
              home: ShellHomeButton(
                onPressed: () async {
                  final guard = bar.homeGuard;
                  if (guard != null && !await guard()) return;
                  if (context.mounted) context.go(AppRoutes.home);
                },
              ),
              left: [for (final action in bar.left) _button(action)],
              right: [for (final action in bar.right) _button(action)],
            ),
      child: child,
    );
  }
}

Widget _button(ShellBarAction action) => ShellBarButton(
  icon: action.icon,
  label: action.label,
  onPressed: action.onPressed,
  badge: action.badge,
  semanticsLabel: action.semanticsLabel,
);
