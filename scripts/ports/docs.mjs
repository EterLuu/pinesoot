// 色板文档
import { NAMES, NOTE, bright, contrast, flavors } from '../lib.mjs';

const row = (f, name, h) => `| ${name} | \`${h}\` | ${contrast(h, f.bg).toFixed(1)} |`;
export default { 'docs/palette.md': `<!-- ${NOTE} -->
# 色板 Palette

对比度按 WCAG 2.x 计算，对象是各自的背景色。
${flavors.map((f) => `
## ${f.name} · ${f.zh}

| 界面 | 色值 | 对比度 |
| --- | --- | --- |
| 背景 background | \`${f.bg}\` | – |
${[['正文 foreground', f.fg], ['次要文字 muted', f.muted], ['更次要的文字 faint', f.faint], ['光标 cursor', f.cursor]].map(([n, h]) => row(f, n, h)).join('\n')}
| 选区 selection | \`${f.sel}\` | – |
| 浮层 surface | \`${f.surface}\` | – |
| 边线 border | \`${f.border}\` | – |
| diff 新增 added | \`${f.diff.added}\` | – |
| diff 新增的词 addedWord | \`${f.diff.addedWord}\` | – |
| diff 删除 removed | \`${f.diff.removed}\` | – |
| diff 删除的词 removedWord | \`${f.diff.removedWord}\` | – |

| 编号 | 名称 | 普通 | 对比度 | 编号 | 亮色 | 对比度 |
| --- | --- | --- | --- | --- | --- | --- |
${NAMES.map((n, i) => `| ${i} | ${n} | \`${f.ansi[n]}\` | ${contrast(f.ansi[n], f.bg).toFixed(1)} | ${i + 8} | \`${f.ansi[bright(n)]}\` | ${contrast(f.ansi[bright(n)], f.bg).toFixed(1)} |`).join('\n')}
`).join('')}
\`black\` 接近背景色，只适合当底色。\`magenta\` 是橙色：这套配色没有紫色。
` };
