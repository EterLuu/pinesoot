import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { ROOT, check, contrast, distance, flavors, view } from '../scripts/lib.mjs';
import { files } from '../scripts/build.mjs';

const HEX = /^#[0-9A-F]{6}$/;

for (const f of flavors) {
  test(`${f.name}：对比度、区分度、不含紫色、灰色不偏色`, () => assert.deepEqual(check(f), []));
}

test('规则本身有效：故意改坏的颜色都能查出来', () => {
  const ink = JSON.parse(readFileSync(join(ROOT, 'palette.json'), 'utf8')).flavors.ink;
  const cases = [['ui', 'background', '#222120'], ['ui', 'foreground', '#FFFFFF'], ['ui', 'faint', '#555555'], ['ui', 'selection', '#262626'], ['ansi', 'blue', '#B8C4CC'], ['ansi', 'black', '#777777'],
    ['ansi', 'red', '#5A2A2A'], ['ansi', 'magenta', '#C08AF0'], ['ansi', 'cyan', '#9CC47D'], ['diff', 'added', '#9CC47D'], ['ansi', 'green', 'green'], ['ansi', 'brightBlue', undefined]];
  for (const [group, key, value] of cases) {
    const copy = structuredClone(ink);
    copy[group][key] = value;
    assert.ok(check(view('ink', copy)).length > 0, `${group}.${key} = ${value} 没有查出来`);
  }
});

test('颜色只写在 palette.json：换掉整个色板后，没有任何旧颜色留下', () => {
  const dir = mkdtempSync(join(tmpdir(), 'pinesoot-'));
  const text = readFileSync(join(ROOT, 'palette.json'), 'utf8');
  const swapped = text.replace(/#([0-9A-F]{6})/g, (_, h) => `#${(parseInt(h, 16) ^ 0x1d2b17).toString(16).padStart(6, '0').toUpperCase()}`);
  writeFileSync(join(dir, 'palette.json'), swapped);
  const url = JSON.stringify(new URL('../scripts/build.mjs', import.meta.url).href);
  const out = execFileSync(process.execPath, ['--input-type=module', '-e', `import { files } from ${url}; process.stdout.write(JSON.stringify(files));`],
    { env: { ...process.env, PINESOOT_PALETTE: join(dir, 'palette.json') }, maxBuffer: 1 << 26, encoding: 'utf8' });
  rmSync(dir, { recursive: true });
  const other = JSON.parse(out);
  assert.deepEqual(Object.keys(other).sort(), Object.keys(files).sort());
  // 各种写法：#hex、不带 # 的 hex、r,g,b、终端转义里的 r;g;b、iTerm2 的小数
  const colors = (body) => new Set([...body.matchAll(/(?<![0-9a-z])#?(?=[0-9a-f]*[0-9])[0-9a-f]{6}(?:[0-9a-f]{2})?(?![0-9a-z])|\b\d{1,3},\s?\d{1,3},\s?\d{1,3}\b|[34]8;2;\d+;\d+;\d+/gi)].map((m) => m[0].toLowerCase())
    .concat([...body.matchAll(/<dict>(?:(?!<dict>)[\s\S])*?<\/dict>/g)].map((m) => [...m[0].matchAll(/<real>([\d.]+)<\/real>/g)].map((x) => x[1]).join()).filter((x) => x.includes('.'))));
  // Codex 用「编号」形式的颜色；全透明是界面设置，不是配色
  const allowed = (path, c) => (path === 'agents/codex/pinesoot.tmTheme' && /^#0[0-9a-f]0000(00|01)$/.test(c)) || c === '#00000000' || c === '16, 12, 16'; // 最后一个是窗口内边距
  for (const [path, body] of Object.entries(files)) {
    const after = colors(other[path]);
    for (const c of colors(body)) assert.ok(!after.has(c) || allowed(path, c), `${path} 里写死了 ${c}`);
  }
});

test('shell 主题只用终端 16 色，不含具体色值', () => {
  for (const [path, body] of Object.entries(files)) {
    if (path.startsWith('shells/')) assert.doesNotMatch(body.replace(/^\uFEFF?#.*$/gm, ''), /#[0-9a-f]{6}\b|[34]8;[25];/i, path);
  }
});

test('Rio 的亮色键名用连字符', () => {
  for (const f of flavors) assert.match(files[`terminals/rio/${f.slug}.toml`], /^light-black = /m);
});

test('版本号一致', () => {
  const version = JSON.parse(readFileSync(join(ROOT, 'package.json'), 'utf8')).version;
  assert.equal(readFileSync(join(ROOT, 'CHANGELOG.md'), 'utf8').match(/^## \[([\d.]+)\]/m)[1], version);
});

test('Antigravity：字段与官方文档一致，底色上的文字可读', () => {
  const COLOR_KEYS = 'bg fg accent border userFg agentFg addFg addBg addWordBg removeFg removeBg removeWordBg lineNumFg toolFg taskFg errorFg warningFg linkFg mutedFg dimFg hoverBg searchBg searchActiveBg'.split(' ');
  const CODE_KEYS = 'keyword string comment number type func atom variable builtin operator meta property tag'.split(' ');
  for (const f of flavors) {
    const t = JSON.parse(files[`agents/antigravity/${f.slug}.json`]);
    assert.deepEqual(Object.keys(t.colors).sort(), COLOR_KEYS.sort());
    assert.deepEqual(Object.keys(t.code).sort(), CODE_KEYS.sort());
    assert.equal(t.light, !f.dark);
    assert.ok(distance(t.colors.accent, t.colors.linkFg) >= 0.14, '行内代码（accent）和链接太接近');
    // 桌面版的提示词用同样的搭配
    assert.ok(files['agents/antigravity/app-prompt.md'].includes(`links ${t.colors.linkFg}, inline code ${t.colors.accent}`));
    assert.ok(distance(t.colors.accent, t.colors.fg) >= 0.1, '行内代码（accent）和正文太接近');
    for (const h of [...Object.values(t.colors), ...Object.values(t.code)]) assert.match(h, HEX);
    for (const k of ['hoverBg', 'searchBg', 'searchActiveBg']) assert.ok(contrast(f.fg, t.colors[k]) >= 4.5, k);
    for (const [k, h] of Object.entries(t.code)) for (const b of ['addBg', 'removeBg']) assert.ok(contrast(h, t.colors[b]) >= 3.5, `${f.name} ${k} 在 ${b} 上 ${contrast(h, t.colors[b]).toFixed(2)}`);
  }
});

test('JSON 文件可解析，且没有模板残留', () => {
  for (const [path, body] of Object.entries(files)) {
    if (path.endsWith('.json')) JSON.parse(body);
    assert.doesNotMatch(body, /undefined|NaN|\[object/, path);
  }
});
