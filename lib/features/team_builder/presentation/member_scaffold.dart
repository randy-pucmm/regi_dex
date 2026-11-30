import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/image_providers.dart';
import '../../../app/providers.dart';
import '../../../app/shell_bar.dart';
import '../../../ui/components/hub_buttons.dart';
import '../../../ui/tokens/regi_colors.dart';
import '../domain/champions_pokemon.dart';
import '../domain/move_info.dart';
import '../domain/regulation.dart';
import '../domain/team.dart';
import '../domain/usage_suggestions.dart';
import 'member_header.dart';
import 'team_draft.dart';
import 'team_editor_dialogs.dart';
import '../../../l10n/l10n.dart';

/// Qué miembro de qué equipo muestra una vista, tal como sale de la ruta.
@immutable
class MemberArgs {
  const MemberArgs({required this.teamId, required this.slot, this.format});

  /// Id del equipo o `new`.
  final String teamId;

  /// Posición del miembro, desde 1.
  final int slot;

  /// Formato de un equipo nuevo (solo con `new`).
  final String? format;

  DraftKey get key => draftKeyFor(teamId, format);
}

/// Todo lo que una vista de miembro necesita, ya resuelto.
class MemberContext {
  const MemberContext({
    required this.args,
    required this.draft,
    required this.member,
    required this.pokemon,
    required this.regulation,
    required this.usage,
    required this.usageFailed,
    required this.moveInfo,
  });

  final MemberArgs args;
  final TeamDraft draft;
  final TeamMember member;
  final ChampionsPokemon? pokemon;
  final Regulation regulation;
  final UsageSuggestions usage;

  /// La consulta de uso falló (sin conexión).
  final bool usageFailed;
  final MoveInfoIndex moveInfo;

  /// Movimientos que el Pokémon aprende.
  Set<String> get learnable =>
      draft.learnsets[member.showdownId] ?? const <String>{};
}

/// Marco de las vistas de un miembro: la flecha de volver y el
/// [MemberHeader] siempre visibles arriba, y debajo lo que construye
/// [builder]. Publica [left] y [right] en la barra inferior; «Inicio» pregunta
/// antes de descartar cambios sin guardar.
class MemberScaffold extends ConsumerWidget {
  const MemberScaffold({
    super.key,
    required this.args,
    required this.builder,
    this.left = const [],
    this.right = const [],
    this.showHeader = true,
  });

  final MemberArgs args;
  final Widget Function(BuildContext context, MemberContext member) builder;
  final List<ShellBarAction> left;
  final List<ShellBarAction> right;
  final bool showHeader;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(teamDraftProvider(args.key));
    final team = draft.value?.team;
    final member =
        team != null && args.slot >= 1 && args.slot <= team.members.length
        ? team.members[args.slot - 1]
        : null;
    if (member == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            draft.isLoading
                ? const CircularProgressIndicator()
                : Text(context.l10n.memberNotFound),
            if (!draft.isLoading)
              SizedBox(
                width: 200,
                child: HexButton(
                  label: context.l10n.back,
                  color: RegiInk.onShell,
                  onPressed: () => context.pop(),
                ),
              ),
          ],
        ),
      );
    }
    final value = draft.requireValue;
    final pool = ref.watch(championsPoolProvider).value ?? const [];
    final pokemon = pool
        .where((p) => p.showdownId == member.showdownId)
        .firstOrNull;
    final usageKey = (showdownId: member.showdownId, format: value.team.format);
    final usage =
        ref.watch(championsUsageProvider(usageKey)).value ??
        UsageSuggestions.empty;
    // Pide el uso al servicio (una vez cada 24 h); si falla, queda la caché.
    final usageFailed =
        ref.watch(championsUsageRefreshProvider(usageKey)).value != null;
    final memberContext = MemberContext(
      args: args,
      draft: value,
      member: member,
      pokemon: pokemon,
      regulation: regulationOf(ref),
      usage: usage,
      usageFailed: usageFailed,
      moveInfo:
          ref.watch(championsMoveInfoProvider).value ?? MoveInfoIndex.empty,
    );
    return ShellBarScope(
      left: left,
      right: right,
      homeGuard: () async {
        final current = ref.read(teamDraftProvider(args.key)).value;
        if (current == null || !current.dirty) return true;
        return showDiscardChangesDialog(context);
      },
      child: Column(
        children: [
          if (showHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
              child: Row(
                children: [
                  IconButton(
                    tooltip: context.l10n.back,
                    constraints: const BoxConstraints.tightFor(
                      width: 48,
                      height: 48,
                    ),
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: MemberHeader(
                      member: member,
                      pokemon: pokemon,
                      cacheManager: ref.watch(imageCacheManagerProvider),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(child: builder(context, memberContext)),
        ],
      ),
    );
  }

  /// Cambia al miembro con [change] en el borrador.
  static void update(
    WidgetRef ref,
    MemberArgs args,
    TeamMember Function(TeamMember member) change,
  ) => ref
      .read(teamDraftProvider(args.key).notifier)
      .updateMember(args.slot, change);
}
