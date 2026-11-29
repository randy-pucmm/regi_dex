import 'package:flutter/material.dart';

import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/team_format.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

/// Ventana para elegir el formato de un equipo nuevo: «Singles» o «Dobles», cada
/// una con su icono y su título. Devuelve el elegido, o null si se cierra sin
/// elegir.
Future<TeamFormat?> showCreateTeamDialog(BuildContext context) =>
    showDialog<TeamFormat>(
      context: context,
      builder: (context) => const CreateTeamDialog(),
    );

/// Contenido de [showCreateTeamDialog].
class CreateTeamDialog extends StatelessWidget {
  const CreateTeamDialog({super.key});

  /// Icono de cada formato: un jugador y dos.
  static IconData iconOf(TeamFormat format) => switch (format) {
    TeamFormat.singles => Icons.person,
    TeamFormat.doubles => Icons.people,
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return RegiDialog(
      title: context.l10n.teamNew,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            context.l10n.teamNewQuestion,
            style: text.bodyMedium?.copyWith(color: RegiInk.onShell),
          ),
          SizedBox(
            height: 112,
            child: Row(
              spacing: 12,
              children: [
                for (final format in TeamFormat.values)
                  Expanded(
                    child: HexChoice(
                      label: teamFormatLabel(format, context.l10n),
                      vertical: true,
                      accent: RegiHubColors.teams,
                      leading: Icon(
                        iconOf(format),
                        size: 40,
                        color: RegiHubColors.teams,
                      ),
                      onPressed: () => Navigator.of(context).pop(format),
                    ),
                  ),
              ],
            ),
          ),
          HexChoice(
            label: context.l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
