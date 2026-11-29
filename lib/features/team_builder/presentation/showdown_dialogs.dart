import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../ui/components/hex_choice.dart';
import '../../../ui/components/regi_dialog.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/regulation.dart';
import '../domain/showdown_codec.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import 'showdown_highlight.dart';
import '../../../l10n/l10n.dart';
import 'team_texts.dart';

/// Texto de Showdown de [team], con los nombres de especie del plantel guardado
/// y el nivel de la regulación vigente.
String exportTeamText(WidgetRef ref, Team team) {
  final pool = ref.read(championsPoolProvider).value ?? const [];
  final names = {for (final p in pool) p.showdownId: p.showdownName};
  final level =
      ref.read(regulationProvider).value?.level ?? Regulation.standard.level;
  return const ShowdownCodec().encode(
    team,
    nameOf: (id) => names[id] ?? id,
    level: level,
  );
}

/// Ventana con el texto de Showdown de [team] para copiarlo o compartirlo.
Future<void> showExportTeamDialog(
  BuildContext context,
  WidgetRef ref,
  Team team,
) {
  final text = exportTeamText(ref, team);
  return showDialog<void>(
    context: context,
    builder: (context) => RegiDialog(
      title: context.l10n.exportTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            label: context.l10n.showdownText,
            child: SelectableText(
              text,
              style: const TextStyle(
                color: RegiInk.onShell,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
          ),
          HexChoice(
            label: context.l10n.copy,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: text));
              if (context.mounted) {
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                  SnackBar(content: Text(context.l10n.textCopied)),
                );
              }
            },
          ),
          HexChoice(
            label: context.l10n.share,
            onPressed: () => ref.read(shareTextProvider)(text),
          ),
          HexChoice(
            label: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}

/// Ventana para pegar un equipo en texto de Showdown. Al importar lo guarda y
/// [onOpen] recibe el id del equipo nuevo para abrirlo en el editor.
Future<void> showImportTeamDialog(
  BuildContext context, {
  required TeamFormat defaultFormat,
  required void Function(int teamId) onOpen,
}) => showDialog<void>(
  context: context,
  builder: (context) =>
      _ImportDialog(defaultFormat: defaultFormat, onOpen: onOpen),
);

class _ImportDialog extends ConsumerStatefulWidget {
  const _ImportDialog({required this.defaultFormat, required this.onOpen});

  final TeamFormat defaultFormat;
  final void Function(int teamId) onOpen;

  @override
  ConsumerState<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<_ImportDialog> {
  final _controller = ShowdownTextController();
  int? _savedId;
  var _imported = 0;
  var _warnings = const <ShowdownWarning>[];
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null) _controller.text = data!.text!;
  }

  Future<void> _import() async {
    final pool = await ref.read(championsPoolProvider.future);
    final regulation = await ref.read(regulationProvider.future);
    if (!mounted) return;
    final l10n = context.l10n;
    final result = const ShowdownCodec().decode(
      _controller.text,
      defaultName: l10n.importedTeamName,
      pool: pool,
      regulationId: regulation.id,
      defaultFormat: widget.defaultFormat,
    );
    if (result.team.members.isEmpty) {
      setState(() {
        _warnings = result.warnings;
        _error = pool.isEmpty ? l10n.importNoData : l10n.importNothing;
      });
      return;
    }
    final id = await ref.read(teamRepositoryProvider).save(result.team);
    if (!mounted) return;
    setState(() {
      _savedId = id;
      _imported = result.team.members.length;
      _warnings = result.warnings;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final savedId = _savedId;
    return RegiDialog(
      title: context.l10n.importTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (savedId == null) ...[
            Text(
              context.l10n.importHelp,
              style: const TextStyle(color: RegiInk.onShell),
            ),
            TextField(
              controller: _controller,
              minLines: 5,
              maxLines: 10,
              style: const TextStyle(
                color: RegiInk.onShell,
                fontFamily: 'monospace',
                fontSize: 13,
              ),
              cursorColor: RegiInk.onShell,
              autofocus: false,
              decoration: InputDecoration(
                labelText: context.l10n.teamText,
                labelStyle: const TextStyle(color: RegiInk.onShellMuted),
                floatingLabelStyle: const TextStyle(color: RegiInk.onShell),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: RegiInk.onShellMuted),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: RegiInk.onShell, width: 2),
                ),
              ),
            ),
            if (_error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: const TextStyle(color: RegiLedColors.down),
                ),
              ),
            HexChoice(label: context.l10n.paste, onPressed: _paste),
            HexChoice(
              label: context.l10n.teamImport,
              onPressed: _import,
              filled: true,
              selected: true,
            ),
          ] else
            Semantics(
              liveRegion: true,
              child: Text(
                context.l10n.imported(_imported),
                style: const TextStyle(color: RegiInk.onShell),
              ),
            ),
          for (final warning in _warnings)
            Text(
              showdownWarningText(warning, context.l10n),
              style: const TextStyle(color: RegiInk.onShellMuted),
            ),
          if (savedId != null)
            HexChoice(
              label: context.l10n.openTeam,
              filled: true,
              selected: true,
              onPressed: () {
                Navigator.of(context).pop();
                widget.onOpen(savedId);
              },
            ),
          HexChoice(
            label: savedId == null ? context.l10n.cancel : context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
