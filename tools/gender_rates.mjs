// Genera assets/champions/gender_rates.json: la tasa de género de cada Pokémon
// de PokéAPI, para que el editor de equipos ofrezca solo los géneros posibles y
// elija el más probable por defecto. Se ejecuta a mano cuando salen especies
// nuevas (una sola llamada a PokéAPI):
//
//   node tools/gender_rates.mjs
//
// La clave es el nombre del Pokémon sin signos y en minúsculas (la misma
// normalización que `normalizeName` de la app); el valor es `gender_rate`: los
// octavos de hembra (0 a 8), o -1 si no tiene género. Lo que no está en el
// archivo se trata como 4 (mitad y mitad), así que esas entradas se omiten.
import { writeFileSync } from 'node:fs';

const query = '{ pokemon(order_by: {id: asc}) { name pokemonspecy { gender_rate } } }';
const response = await fetch('https://graphql.pokeapi.co/v1beta2', {
  method: 'POST',
  headers: { 'content-type': 'application/json' },
  body: JSON.stringify({ query }),
});
const { data, errors } = await response.json();
if (errors) throw new Error(JSON.stringify(errors));

// PokéAPI deja estas formas con la tasa de la especie, pero el macho es siempre
// macho y la hembra siempre hembra.
const locked = /^(meowstic|indeedee|basculegion|oinkologne)-(male|female)(-|$)/;

const rates = {};
for (const { name, pokemonspecy } of data.pokemon) {
  const fixed = locked.exec(name);
  const rate = fixed ? (fixed[2] === 'female' ? 8 : 0) : pokemonspecy.gender_rate;
  if (rate === 4) continue;
  rates[name.toLowerCase().replace(/[^a-z0-9]/g, '')] = rate;
}

const sorted = Object.fromEntries(Object.entries(rates).sort(([a], [b]) => a.localeCompare(b)));
const file = {
  source: 'PokéAPI gender_rate: octavos de hembra (0 a 8) o -1 si no tiene género. Lo que falta se trata como 4 (mitad y mitad).',
  generated: new Date().toISOString().slice(0, 10),
  rates: sorted,
};
writeFileSync('assets/champions/gender_rates.json', `${JSON.stringify(file, null, 1)}\n`);
console.log(`${data.pokemon.length} Pokémon, ${Object.keys(sorted).length} con una tasa distinta de 4`);
