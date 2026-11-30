import 'package:flutter/material.dart';

import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/team_format.dart';
import '../domain/team_issue.dart';
import 'create_team_dialog.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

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
    title: context.l10n.teamEditTitle,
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
          decoration: InputDecoration(
            labelText: context.l10n.teamName,
            counterText: '',
            labelStyle: const TextStyle(color: RegiInk.onShellMuted),
            floatingLabelStyle: const TextStyle(color: RegiInk.onShell),
            enabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: RegiInk.onShellMuted),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: RegiInk.onShell, width: 2),
            ),
          ),
          onSubmitted: (_) => _accept(),
        ),
        Semantics(
          label: context.l10n.teamFormatField,
          child: SizedBox(
            height: 96,
            child: Row(
              spacing: 12,
              children: [
                for (final format in TeamFormat.values)
                  Expanded(
                    child: HexChoice(
                      label: teamFormatLabel(format, context.l10n),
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
          label: context.l10n.accept,
          filled: true,
          selected: true,
          onPressed: _accept,
        ),
        HexChoice(
          label: context.l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}

/// Ventana que lista los problemas que impiden guardar o exportar un equipo.
Future<void> showTeamIssuesDialog(
  BuildContext context, {
  required bool forExport,
  required List<TeamIssue> issues,
}) => showDialog<void>(
  context: context,
  builder: (context) => RegiDialog(
    title: context.l10n.teamProblems,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          forExport ? context.l10n.fixBeforeExport : context.l10n.fixBeforeSave,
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
                  teamIssueMessage(issue, context.l10n),
                  style: const TextStyle(color: RegiInk.onShell),
                ),
              ),
            ],
          ),
        HexChoice(
          label: context.l10n.understood,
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
      title: context.l10n.unsavedTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            context.l10n.unsavedBody,
            style: const TextStyle(color: RegiInk.onShell),
          ),
          HexChoice(
            label: context.l10n.discardChanges,
            filled: true,
            selected: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          HexChoice(
            label: context.l10n.keepEditing,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    ),
  );
  return discard ?? false;
}
