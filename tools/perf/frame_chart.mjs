// Dibuja el gráfico de frames (tiempo de UI y de raster de cada frame, con el
// presupuesto de 90 y de 60 Hz) a partir del JSON de frame_stats.mjs. Necesita
// `npm install puppeteer` y Chrome (variable CHROME_PATH si no está en la ruta
// de Windows por defecto). Uso:
//   node frame_chart.mjs <frames.json> <salida.png> "<título>"
import { readFileSync } from 'node:fs';
import puppeteer from 'puppeteer';

const [input, output, title = 'Frames'] = process.argv.slice(2);
const r = JSON.parse(readFileSync(input, 'utf8'));
const W = 1500, H = 560, L = 70, R = 30, T = 150, B = 70;
const plotW = W - L - R, plotH = H - T - B;
const maxMs = 20;
const y = (ms) => T + plotH - (Math.min(ms, maxMs) / maxMs) * plotH;
const seconds = (r.data.at(-1).t - r.data[0].t) / 1000;

// Una columna por cada ~1,5 px: el peor frame de cada tramo, para no ocultar picos.
const columns = Math.floor(plotW / 1.5);
const per = Math.ceil(r.data.length / columns);
let bars = '';
for (let i = 0; i < r.data.length; i += per) {
  const slice = r.data.slice(i, i + per);
  const ui = Math.max(...slice.map((f) => f.build));
  const raster = Math.max(...slice.map((f) => f.raster));
  const x = L + (i / r.data.length) * plotW;
  const over = (v) => v > r.budgetMs;
  bars += `<rect x="${x.toFixed(1)}" y="${y(ui).toFixed(1)}" width="0.7" height="${(T + plotH - y(ui)).toFixed(1)}" fill="${over(ui) ? '#e5534b' : '#6ea8fe'}"/>`;
  bars += `<rect x="${(x + 0.7).toFixed(1)}" y="${y(raster).toFixed(1)}" width="0.7" height="${(T + plotH - y(raster)).toFixed(1)}" fill="${over(raster) ? '#e5534b' : '#2f5bb7'}"/>`;
}
const line = (ms, label, color) =>
  `<line x1="${L}" x2="${W - R}" y1="${y(ms)}" y2="${y(ms)}" stroke="${color}" stroke-dasharray="6 4"/>` +
  `<text x="${W - R - 4}" y="${y(ms) - 6}" fill="${color}" font-size="13" text-anchor="end">${label}</text>`;
const ticks = [0, 5, 10, 15, 20].map(
  (ms) => `<text x="${L - 10}" y="${y(ms) + 4}" fill="#9aa4b2" font-size="12" text-anchor="end">${ms} ms</text><line x1="${L}" x2="${W - R}" y1="${y(ms)}" y2="${y(ms)}" stroke="#222a35"/>`,
).join('');
const xticks = Array.from({ length: 7 }, (_, i) => {
  const s = (seconds * i) / 6;
  return `<text x="${L + (plotW * i) / 6}" y="${T + plotH + 22}" fill="#9aa4b2" font-size="12" text-anchor="middle">${s.toFixed(0)} s</text>`;
}).join('');
const f = (s) => `${s.avg.toFixed(1)} / ${s.p99.toFixed(1)} / ${s.max.toFixed(1)}`;
const html = `<html><body style="margin:0;background:#0b0e13;font-family:Segoe UI,Arial,sans-serif">
<svg width="${W}" height="${H}" xmlns="http://www.w3.org/2000/svg">
  <text x="${L}" y="34" fill="#e6edf3" font-size="22" font-weight="600">${title}</text>
  <text x="${L}" y="60" fill="#9aa4b2" font-size="14">Modo profile · Android 15 (CPH2645) · ${r.hz} Hz · datos de los eventos Flutter.Frame del servicio de la VM, la misma fuente que el gráfico de DevTools</text>
  <text x="${L}" y="92" fill="#e6edf3" font-size="15">${r.frames} frames en ${seconds.toFixed(0)} s · sobre el presupuesto de ${r.budgetMs.toFixed(1)} ms: <tspan fill="${r.jankFrames ? '#e5534b' : '#3fb950'}" font-weight="600">${r.jankFrames}</tspan> · sobre 16,7 ms: <tspan fill="${r.over60HzFrames ? '#e5534b' : '#3fb950'}" font-weight="600">${r.over60HzFrames}</tspan></text>
  <text x="${L}" y="116" fill="#9aa4b2" font-size="14">UI (prom / p99 / máx): ${f(r.build)} ms   ·   Raster (prom / p99 / máx): ${f(r.raster)} ms</text>
  ${ticks}${xticks}${bars}
  ${line(1000 / 90, '11,1 ms (90 Hz)', '#d29922')}${line(1000 / 60, '16,7 ms (60 Hz)', '#e5534b')}
  <rect x="${L}" y="${H - 34}" width="12" height="12" fill="#6ea8fe"/><text x="${L + 18}" y="${H - 24}" fill="#9aa4b2" font-size="13">Tiempo de UI</text>
  <rect x="${L + 120}" y="${H - 34}" width="12" height="12" fill="#2f5bb7"/><text x="${L + 138}" y="${H - 24}" fill="#9aa4b2" font-size="13">Tiempo de raster</text>
  <rect x="${L + 260}" y="${H - 34}" width="12" height="12" fill="#e5534b"/><text x="${L + 278}" y="${H - 24}" fill="#9aa4b2" font-size="13">Frame sobre el presupuesto (jank)</text>
</svg></body></html>`;
const browser = await puppeteer.launch({
  executablePath: process.env.CHROME_PATH ?? 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  headless: 'new',
  args: ['--no-sandbox'],
  defaultViewport: { width: W, height: H, deviceScaleFactor: 1 },
});
const tab = await browser.newPage();
await tab.setContent(html);
await tab.screenshot({ path: output });
await browser.close();
console.log('gráfico', output);
