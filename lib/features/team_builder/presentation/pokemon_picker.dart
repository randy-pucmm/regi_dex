import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../../../ui/components/pokemon_image.dart';
import '../domain/champions_pokemon.dart';
import '../domain/name_key.dart';
import '../../../l10n/l10n.dart';

/// Hoja para elegir un Pokémon del plantel con búsqueda por nombre. Devuelve el
/// elegido, o null si se cierra sin elegir.
Future<ChampionsPokemon?> showPokemonPicker(
  BuildContext context, {
  required List<ChampionsPokemon> pool,
  required BaseCacheManager cacheManager,
}) => showModalBottomSheet<ChampionsPokemon>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _PokemonPicker(pool: pool, cacheManager: cacheManager),
);

class _PokemonPicker extends StatefulWidget {
  const _PokemonPicker({required this.pool, required this.cacheManager});

  final List<ChampionsPokemon> pool;
  final BaseCacheManager cacheManager;

  @override
  State<_PokemonPicker> createState() => _PokemonPickerState();
}

class _PokemonPickerState extends State<_PokemonPicker> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final key = normalizeName(_query);
    final shown = [
      for (final p in widget.pool)
        if (key.isEmpty ||
            normalizeName(p.name).contains(key) ||
            normalizeName(p.showdownId).contains(key))
          p,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * .85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: false,
              decoration: InputDecoration(
                labelText: context.l10n.searchPokemon,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? Center(child: Text(context.l10n.noPokemonMatch))
                : ListView.builder(
                    itemCount: shown.length,
                    itemBuilder: (context, index) {
                      final pokemon = shown[index];
                      return ListTile(
                        minVerticalPadding: 8,
                        leading: PokemonImage(
                          url: pokemon.spriteUrl,
                          size: 48,
                          cacheManager: widget.cacheManager,
                          label: pokemon.name,
                        ),
                        title: Text(pokemon.name),
                        subtitle: Text(pokemon.types.join(' · ')),
                        onTap: () => Navigator.of(context).pop(pokemon),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
