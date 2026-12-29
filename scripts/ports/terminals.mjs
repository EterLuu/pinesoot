// 终端模拟器：把 palette.json 的色值写成各程序的格式，shell 只引用 16 色编号
import { NAMES, NOTE, bare, bright, cap, flavors, low, rgb } from '../lib.mjs';

const each = (fn) => Object.fromEntries(flavors.flatMap((f) => fn(f)));
const range = (fn) => Array.from({ length: 16 }, (_, i) => fn(i)).join('\n');
const list = (f, sep) => f.c.map(low).join(sep);

const wtScheme = (f) => ({
  name: f.name, background: f.bg, foreground: f.fg, cursorColor: f.cursor, selectionBackground: f.sel,
  ...Object.fromEntries(NAMES.flatMap((n) => { const k = n === 'magenta' ? 'purple' : n; return [[k, f.ansi[n]], [bright(k), f.ansi[bright(n)]]]; })),
});
const wtTheme = (f) => ({
  name: f.name,
  tab: { background: 'terminalBackground', unfocusedBackground: '#00000000' },
  tabRow: { background: 'terminalBackground', unfocusedBackground: 'terminalBackground' },
  window: { applicationTheme: f.dark ? 'dark' : 'light' },
});
const json = (o) => `${JSON.stringify(o, null, 2)}\n`;

const windowsTerminal = {
  ...each((f) => [[`terminals/windows-terminal/${f.slug}.json`, json(wtScheme(f))]]),
  'terminals/windows-terminal/fragment.json': json({ schemes: flavors.map(wtScheme) }),
  'terminals/windows-terminal/settings.example.json': json({
    theme: { dark: flavors[0].name, light: flavors[1].name },
    profiles: { defaults: {
      colorScheme: { dark: flavors[0].name, light: flavors[1].name },
      adjustIndistinguishableColors: 'never', intenseTextStyle: 'bold', opacity: 100, useAcrylic: false, padding: '16, 12, 16, 12',
    } },
    themes: flavors.map(wtTheme),
    schemes: flavors.map(wtScheme),
  }),
};

const warp = each((f) => {
  const block = (g) => [...NAMES].sort().map((n) => `    ${n}: "${low(f.ansi[g(n)])}"`).join('\n');
  return [[`terminals/warp/${f.slug.replace('-', '_')}.yaml`, `# ${NOTE}
name: "${f.name}"
accent: "${low(f.ansi.yellow)}"
cursor: "${low(f.cursor)}"
background: "${low(f.bg)}"
foreground: "${low(f.fg)}"
details: ${f.dark ? 'darker' : 'lighter'}
terminal_colors:
  bright:
${block(bright)}
  normal:
${block((n) => n)}
`]];
});

const alacritty = each((f) => [[`terminals/alacritty/${f.slug}.toml`, `# ${NOTE}
[colors.primary]
background = "${f.bg}"
foreground = "${f.fg}"

[colors.cursor]
text = "${f.bg}"
cursor = "${f.cursor}"

[colors.selection]
text = "CellForeground"
background = "${f.sel}"

[colors.search]
matches = { foreground = "${f.bg}", background = "${f.ansi.yellow}" }
focused_match = { foreground = "${f.bg}", background = "${f.ansi.magenta}" }

[colors.normal]
${NAMES.map((n) => `${n} = "${f.ansi[n]}"`).join('\n')}

[colors.bright]
${NAMES.map((n) => `${n} = "${f.ansi[bright(n)]}"`).join('\n')}
`]]);

const kitty = each((f) => [[`terminals/kitty/${f.slug}.conf`, `## name: ${f.name}
## license: MIT
## blurb: ${NOTE}

foreground ${f.fg}
background ${f.bg}
selection_foreground none
selection_background ${f.sel}
cursor ${f.cursor}
cursor_text_color ${f.bg}
url_color ${f.ansi.blue}
active_border_color ${f.ansi.yellow}
inactive_border_color ${f.border}
active_tab_foreground ${f.fg}
active_tab_background ${f.bg}
inactive_tab_foreground ${f.muted}
inactive_tab_background ${f.surface}
tab_bar_background ${f.surface}

${range((i) => `color${i} ${f.c[i]}`)}
`]]);

