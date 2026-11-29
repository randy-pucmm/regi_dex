import 'package:flutter/material.dart';

import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/team_format.dart';
import '../domain/team_issue.dart';
import 'create_team_dialog.dart';
import 'team_tile.dart';

/// Nombre y formato de un equipo, tal como los deja la ventana «Editar».
typedef TeamDetails = ({String name, TeamFormat format});

/// Ventana para cambiar el nombre y el formato de un equipo. Devuelve los
/// valores nuevos, o null si se cierra sin aceptar. No abre el teclado sola.
Future<TeamDetails?> showEditTeamDialog(
  BuildContext context, {
  required String name,
  required TeamFormat format,
}) => showDialog<TeamDetails>(
  context: context,
  builder: (context) => _EditTeamDialog(name: name, format: format),
);

class _EditTeamDialog extends StatefulWidget {
  const _EditTeamDialog({required this.name, required this.format});

  final String name;
  final TeamFormat format;

  @override
  State<_EditTeamDialog> createState() => _EditTeamDialogState();
}

class _EditTeamDialogState extends State<_EditTeamDialog> {
  late final _name = TextEditingController(text: widget.name);
  late var _format = widget.format;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _accept() =>
      Navigator.of(context).pop((name: _name.text.trim(), format: _format));

  @override
  Widget build(BuildContext context) => RegiDialog(
    title: 'Editar equipo',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        TextField(
          controller: _name,
          autofocus: false,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(color: RegiInk.onShell),
          cursorColor: RegiInk.onShell,
          decoration: const InputDecoration(
            labelText: 'Nombre del equipo',
            counterText: '',
            labelStyle: TextStyle(color: RegiInk.onShellMuted),
            floatingLabelStyle: TextStyle(color: RegiInk.onShell),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: RegiInk.onShellMuted),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: RegiInk.onShell, width: 2),
            ),
          ),
          onSubmitted: (_) => _accept(),
        ),
        Semantics(
          label: 'Formato del equipo',
          child: SizedBox(
            height: 96,
            child: Row(
              spacing: 12,
              children: [
                for (final format in TeamFormat.values)
                  Expanded(
                    child: HexChoice(
                      label: teamFormatLabel(format),
                      vertical: true,
                      selected: _format == format,
                      filled: true,
                      leading: Icon(CreateTeamDialog.iconOf(format), size: 32),
                      onPressed: () => setState(() => _format = format),
                    ),
                  ),
              ],
            ),
          ),
        ),
        HexChoice(
          label: 'Aceptar',
          filled: true,
          selected: true,
          onPressed: _accept,
        ),
        HexChoice(
          label: 'Cancelar',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

/// Ventana que lista los problemas que impiden guardar o exportar un equipo.
Future<void> showTeamIssuesDialog(
  BuildContext context, {
  required String action,
  required List<TeamIssue> issues,
}) => showDialog<void>(
  context: context,
  builder: (context) => RegiDialog(
    title: 'Problemas del equipo',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'Corrige esto para poder $action el equipo:',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: RegiInk.onShell),
        ),
        for (final issue in issues)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const Icon(Icons.error_outline, size: 20, color: RegiInk.onShell),
              Expanded(
                child: Text(
                  issue.message,
                  style: const TextStyle(color: RegiInk.onShell),
                ),
              ),
            ],
          ),
        HexChoice(
          label: 'Entendido',
          filled: true,
          selected: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  ),
);

/// Pregunta si se descartan los cambios sin guardar del equipo. Devuelve true
/// si el usuario elige descartarlos.
Future<bool> showDiscardChangesDialog(BuildContext context) async {
  final discard = await showDialog<bool>(
    context: context,
    builder: (context) => RegiDialog(
      title: 'Cambios sin guardar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          const Text(
            'Si sales ahora, se pierden los cambios de este equipo.',
            style: TextStyle(color: RegiInk.onShell),
          ),
          HexChoice(
            label: 'Descartar cambios',
            filled: true,
            selected: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          HexChoice(
            label: 'Seguir editando',
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  return discard ?? false;
}
