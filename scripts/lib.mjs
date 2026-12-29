// 公共工具：读取色板、颜色换算、写文件
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

export const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
// PINESOOT_PALETTE 只给测试用：换一份色板重新生成，看有没有写死的色值
export const palette = JSON.parse(readFileSync(process.env.PINESOOT_PALETTE ?? join(ROOT, 'palette.json'), 'utf8'));
export const NAMES = ['black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white'];
const cap = (s) => s[0].toUpperCase() + s.slice(1);
export const bright = (n) => `bright${cap(n)}`;
export { cap };

/** 每个版本的扁平视图，模板里直接用 f.bg、f.c[4] 等 */
export const view = (id, v) => ({
  id,
  slug: `pinesoot-${id}`,
  name: v.name,
  zh: v.zh,
  dark: v.appearance === 'dark',
  bg: v.ui.background,
  fg: v.ui.foreground,
  cursor: v.ui.cursor,
  sel: v.ui.selection,
  surface: v.ui.surface,
  border: v.ui.border,
  muted: v.ui.muted,
  faint: v.ui.faint,
  ansi: v.ansi,
  diff: v.diff,
  c: [...NAMES, ...NAMES.map(bright)].map((n) => v.ansi[n]),
});
export const flavors = Object.entries(palette.flavors).map(([id, v]) => view(id, v));

export const rgb = (h) => [1, 3, 5].map((i) => parseInt(h.slice(i, i + 2), 16));
/** 按比例混合：k=0 得到 a，k=1 得到 b */
export const mix = (a, b, k) => `#${rgb(a).map((v, i) => Math.round(v + (rgb(b)[i] - v) * k).toString(16).padStart(2, '0')).join('').toUpperCase()}`;
export const bare = (h) => h.slice(1).toLowerCase();
export const low = (h) => h.toLowerCase();

const lin = (v) => ((v /= 255) <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
const lum = (h) => { const [r, g, b] = rgb(h).map(lin); return 0.2126 * r + 0.7152 * g + 0.0722 * b; };
/** WCAG 2.x 对比度 */
export const contrast = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };

/** Oklab 坐标（Björn Ottosson），用来算感知色差 */
export const lab = (h) => {
  const [r, g, b] = rgb(h).map(lin);
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s, 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s, 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s];
};
export const distance = (a, b) => { const [x, y] = [lab(a), lab(b)]; return Math.hypot(...x.map((v, i) => v - y[i])); };
/** 六种彩色，不含黑白 */
export const COLORS = NAMES.filter((n) => n !== 'black' && n !== 'white');

/** 检查一个版本的配色，返回问题列表。测试和 npm run tweak 共用这一份规则 */
export function check(f) {
  const bad = [];
  const need = (ok, text) => { if (!ok) bad.push(text); };
  const all = { 背景: f.bg, 正文: f.fg, 光标: f.cursor, 选区: f.sel, 浮层: f.surface, 边线: f.border, 次要文字: f.muted, 更次要的文字: f.faint, ...f.diff };
  [...NAMES, ...NAMES.map(bright)].forEach((n) => { all[n] = f.ansi[n]; });
  for (const [n, h] of Object.entries(all)) if (!/^#[0-9A-F]{6}$/.test(h ?? '')) bad.push(`${n} 的色值要写成大写的 #RRGGBB：${h}`);
  if (bad.length) return bad;

  const r = (a, b) => contrast(a, b);
  need(r(f.fg, f.bg) >= 7 && r(f.fg, f.bg) <= 13, `正文对比度 ${r(f.fg, f.bg).toFixed(1)}，应在 7 到 13 之间`);
  for (const n of [...COLORS, ...COLORS.map(bright), 'brightBlack']) need(r(f.ansi[n], f.bg) >= 4.5, `${n} 对比度 ${r(f.ansi[n], f.bg).toFixed(1)}，低于 4.5`);
  for (const [n, h] of [['次要文字', f.muted], ['更次要的文字', f.faint]]) need(r(h, f.bg) >= 4.5, `${n}对比度 ${r(h, f.bg).toFixed(1)}，低于 4.5`);
  for (const n of COLORS) need(r(f.ansi.black, f.ansi[n]) >= 4.2, `黑字放在 ${n} 底上只有 ${r(f.ansi.black, f.ansi[n]).toFixed(1)}，看不清`);
  for (const [k, h] of Object.entries(f.diff)) need(r(f.fg, h) >= 4.5, `正文放在 ${k} 底上只有 ${r(f.fg, h).toFixed(1)}`);
  for (const n of [...COLORS, 'brightBlue']) need(distance(f.ansi[n], f.fg) >= 0.1, `${n} 和正文太接近`);
  // 链接（blue）和行内代码（brightBlue）常常夹在正文里，要分得更开，否则看久了累
  for (const n of ['blue', 'brightBlue']) need(distance(f.ansi[n], f.fg) >= 0.15, `${n} 和正文太接近，看久了会累`);
  for (const a of COLORS) for (const b of COLORS) if (a < b) need(distance(f.ansi[a], f.ansi[b]) >= 0.07, `${a} 和 ${b} 太接近`);
  need(distance(f.sel, f.bg) >= 0.1, '选区和背景太接近');
  for (const n of [...NAMES, ...NAMES.map(bright)]) {
    const [, a, b] = lab(f.ansi[n]);
    const hue = (Math.atan2(b, a) * 180 / Math.PI + 360) % 360;
    need(Math.hypot(a, b) < 0.03 || hue < 270 || hue > 345, `${n} 是紫色`);
  }
  if (f.dark) for (const n of ['背景', '正文', '选区', '浮层', '边线', '次要文字', '更次要的文字', 'black', 'white', 'brightBlack', 'brightWhite']) {
    const [x, y, z] = rgb(all[n]);
    need(x === y && y === z, `${n} 不是中性灰，铺满一屏会偏色`);
  }
  return bad;
}

export const NOTE = 'Pinesoot 松烟 · generated from palette.json, do not edit by hand';
