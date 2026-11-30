import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../domain/battle_stat.dart';
import '../domain/regulation.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import '../domain/team_issue.dart';
import '../domain/team_validator.dart';

/// Qué equipo se edita: [id] es null para uno nuevo, que nace con [format].
typedef DraftKey = ({int? id, TeamFormat format});

/// Equipo en edición: lo que el usuario ve y cambia antes de guardar.
class TeamDraft {
  const TeamDraft({
    required this.team,
    required this.baseline,
    this.learnsets = const {},
  });

  /// Con los cambios sin guardar.
  final Team team;

  /// Como está guardado (o vacío si es nuevo), para saber si hay cambios.
  final Team baseline;

  /// Movimientos aprendibles de los Pokémon ya consultados, por `showdownId`.
  final Map<String, Set<String>> learnsets;

  bool get dirty => team != baseline;

  TeamDraft copyWith({
    Team? team,
    Team? baseline,
    Map<String, Set<String>>? learnsets,
  }) => TeamDraft(
    team: team ?? this.team,
    baseline: baseline ?? this.baseline,
    learnsets: learnsets ?? this.learnsets,
  );
}

/// Controla el equipo en edición: nombre, formato, miembros y SP. Guardar es lo
/// único que toca la base.
class TeamDraftNotifier extends AsyncNotifier<TeamDraft> {
  TeamDraftNotifier(this.key);

  final DraftKey key;

  @override
  Future<TeamDraft> build() async {
    final regulation = await ref.watch(regulationProvider.future);
    final id = key.id;
    final Team team;
    if (id == null) {
      team = Team(name: '', format: key.format, regulationId: regulation.id);
    } else {
      final saved = await ref.read(teamRepositoryProvider).getTeam(id);
      if (saved == null) throw StateError('No existe el equipo $id');
      team = saved;
    }
    final draft = TeamDraft(team: team, baseline: team);
    for (final member in team.members) {
      unawaited(_loadLearnset(member.showdownId));
    }
    return draft;
  }

  TeamDraft get _draft => state.requireValue;

  void _update(Team Function(Team team) change) {
    state = AsyncData(_draft.copyWith(team: change(_draft.team)));
  }

  /// Cambia el nombre del equipo.
  void rename(String name) => _update((t) => t.copyWith(name: name));

  /// Cambia el formato del equipo.
  void setFormat(TeamFormat format) =>
      _update((t) => t.copyWith(format: format));

  /// Añade al final un miembro nuevo de [showdownId] con su primera habilidad
  /// y el género más probable de la especie (macho si es mitad y mitad; ninguno
  /// si no tiene género). No hace nada si el equipo ya está completo.
  /// [abilities] son las que puede tener el Pokémon.
  Future<void> addMember(String showdownId, List<String> abilities) async {
    final regulation = await ref.read(regulationProvider.future);
    final rates = await ref.read(genderRatesProvider.future);
    if (_draft.team.members.length >= regulation.teamSize) return;
    _update(
      (t) => t.copyWith(
        members: [
          ...t.members,
          TeamMember(
            showdownId: showdownId,
            ability: abilities.isEmpty ? '' : abilities.first,
            gender: rates.ruleFor(showdownId).defaultGender,
          ),
        ],
      ),
    );
    await _loadLearnset(showdownId);
  }

  /// Quita el miembro de la posición [slot] (desde 1).
  void removeMember(int slot) => _update(
    (t) => t.copyWith(
      members: [
        for (final (index, member) in t.members.indexed)
          if (index != slot - 1) member,
      ],
    ),
  );

  /// Reemplaza al miembro de la posición [slot] (desde 1) por el resultado de
  /// [change].
  void updateMember(int slot, TeamMember Function(TeamMember member) change) {
    if (slot < 1 || slot > _draft.team.members.length) return;
    _update(
      (t) => t.copyWith(
        members: [
          for (final (index, member) in t.members.indexed)
            index == slot - 1 ? change(member) : member,
        ],
      ),
    );
  }

  /// Fija [value] SP en [stat] del miembro [slot], llevado al rango que deja
  /// la regulación: nunca más de 32 en una estadística ni de 66 en total.
  Future<void> setPoints(int slot, BattleStat stat, int value) async {
    final regulation = await ref.read(regulationProvider.future);
    updateMember(
      slot,
      (m) => m.copyWith(points: m.points.withClamped(stat, value, regulation)),
    );
  }

  /// Guarda el equipo y lo marca sin cambios. Devuelve su id.
  Future<int> save() async {
    final id = await ref.read(teamRepositoryProvider).save(_draft.team);
    final saved = _draft.team.copyWith(id: id);
    state = AsyncData(_draft.copyWith(team: saved, baseline: saved));
    return id;
  }

  Future<void> _loadLearnset(String showdownId) async {
    if (state.value?.learnsets.containsKey(showdownId) ?? false) return;
    final moves = await ref
        .read(championsRepositoryProvider)
        .learnableMoves(showdownId);
    final draft = state.value;
    if (draft == null || !ref.mounted) return;
    state = AsyncData(
      draft.copyWith(
        learnsets: {...draft.learnsets, showdownId: moves.toSet()},
      ),
    );
  }
}

/// El equipo en edición, mientras alguna pantalla lo use.
final teamDraftProvider = AsyncNotifierProvider.autoDispose
    .family<TeamDraftNotifier, TeamDraft, DraftKey>(TeamDraftNotifier.new);

/// Problemas del equipo en edición según la regulación y el plantel. Vacía si
/// aún no hay datos para comprobar.
final teamIssuesProvider = Provider.autoDispose
    .family<List<TeamIssue>, DraftKey>((ref, key) {
      final draft = ref.watch(teamDraftProvider(key)).value;
      final regulation = ref.watch(regulationProvider).value;
      final pool = ref.watch(championsPoolProvider).value;
      if (draft == null || regulation == null || pool == null) return const [];
      final byId = {for (final p in pool) p.showdownId: p};
      return TeamValidator(regulation).validate(
        draft.team,
        pokemon: (id) => byId[id],
        learnset: (id) => draft.learnsets[id],
      );
    });

/// Reglas vigentes o las de por defecto mientras cargan.
Regulation regulationOf(WidgetRef ref) =>
    ref.watch(regulationProvider).value ?? Regulation.standard;

/// Clave del borrador a partir de los parámetros de la ruta: [id] es el id del
/// equipo o `new`, y [format] el formato de uno nuevo (`Singles` o `Doubles`).
DraftKey draftKeyFor(String id, String? format) => (
  id: int.tryParse(id),
  format: TeamFormat.fromApiName(format ?? '') ?? TeamFormat.doubles,
);
