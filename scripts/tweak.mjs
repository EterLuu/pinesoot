#!/usr/bin/env node
// 微调颜色：盯着 palette.json，每次保存就把颜色套用到当前终端，不写任何文件
//   npm run tweak            深色版
//   npm run tweak -- paper   浅色版
import { readFileSync, watchFile } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const file = join(dirname(fileURLToPath(import.meta.url)), '..', 'palette.json');
const id = process.argv[2] ?? 'ink';
const tty = process.stdout.isTTY;
const read = () => {
  const { flavors } = JSON.parse(readFileSync(file, 'utf8'));
  if (!flavors?.[id]) throw new Error(`没有 ${id} 这个版本，可选：${Object.keys(flavors ?? {}).join('、')}`);
  return flavors[id];
};

let lib;
try {
  read();
  lib = await import('./lib.mjs');
} catch (e) {
  console.error(e instanceof SyntaxError ? `palette.json 格式不对，先改好再运行：${e.message}` : e.message);
  process.exit(1);
}
const { NAMES, bright, check, contrast, rgb, view } = lib;

const osc = (s) => (tty ? `\x1b]${s}\x07` : ''); // 不在终端里时不改颜色
const c = (n, s) => `\x1b[${n}m${s}\x1b[0m`;

function render() {
  const f = view(id, read());
  const problems = check(f);
  if (problems.some((p) => p.includes('色值要写成'))) throw new Error(problems.join('\n'));
  const slots = [...NAMES, ...NAMES.map(bright)];
  const bg = (h) => `48;2;${rgb(h).join(';')}`;
  const ratio = (h) => contrast(h, f.bg).toFixed(1).padStart(5);
  const out = [slots.map((n, i) => osc(`4;${i};${f.ansi[n]}`)).join('') + osc(`10;${f.fg}`) + osc(`11;${f.bg}`) + osc(`12;${f.cursor}`)];
  out.push((tty ? '\x1b[2J\x1b[H' : '') + c(1, f.name) + `  ${c(90, '改 palette.json 并保存，这里立刻更新。Ctrl+C 退出')}`, '');
  out.push(`  正文          ${f.fg} ${ratio(f.fg)}`);
  for (const [i, n] of NAMES.entries()) {
    if (n === 'black' || n === 'white') continue;
    out.push(`  ${c(30 + i, n.padEnd(8))} ${c(40 + i, '  ')}   ${f.ansi[n]} ${ratio(f.ansi[n])}    ${c(90 + i, bright(n).padEnd(14))} ${c(100 + i, '  ')} ${f.ansi[bright(n)]} ${ratio(f.ansi[bright(n)])}`);
  }
  out.push(`  ${c(90, '次要文字')}      ${f.ansi.brightBlack} ${ratio(f.ansi.brightBlack)}`, '');
  out.push(`  ${c(32, 'ink@pine')} ${c(34, '~/pinesoot')} ${c(33, 'main')} $ ${c(32, 'git')} commit -m ${c(33, '"tweak"')}  ${c(90, '# 注释')}`);
  out.push(`  ${c(33, 'const')} ${c(34, 'load')} = (${c(35, '42')}, ${c(32, "'text'")}) => ${c(36, 'Map')}  ${c(31, 'error')}  ${c(94, 'inline code')}`);
  out.push(`  ${c(bg(f.sel), ' 选中的文字 ')}  ${c(bg(f.diff.added), ' + 新增 ')}${c(bg(f.diff.addedWord), '词')}  ${c(bg(f.diff.removed), ' - 删除 ')}${c(bg(f.diff.removedWord), '词')}`, '');
  out.push(...(problems.length ? problems.map((p) => `  ⚠ ${p}`) : [`  ${c(32, '✓')} 对比度和区分度都合格`]));
  return out.join('\n');
}

function show() {
  try { console.log(render()); return true; } catch (e) { console.log(`\n还不能套用：${e.message}`); return false; }
}

// 不管怎么退出，都恢复终端原来的颜色
process.on('exit', () => { if (tty) process.stdout.write(osc('104') + osc('110') + osc('111') + osc('112')); });
for (const s of ['SIGINT', 'SIGTERM', 'SIGHUP', 'SIGQUIT']) {
  process.on(s, () => {
    console.log('\n满意的话运行 npm run build && npm test，再重新安装。终端颜色没有恢复时，新开一个标签页即可。');
    process.exit(0);
  });
}

const ok = show();
if (!tty) process.exit(ok ? 0 : 1); // 不在终端里只输出一次
watchFile(file, { interval: 300 }, show);
