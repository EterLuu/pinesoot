// README 里的预览图
import { flavors } from '../lib.mjs';

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
// 每段：[颜色, 文字, 是否加粗]
const LEFT = [
  [['cyan', '~/pinesoot'], ['magenta', ' main'], ['yellow', ' ●']],
  [['green', '❯ '], ['green', 'ls'], ['fg', ' -l']],
  [['muted', 'drwxr-xr-x  '], ['blue', 'terminals', 1]],
  [['muted', 'drwxrwxrwx  '], ['blue', 'shared', 1]],
  [['muted', '-rwxr-xr-x  '], ['green', 'install.sh', 1]],
  [['muted', 'lrwxrwxrwx  '], ['cyan', 'latest', 1], ['fg', ' -> README.md']],
  [['muted', '-rw-r--r--  '], ['red', 'backup.tar.gz', 1]],
  [],
  [['green', '❯ '], ['green', 'echo'], ['yellow', ' "hello"'], ['muted', '  # comment']],
  [['red', '❯ '], ['red', 'gti', 1], ['fg', ' status']],
  [['fg', 'zsh: command not found: gti']],
  [['green', '❯ '], ['green', 'git'], ['fg', ' com'], ['muted', 'mit -m "autosuggestion"']],
];
const RIGHT = [
  [['green', '● '], ['yellow', 'Edited', 1], ['fg', ' 1 file '], ['green', '+2'], ['red', ' -1']],
  { bg: 'removed', t: [['red', '- '], ['fg', 'timeout = '], ['magenta', '5']] },
  { bg: 'added', t: [['green', '+ '], ['fg', 'timeout = '], ['magenta', '30']] },
  { bg: 'added', t: [['green', '+ '], ['fg', 'retries = '], ['magenta', '3']] },
  [],
  [['fg', 'Supports '], ['brightBlue', '--fast'], ['fg', ' and '], ['brightBlue', 'default']],
  [['fg', 'See '], ['blue', 'internal/session.go']],
  [],
  [['green', 'PASS', 1], ['fg', ' 18  '], ['yellow', 'WARN', 1], ['fg', ' 1  '], ['red', 'FAIL', 1], ['fg', ' 0']],
  [['muted', '? for shortcuts']],
];

export default Object.fromEntries(flavors.map((f) => {
  const col = (k) => f[k] && typeof f[k] === 'string' ? f[k] : f.ansi[k];
  const W = 960; const L = 25; const top = 70;
  const lines = (rows, x, w) => rows.map((r, i) => {
    const y = top + i * L; const t = Array.isArray(r) ? r : r.t;
    const bg = Array.isArray(r) ? '' : `<rect x="${x - 8}" y="${y - 17}" width="${w}" height="${L}" fill="${f.diff[r.bg]}"/>`;
    return `${bg}<text x="${x}" y="${y}" xml:space="preserve">${t.map(([c, s, b]) => `<tspan fill="${col(c)}"${b ? ' font-weight="700"' : ''}>${esc(s)}</tspan>`).join('')}</text>`;
  }).join('\n');
  const sw = f.c.map((h, i) => `<rect x="${32 + (i % 8) * 112}" y="${392 + (i > 7 ? 26 : 0)}" width="112" height="26" fill="${h}"/>`).join('');
  return [`assets/preview-${f.id}.svg`, `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} 470" role="img" aria-label="${f.name} terminal preview" font-family="ui-monospace,SFMono-Regular,Menlo,Consolas,monospace" font-size="15">
<rect width="${W}" height="470" rx="12" fill="${f.bg}"/>
<text x="32" y="34" fill="${f.muted}" font-size="13">${f.name}  ${f.zh}</text>
${lines(LEFT, 32, 420)}
${lines(RIGHT, 520, 416)}
${sw}
</svg>
`];
}));