const wezterm = each((f) => [[`terminals/wezterm/${f.name}.toml`, `# ${NOTE}
[metadata]
name = "${f.name}"

[colors]
foreground = "${f.fg}"
background = "${f.bg}"
cursor_bg = "${f.cursor}"
cursor_border = "${f.cursor}"
cursor_fg = "${f.bg}"
selection_bg = "${f.sel}"
selection_fg = "${f.fg}"
split = "${f.border}"
ansi = [${f.c.slice(0, 8).map((x) => `"${x}"`).join(', ')}]
brights = [${f.c.slice(8).map((x) => `"${x}"`).join(', ')}]
`]]);

const ghostty = each((f) => [[`terminals/ghostty/${f.name}`, `${range((i) => `palette = ${i}=${low(f.c[i])}`)}
background = ${low(f.bg)}
foreground = ${low(f.fg)}
cursor-color = ${low(f.cursor)}
cursor-text = ${low(f.bg)}
selection-background = ${low(f.sel)}
selection-foreground = ${low(f.fg)}
`]]);

const foot = each((f) => [[`terminals/foot/${f.slug}.ini`, `# ${NOTE}
[cursor]
color=${bare(f.bg)} ${bare(f.cursor)}

[colors]
background=${bare(f.bg)}
foreground=${bare(f.fg)}
selection-background=${bare(f.sel)}
selection-foreground=${bare(f.fg)}
urls=${bare(f.ansi.blue)}
${f.c.map((x, i) => `${i < 8 ? 'regular' : 'bright'}${i % 8}=${bare(x)}`).join('\n')}
`]]);

// foot 1.26 起改用 [colors-dark] / [colors-light]，可随系统切换；更早的版本用上面的单文件
const footAuto = { 'terminals/foot/pinesoot.ini': `# ${NOTE}
${flavors.map((f) => `[colors-${f.dark ? 'dark' : 'light'}]
cursor=${bare(f.bg)} ${bare(f.cursor)}
background=${bare(f.bg)}
foreground=${bare(f.fg)}
selection-background=${bare(f.sel)}
selection-foreground=${bare(f.fg)}
urls=${bare(f.ansi.blue)}
${f.c.map((x, i) => `${i < 8 ? 'regular' : 'bright'}${i % 8}=${bare(x)}`).join('\n')}
`).join('\n')}` };

const iterm2 = each((f) => {
  const col = (k, h) => { const [r, g, b] = rgb(h).map((v) => (v / 255).toFixed(10)); return `\t<key>${k}</key>
\t<dict>
\t\t<key>Color Space</key><string>sRGB</string>
\t\t<key>Alpha Component</key><real>1</real>
\t\t<key>Red Component</key><real>${r}</real>
\t\t<key>Green Component</key><real>${g}</real>
\t\t<key>Blue Component</key><real>${b}</real>
\t</dict>`; };
  return [[`terminals/iterm2/${f.slug}.itermcolors`, `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
${[...f.c.map((h, i) => [`Ansi ${i} Color`, h]), ['Background Color', f.bg], ['Foreground Color', f.fg], ['Bold Color', f.fg], ['Cursor Color', f.cursor], ['Cursor Text Color', f.bg], ['Selection Color', f.sel], ['Selected Text Color', f.fg], ['Link Color', f.ansi.blue]].map(([k, h]) => col(k, h)).join('\n')}
</dict>
</plist>
`]];
});

const konsole = each((f) => {
  const sec = (n, h) => `[${n}]\nColor=${rgb(h).join(',')}\n`;
  return [[`terminals/konsole/${f.slug}.colorscheme`, `[General]
Description=${f.name}
Opacity=1
Wallpaper=

${[['Background', f.bg], ['BackgroundIntense', f.surface], ['BackgroundFaint', f.bg], ['Foreground', f.fg], ['ForegroundIntense', f.fg], ['ForegroundFaint', f.muted],
    ...f.c.slice(0, 8).flatMap((h, i) => [[`Color${i}`, h], [`Color${i}Intense`, f.c[i + 8]], [`Color${i}Faint`, h]])].map(([n, h]) => sec(n, h)).join('\n')}`]];
});

const xfce = each((f) => [[`terminals/xfce4-terminal/${f.slug}.theme`, `[Scheme]
Name=${f.name}
ColorForeground=${low(f.fg)}
ColorBackground=${low(f.bg)}
ColorCursor=${low(f.cursor)}
ColorCursorForeground=${low(f.bg)}
ColorCursorUseDefault=FALSE
ColorSelectionBackground=${low(f.sel)}
ColorSelection=${low(f.fg)}
ColorSelectionUseDefault=FALSE
ColorPalette=${list(f, ';')}
`]]);

