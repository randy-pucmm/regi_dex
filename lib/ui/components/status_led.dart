import 'package:flutter/material.dart';

import '../themes/regi_theme.dart';
import '../tokens/led_state.dart';
import 'led_eyes.dart';
import 'pokedex_shell.dart';
import 'status_popover.dart';
import '../../l10n/l10n.dart';

/// El lente con los ojos del Regi: dice el estado de la conexión y, al tocarlo,
/// despliega el detalle con «Sincronizar ahora». Es un botón de al menos 48 dp.
/// El detalle desplegado sigue al estado: si cambia mientras está abierto (por
/// ejemplo, Champions responde o termina una sync), se actualiza en pantalla.
class StatusLed extends StatefulWidget {
  const StatusLed({
    super.key,
    required this.state,
    required this.semanticsLabel,
    required this.details,
  });

  final LedState state;
  final String semanticsLabel;

  final StatusDetails details;

  @override
  State<StatusLed> createState() => _StatusLedState();
}

class _StatusLedState extends State<StatusLed> {
  late final ValueNotifier<StatusSnapshot> _snapshot = ValueNotifier((
    state: widget.state,
    details: widget.details,
  ));

  @override
  void didUpdateWidget(StatusLed oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Después del cuadro: el desplegable está en otra ruta y no debe
    // reconstruirse en medio de la construcción de esta.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _snapshot.value = (state: widget.state, details: widget.details);
    });
  }

  @override
  void dispose() {
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final regi = RegiTheme.of(context);
    final state = widget.state;
    return Builder(
      builder: (context) {
        void open() {
          final box = context.findRenderObject()! as RenderBox;
          _snapshot.value = (state: widget.state, details: widget.details);
          showStatusPopover(
            context: context,
            anchor: box.localToGlobal(Offset.zero) & box.size,
            status: _snapshot,
          );
        }

        return Semantics(
          button: true,
          label: widget.semanticsLabel,
          hint: context.l10n.connectionDetailHint,
          excludeSemantics: true,
          onTap: open,
          child: InkResponse(
            onTap: open,
            customBorder: const CircleBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: ShellLens(
                ringColor: regi.ledColor(state),
                child: LedEyes(state: state, size: 52),
              ),
            ),
          ),
        );
      },
    );
  }
}
