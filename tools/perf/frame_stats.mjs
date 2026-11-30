// Registra los frames de la app en modo profile con el servicio de la VM: los
// eventos `Flutter.Frame` son los mismos que dibujan el gráfico de frames de
// DevTools (Performance). Guarda un JSON y imprime el resumen. Uso:
//   node frame_stats.mjs <ws://127.0.0.1:PUERTO/TOKEN=/ws> <salida.json> <segundos> [hz]
// Al suscribirse, la VM reenvía el historial de frames anteriores: los primeros
// [warmup] segundos se descartan y se avisa con «listo» cuando ya se pueden
// empezar a mover la app. Los [segundos] cuentan desde ese aviso.
import { writeFileSync } from 'node:fs';

const [wsUrl, out, seconds = '60', hz = '90'] = process.argv.slice(2);
const frames = [];
const warmup = 3000;
const startedAt = Date.now();
const ws = new WebSocket(wsUrl);
await new Promise((resolve, reject) => {
  ws.onopen = resolve;
  ws.onerror = reject;
});
ws.onmessage = (message) => {
  const data = JSON.parse(message.data);
  const event = data.params?.event;
  if (event?.extensionKind !== 'Flutter.Frame') return;
  if (Date.now() - startedAt < warmup) return;
  const f = event.extensionData;
  frames.push({ n: f.number, t: Date.now(), build: f.build / 1000, raster: f.raster / 1000, elapsed: f.elapsed / 1000 });
};
ws.send(JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'streamListen', params: { streamId: 'Extension' } }));
await new Promise((r) => setTimeout(r, warmup));
console.log('listo: grabando', seconds, 's');
await new Promise((r) => setTimeout(r, Number(seconds) * 1000));
ws.close();

const budget = 1000 / Number(hz);
const q = (values, p) => {
  const s = [...values].sort((a, b) => a - b);
  return s.length ? s[Math.min(s.length - 1, Math.floor(p * s.length))] : 0;
};
const summary = (key) => {
  const v = frames.map((f) => f[key]);
  return { avg: v.reduce((a, b) => a + b, 0) / (v.length || 1), p50: q(v, 0.5), p90: q(v, 0.9), p99: q(v, 0.99), max: Math.max(0, ...v) };
};
const result = {
  hz: Number(hz),
  budgetMs: budget,
  frames: frames.length,
  build: summary('build'),
  raster: summary('raster'),
  jankFrames: frames.filter((f) => f.build > budget || f.raster > budget).length,
  over60HzFrames: frames.filter((f) => f.build > 1000 / 60 || f.raster > 1000 / 60).length,
  data: frames,
};
writeFileSync(out, JSON.stringify(result));
const fmt = (s) => `prom ${s.avg.toFixed(1)} · p50 ${s.p50.toFixed(1)} · p90 ${s.p90.toFixed(1)} · p99 ${s.p99.toFixed(1)} · máx ${s.max.toFixed(1)} ms`;
console.log(`frames: ${result.frames}`);
console.log(`UI     ${fmt(result.build)}`);
console.log(`Raster ${fmt(result.raster)}`);
console.log(`Sobre el presupuesto de ${budget.toFixed(1)} ms (${hz} Hz): ${result.jankFrames}; sobre 16,7 ms (60 Hz): ${result.over60HzFrames}`);
