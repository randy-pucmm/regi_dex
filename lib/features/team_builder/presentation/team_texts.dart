import '../../../l10n/l10n.dart';
import '../../pokemon/presentation/pokemon_moves_section.dart'
    show moveCategoryLabel;
import '../domain/battle_stat.dart';
import '../domain/move_info.dart';
import '../domain/showdown_codec.dart';
import '../domain/team.dart';
import '../domain/team_format.dart';
import '../domain/team_issue.dart';

String battleStatLabel(BattleStat stat, AppLocalizations l10n) =>
    switch (stat) {
      BattleStat.hp => l10n.battleHp,
      BattleStat.attack => l10n.battleAttack,
      BattleStat.defense => l10n.battleDefense,
      BattleStat.spAttack => l10n.battleSpAttack,
      BattleStat.spDefense => l10n.battleSpDefense,
      BattleStat.speed => l10n.battleSpeed,
    };

String teamFormatLabel(TeamFormat format, AppLocalizations l10n) =>
    switch (format) {
      TeamFormat.singles => l10n.formatSingles,
      TeamFormat.doubles => l10n.formatDoubles,
    };

String genderLabel(MemberGender gender, AppLocalizations l10n) =>
    switch (gender) {
      MemberGender.male => l10n.genderMale,
      MemberGender.female => l10n.genderFemale,
    };

/// Nombre del tipo del movimiento en el idioma elegido.
String? moveTypeLabel(MoveInfo? info, AppLocalizations l10n) {
  final label = info?.typeLabel;
  return label == null ? null : l10n.pick(info?.typeKey ?? label, label);
}

/// `Físico · Pot. 90 · Prec. 100`; vacío si no hay datos.
String moveSummary(MoveInfo info, AppLocalizations l10n) => [
  if (info.category != null) moveCategoryLabel(info.category!, l10n),
  if (info.power != null) l10n.movePower(info.power!),
  if (info.accuracy != null) l10n.moveAccuracy(info.accuracy!),
].join(' · ');

/// Qué regla se incumple, sin el prefijo del miembro (RF-TB-06).
String teamIssueDetail(TeamIssue issue, AppLocalizations l10n) =>
    switch (issue) {
      TooManyMembers(:final count, :final max) => l10n.issueTooManyMembers(
        count,
        max,
      ),
      UnknownPokemon() => l10n.issueUnknownPokemon,
      MissingAbility() => l10n.issueMissingAbility,
      InvalidAbility(:final ability) => l10n.issueInvalidAbility(ability),
      TooManyMoves(:final count, :final max) => l10n.issueTooManyMoves(
        count,
        max,
      ),
      DuplicateMove(:final move) => l10n.issueDuplicateMove(move),
      MoveNotLearnable(:final move) => l10n.issueNotLearnable(move),
      StatPointsOutOfRange(:final stat, :final value, :final max) =>
        l10n.issueStatRange(value, battleStatLabel(stat, l10n), max),
      StatPointsTotalExceeded(:final total, :final max) => l10n.issueStatTotal(
        total,
        max,
      ),
      DuplicateSpecies(:final firstSlot) => l10n.issueSpeciesClause(firstSlot),
      DuplicateItem(:final item, :final firstSlot) => l10n.issueItemClause(
        item,
        firstSlot,
      ),
    };

/// Mensaje completo: con el miembro por delante si la regla es de uno.
String teamIssueMessage(TeamIssue issue, AppLocalizations l10n) {
  final slot = issue.slot;
  final detail = teamIssueDetail(issue, l10n);
  if (slot == null) return detail;
  final subject = issue.subject;
  return l10n.issueMember(slot, subject == null ? '' : ' ($subject)', detail);
}

String showdownWarningText(ShowdownWarning warning, AppLocalizations l10n) {
  final ShowdownWarning(:kind, :slot, :value) = warning;
  return switch (kind) {
    ShowdownWarningKind.unknownPokemon => l10n.warnUnknownPokemon(slot, value),
    ShowdownWarningKind.unknownNature => l10n.warnUnknownNature(slot, value),
    ShowdownWarningKind.unknownLine => l10n.warnUnknownLine(slot, value),
    ShowdownWarningKind.unknownSpread => l10n.warnUnknownSpread(slot, value),
  };
}
