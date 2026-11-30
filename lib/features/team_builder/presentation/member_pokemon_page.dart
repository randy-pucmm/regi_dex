import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/image_providers.dart';
import '../../../ui/components/pokemon_image.dart';
import '../../../app/providers.dart';
import '../domain/team.dart';
import 'member_scaffold.dart';
import 'team_texts.dart';
import '../../../l10n/l10n.dart';

/// Vista «Pokémon» de un miembro: su imagen y especie, y lo cosmético que se
/// edita aquí: apodo (hasta 12 caracteres), género y shiny. El género ofrece
/// solo ♂ y ♀ (o solo el que la especie puede tener) y parte del más probable;
/// «Sin definir» solo sale si la especie no tiene género. Las imágenes de
/// Champions son una sola por especie, así que el shiny se marca con un ✨ en
/// vez de cambiar el color.
class MemberPokemonPage extends StatelessWidget {
  const MemberPokemonPage({super.key, required this.args});

  final MemberArgs args;

  @override
  Widget build(BuildContext context) => MemberScaffold(
    args: args,
    builder: (context, member) => _PokemonBody(member: member),
  );
}

class _PokemonBody extends ConsumerStatefulWidget {
  const _PokemonBody({required this.member});

  final MemberContext member;

  @override
  ConsumerState<_PokemonBody> createState() => _PokemonBodyState();
}

class _PokemonBodyState extends ConsumerState<_PokemonBody> {
  late final _nickname = TextEditingController(
    text: widget.member.member.nickname,
  );

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  void _update(TeamMember Function(TeamMember member) change) =>
      MemberScaffold.update(ref, widget.member.args, change);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final data = widget.member.member;
    final pokemon = widget.member.pokemon;
    final species = pokemon?.name ?? data.showdownId;
    final rule = ref.watch(genderRuleProvider(data.showdownId));
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PokemonImage(
                url: pokemon?.spriteUrl,
                size: 132,
                cacheManager: ref.watch(imageCacheManagerProvider),
                label: species,
              ),
              if (data.shiny)
                const Positioned(
                  right: -6,
                  top: -6,
                  child: Icon(Icons.auto_awesome, size: 28),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Center(child: Text(species, style: text.titleMedium)),
        const SizedBox(height: 16),
        TextField(
          controller: _nickname,
          autofocus: false,
          maxLength: TeamMember.maxNicknameLength,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: context.l10n.nickname,
            helperText: context.l10n.nicknameHelp,
            counterText: '',
            suffixIcon: _nickname.text.isEmpty
                ? null
                : IconButton(
                    tooltip: context.l10n.nicknameClear,
                    onPressed: () {
                      setState(_nickname.clear);
                      _update((m) => m.copyWith(nickname: ''));
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
          onChanged: (value) {
            setState(() {});
            _update((m) => m.copyWith(nickname: value.trim()));
          },
        ),
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(context.l10n.gender, style: text.titleSmall),
        ),
        const SizedBox(height: 8),
        SegmentedButton<MemberGender?>(
          emptySelectionAllowed: false,
          // Sin la marca de selección: así se ve siempre el ♂ o el ♀.
          showSelectedIcon: false,
          segments: rule.hasGender
              ? [
                  for (final gender in rule.options)
                    ButtonSegment(
                      value: gender,
                      icon: Icon(genderIcon(gender)),
                      label: Text(genderLabel(gender, context.l10n)),
                    ),
                ]
              : [
                  ButtonSegment(
                    value: null,
                    label: Text(context.l10n.genderNone),
                  ),
                ],
          selected: {rule.resolve(data.gender)},
          onSelectionChanged: (selection) => _update(
            (m) => selection.first == null
                ? m.copyWith(clearGender: true)
                : m.copyWith(gender: selection.first),
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(context.l10n.shinyToggle),
          value: data.shiny,
          onChanged: (value) => _update((m) => m.copyWith(shiny: value)),
        ),
      ],
    );
  }
}