const gnome = each((f) => { const q = (h) => `'${low(h)}'`; return [[`terminals/gnome-terminal/${f.slug}.dconf`, `[/]
visible-name='${f.name}'
use-theme-colors=false
background-color=${q(f.bg)}
foreground-color=${q(f.fg)}
bold-color-same-as-fg=true
cursor-colors-set=true
cursor-background-color=${q(f.cursor)}
cursor-foreground-color=${q(f.bg)}
highlight-colors-set=true
highlight-background-color=${q(f.sel)}
highlight-foreground-color=${q(f.fg)}
palette=[${f.c.map(q).join(', ')}]
`]]; });

const ptyxis = { 'terminals/ptyxis/pinesoot.palette': `[Palette]
Name=Pinesoot
Primary=true

${flavors.map((f) => `[${f.dark ? 'Dark' : 'Light'}]
Foreground=${low(f.fg)}
Background=${low(f.bg)}
Cursor=${low(f.cursor)}
${range((i) => `Color${i}=${low(f.c[i])}`)}
`).join('\n')}` };

const tilix = each((f) => [[`terminals/tilix/${f.slug}.json`, json({
  name: f.name, comment: NOTE, 'use-theme-colors': false, 'foreground-color': f.fg, 'background-color': f.bg,
  'use-cursor-color': true, 'cursor-foreground-color': f.bg, 'cursor-background-color': f.cursor,
  'use-highlight-color': true, 'highlight-foreground-color': f.fg, 'highlight-background-color': f.sel, palette: f.c,
})]]);

const terminator = each((f) => [[`terminals/terminator/${f.slug}.config`, `[profiles]
  [[${f.name}]]
    background_color = "${low(f.bg)}"
    foreground_color = "${low(f.fg)}"
    cursor_color_default = False
    cursor_bg_color = "${low(f.cursor)}"
    palette = "${list(f, ':')}"
`]]);

const rio = each((f) => [[`terminals/rio/${f.slug}.toml`, `# ${NOTE}
[colors]
background = '${low(f.bg)}'
foreground = '${low(f.fg)}'
cursor = '${low(f.cursor)}'
selection-background = '${low(f.sel)}'
selection-foreground = '${low(f.fg)}'
${NAMES.map((n) => `${n} = '${low(f.ansi[n])}'`).join('\n')}
${NAMES.map((n) => `light-${n} = '${low(f.ansi[bright(n)])}'`).join('\n')}
`]]);

const termux = each((f) => [[`terminals/termux/${f.slug}.properties`, `# ${NOTE}
background=${low(f.bg)}
foreground=${low(f.fg)}
cursor=${low(f.cursor)}
${range((i) => `color${i}=${low(f.c[i])}`)}
`]]);

const vscode = each((f) => [[`terminals/vscode/${f.slug}.json`, json({ 'workbench.colorCustomizations': {
  'terminal.background': f.bg, 'terminal.foreground': f.fg, 'terminalCursor.background': f.bg, 'terminalCursor.foreground': f.cursor, 'terminal.selectionBackground': f.sel,
  ...Object.fromEntries(NAMES.flatMap((n) => [[`terminal.ansi${cap(n)}`, f.ansi[n]], [`terminal.ansiBright${cap(n)}`, f.ansi[bright(n)]]])),
}, 'terminal.integrated.minimumContrastRatio': 1 })]]);

const xresources = each((f) => [[`terminals/xresources/${f.slug}.Xresources`, `! ${NOTE}
*.background: ${f.bg}
*.foreground: ${f.fg}
*.cursorColor: ${f.cursor}
${range((i) => `*.color${i}: ${f.c[i]}`)}
`]]);

const putty = each((f) => {
  const v = [f.fg, f.fg, f.bg, f.surface, f.bg, f.cursor, ...NAMES.flatMap((n) => [f.ansi[n], f.ansi[bright(n)]])];
  return [[`terminals/putty/${f.slug}.reg`, `Windows Registry Editor Version 5.00\r\n\r\n[HKEY_CURRENT_USER\\Software\\SimonTatham\\PuTTY\\Sessions\\${f.name.replace(' ', '%20')}]\r\n${v.map((h, i) => `"Colour${i}"="${rgb(h).join(',')}"`).join('\r\n')}\r\n`]];
});

export default { ...windowsTerminal, ...warp, ...alacritty, ...kitty, ...wezterm, ...ghostty, ...foot, ...footAuto, ...iterm2, ...konsole, ...xfce, ...gnome, ...ptyxis, ...tilix, ...terminator, ...rio, ...termux, ...vscode, ...xresources, ...putty };
