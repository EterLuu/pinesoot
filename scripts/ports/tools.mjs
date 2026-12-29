// 命令行工具与编程助手
import { NOTE, bright, flavors, mix } from '../lib.mjs';

const each = (fn) => Object.fromEntries(flavors.flatMap((f) => fn(f)));

const delta = each((f) => [[`tools/delta/${f.slug}.gitconfig`, `# ${NOTE}
[delta]
    syntax-theme = ansi
    ${f.dark ? 'dark' : 'light'} = true
    # 不加这行，终端没声明真彩时（SSH、WSL 里常见）增删两种底色会变成同一种灰
    true-color = always
    minus-style = syntax "${f.diff.removed}"
    minus-emph-style = syntax "${f.diff.removedWord}"
    plus-style = syntax "${f.diff.added}"
    plus-emph-style = syntax "${f.diff.addedWord}"
    line-numbers-minus-style = red
    line-numbers-plus-style = green
    line-numbers-zero-style = brightblack
    file-style = bold yellow
    file-decoration-style = brightblack ul
    hunk-header-decoration-style = none
    whitespace-error-style = reverse red
`]]);

const tmux = `# ${NOTE}
# 用法：在 ~/.tmux.conf 里加  source-file ~/.config/pinesoot/tmux.conf
set -g status-style "bg=black,fg=white"
set -g window-status-current-style "fg=yellow,bold"
set -g pane-border-style "fg=brightblack"
set -g pane-active-border-style "fg=green"
set -g message-style "bg=black,fg=yellow"
set -g mode-style "bg=yellow,fg=black"
`;

// 选中行用具体色值：16 色里的 black 在浅色版上几乎看不见
const lazygit = each((f) => [[`tools/lazygit/${f.slug}.yml`, `# ${NOTE}
gui:
  theme:
    activeBorderColor: [yellow, bold]
    inactiveBorderColor: [default]
    searchingActiveBorderColor: [cyan, bold]
    optionsTextColor: [blue]
    selectedLineBgColor: ['${f.sel}']
    cherryPickedCommitFgColor: [black]
    cherryPickedCommitBgColor: [cyan]
    unstagedChangesColor: [red]
    defaultFgColor: [default]
`]]);

const btop = each((f) => {
  const a = f.ansi; const grad = (n) => [[`${n}_start`, a.green], [`${n}_mid`, a.yellow], [`${n}_end`, a.red]];
  const rows = [['main_bg', f.bg], ['main_fg', f.fg], ['title', f.fg], ['hi_fg', a.yellow], ['selected_bg', f.sel], ['selected_fg', f.fg], ['inactive_fg', f.muted], ['graph_text', f.muted], ['meter_bg', f.border], ['proc_misc', a.cyan],
    ['cpu_box', f.muted], ['mem_box', f.muted], ['net_box', f.muted], ['proc_box', f.muted], ['div_line', f.border], ...['temp', 'cpu', 'free', 'cached', 'available', 'used', 'download', 'upload', 'process'].flatMap(grad)];
  return [[`tools/btop/${f.slug}.theme`, `# ${NOTE}\n${rows.map(([k, v]) => `theme[${k}]="${v}"`).join('\n')}\n`]];
});

const zellij = { 'tools/zellij/pinesoot.kdl': `// ${NOTE}
themes {
${flavors.map((f) => `    ${f.slug} {
        fg "${f.fg}"
        bg "${f.sel}"
        black "${f.dark ? f.bg : f.surface}"
        red "${f.ansi.red}"
        green "${f.ansi.green}"
        yellow "${f.ansi.yellow}"
        blue "${f.ansi.blue}"
        magenta "${f.ansi.magenta}"
        cyan "${f.ansi.cyan}"
        white "${f.fg}"
        orange "${f.ansi.magenta}"
    }`).join('\n')}
}
` };

// Vim / Neovim：开了 termguicolors 用精确色值，否则用终端 16 色
const vim = () => {
  const K = { bg: ['bg', 'NONE'], fg: ['fg', 'NONE'], surface: ['surface', 0], sel: ['sel', 3], border: ['border', 8], muted: ['muted', 8], red: ['red', 1], green: ['green', 2], yellow: ['yellow', 3], blue: ['blue', 4], orange: ['magenta', 5], cyan: ['cyan', 6], code: ['brightBlue', 12], none: [null, 'NONE'], add: ['+added', 'NONE'], del: ['+removed', 'NONE'], addw: ['+addedWord', 3], cursor: ['cursor', 5], sp: [null, 'NONE'] };
  const G = `Normal fg bg|NormalFloat fg surface|FloatBorder muted surface|Cursor bg cursor|CursorLine none surface|CursorColumn none surface|ColorColumn none surface|LineNr muted none|CursorLineNr yellow none bold|SignColumn muted none|FoldColumn muted none|Folded muted surface|VertSplit border none|WinSeparator border none|StatusLine fg surface bold|StatusLineNC muted surface|TabLine muted surface|TabLineFill muted surface|TabLineSel yellow none bold|Visual none sel|Search bg yellow|IncSearch bg orange|CurSearch bg orange|MatchParen orange sel bold|Pmenu fg surface|PmenuSel bg yellow|PmenuSbar none surface|PmenuThumb none muted|NonText border none|SpecialKey border none|Whitespace border none|EndOfBuffer border none|Directory blue none bold|Title yellow none bold|Question green none|MoreMsg green none|ModeMsg fg none bold|ErrorMsg red none bold|WarningMsg yellow none|WildMenu bg yellow|QuickFixLine none sel|Conceal muted none|DiffAdd none add|DiffChange none surface|DiffDelete red del|DiffText none addw bold|Added green none|Changed yellow none|Removed red none|diffAdded green none|diffRemoved red none|SpellBad red none underline|SpellCap yellow none underline|SpellRare cyan none underline|SpellLocal cyan none underline|Comment muted none italic|String green none|Character green none|Number orange none|Float orange none|Boolean orange none|Constant orange none|Identifier fg none|Function blue none|Statement yellow none|Conditional yellow none|Repeat yellow none|Label yellow none|Keyword yellow none|Exception red none|Operator cyan none|PreProc yellow none|Include yellow none|Define yellow none|Macro cyan none|Type cyan none|StorageClass yellow none|Structure cyan none|Typedef cyan none|Special code none|SpecialChar code none|Delimiter fg none|Tag blue none|Underlined blue none underline|Error red none bold|Todo yellow none bold|DiagnosticError red none|DiagnosticWarn yellow none|DiagnosticInfo blue none|DiagnosticHint cyan none|DiagnosticOk green none`.split('|').map((x) => x.split(' '));
  const val = (f, k) => { const s = K[k][0]; if (!s) return 'NONE'; if (s[0] === '+') return f.diff[s.slice(1)]; return f[s] ?? f.ansi[s]; };
  const block = (f) => G.map(([g, fg, bg, attr = 'NONE']) => {
    // 16 色模式下，亮底上的字用黑色编号
    // 没有柔和的底色可用，所以选区和改动的词用黄底黑字，新增行用绿字
    const cf = g === 'DiffAdd' ? 2 : fg === 'bg' || ['sel', 'addw'].includes(bg) ? 0 : K[fg][1];
    return `  hi ${g} guifg=${val(f, fg)} guibg=${val(f, bg)} gui=${attr} ctermfg=${cf} ctermbg=${bg === 'bg' ? 'NONE' : K[bg][1]} cterm=${attr === 'italic' ? 'NONE' : attr}`;
  }).join('\n');
  return `" ${NOTE}
" Vim / Neovim 配色：set background=dark|light 切换深浅
" 建议开启 termguicolors；不开时使用终端自己的 16 色
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'pinesoot'

if &background ==# 'dark'
${block(flavors.find((f) => f.dark))}
else
${block(flavors.find((f) => !f.dark))}
endif

" 内置终端也用同一套颜色
if has('terminal') && !has('nvim')
${flavors.map((f, i) => `  ${i ? 'else' : `if &background ==# 'dark'`}\n    let g:terminal_ansi_colors = [${f.c.map((h) => `'${h}'`).join(', ')}]`).join('\n')}
  endif
endif
if has('nvim')
${flavors.map((f, i) => `  ${i ? 'else' : `if &background ==# 'dark'`}\n${f.c.map((h, n) => `    let g:terminal_color_${n} = '${h}'`).join('\n')}`).join('\n')}
  endif
endif
`;
};

// Codex：颜色以「编号」形式写入（alpha 00 = 16 色编号，01 = 默认前景）
const codex = () => {
  const A = (n) => `#${n.toString(16).padStart(2, '0').toUpperCase()}000000`; const D = '#00000001';
  const R = [['comment, constant.other, codex.secondary', A(8)], ['string', A(2)], ['constant, constant.numeric, constant.language', A(5)], ['keyword, storage, keyword.control', A(3)], ['keyword.operator, punctuation', A(8)], ['entity.name.function, support.function, entity.name.tag', A(6)], ['entity.name.type, support.type, entity.name.class', A(3)], ['variable, markup.heading, entity.name.section', D], ['invalid, codex.danger, markup.deleted', A(1)], ['codex.success, markup.inserted', A(2)], ['codex.warning, markup.changed', A(3)], ['codex.accent, codex.info, markup.underline.link', A(4)], ['markup.inline.raw, markup.raw.inline', A(12)], ['markup.list.numbered, markup.list.unnumbered, markup.list.bullet, markup.quote', A(8)]];
  const kv = (k, v) => `<key>${k}</key><string>${v}</string>`;
  return `<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<!-- ${NOTE} -->
<plist version="1.0"><dict>
${kv('name', 'Pinesoot')}
<key>settings</key><array>
<dict><key>settings</key><dict>${kv('background', D)}${kv('foreground', D)}</dict></dict>
${R.map(([s, c]) => `<dict>${kv('scope', s)}<key>settings</key><dict>${kv('foreground', c)}</dict></dict>`).join('\n')}
</array></dict></plist>
`;
};

const claude = each((f) => {
  const a = f.ansi; const S = (n) => `${n}_FOR_SUBAGENTS_ONLY`;
  return [[`agents/claude-code/${f.slug}.json`, `${JSON.stringify({ name: f.name, base: f.dark ? 'dark' : 'light', overrides: {
    claude: a.magenta, claudeShimmer: a.yellow, text: f.fg, inverseText: f.bg, inactive: f.muted, inactiveShimmer: f.fg, subtle: f.muted, suggestion: a.blue, permission: a.blue, permissionShimmer: a.cyan, remember: a.blue,
    success: a.green, error: a.red, warning: a.yellow, warningShimmer: a[bright('yellow')], merged: a.cyan, promptBorder: f.muted, promptBorderShimmer: f.fg, planMode: a.cyan, autoAccept: a.green, bashBorder: a.yellow, ide: a.blue, fastMode: a.magenta, fastModeShimmer: a.yellow, effortUltra: a.yellow,
    diffAdded: f.diff.added, diffRemoved: f.diff.removed, diffAddedDimmed: mix(f.surface, f.diff.added, 0.5), diffRemovedDimmed: mix(f.surface, f.diff.removed, 0.5), diffAddedWord: f.diff.addedWord, diffRemovedWord: f.diff.removedWord,
    userMessageBackground: f.surface, userMessageBackgroundHover: f.border, bashMessageBackgroundColor: f.surface, memoryBackgroundColor: f.surface, selectionBg: f.sel, composerSidebarBackground: f.surface,
    rate_limit_fill: a.blue, rate_limit_empty: f.border, briefLabelYou: a.cyan, briefLabelClaude: a.magenta,
    [S('red')]: a.red, [S('blue')]: a.blue, [S('green')]: a.green, [S('yellow')]: a.yellow, [S('purple')]: f.muted, [S('orange')]: a.magenta, [S('pink')]: a[bright('red')], [S('cyan')]: a.cyan,
  } }, null, 2)}\n`]];
});

// Antigravity CLI（1.6.1+）：字段见 https://antigravity.google/docs/themes
// 行内代码没有单独的字段，自定义主题里它和 accent 同色（见 antigravity-cli 的 issue 2841），
// 所以 accent 用绿，和蓝色的链接分开。base 用 terminal，避免 light 给行内代码加灰底
const antigravity = each((f) => {
  const a = f.ansi;
  return [[`agents/antigravity/${f.slug}.json`, `${JSON.stringify({
    name: f.name, base: 'terminal', light: !f.dark, paintScreen: false,
    colors: {
      bg: f.bg, fg: f.fg, accent: a.green, border: f.muted, userFg: f.fg, agentFg: a.green,
      addFg: a.green, addBg: f.diff.added, addWordBg: f.diff.addedWord, removeFg: a.red, removeBg: f.diff.removed, removeWordBg: f.diff.removedWord,
      lineNumFg: f.faint, toolFg: a.yellow, taskFg: a.cyan, errorFg: a.red, warningFg: a.yellow, linkFg: a.blue, mutedFg: f.muted, dimFg: f.faint,
      hoverBg: f.surface, searchBg: f.sel, searchActiveBg: mix(a.yellow, f.bg, 0.7),
    },
    code: {
      keyword: a.yellow, string: a.green, comment: f.muted, number: a.magenta, type: a.cyan, func: a.blue, atom: a.magenta,
      variable: f.fg, builtin: a.cyan, operator: f.muted, meta: a.magenta, property: f.fg, tag: a.blue,
    },
  }, null, 2)}\n`]];
});

// Antigravity 桌面版的主题字段没有公开文档，只能让它自己的 /theme 按色值生成
const antigravityApp = { 'agents/antigravity/app-prompt.md': `<!-- ${NOTE} -->
# Antigravity 桌面版

需要桌面版 2.42.0 以上。官方没有公开桌面版主题文件的字段，所以这里不提供现成文件，而是提供一段提示词：在桌面版的对话框里粘贴下面这段，由它生成主题插件。

\`\`\`text
/theme Create a paired Light and Dark theme plugin named "Pinesoot". Use exactly these hex values and do not add wallpapers, gradients or purple.
${flavors.map((f) => `
${f.dark ? 'Dark' : 'Light'} theme "${f.name}":
background ${f.bg}, surface ${f.surface}, border ${f.border}, selection ${f.sel}
text ${f.fg}, secondary text ${f.muted}, accent ${f.ansi.green}, links ${f.ansi.blue}, inline code ${f.ansi.green}
success ${f.ansi.green}, warning ${f.ansi.yellow}, error ${f.ansi.red}
diff added ${f.diff.added}, diff removed ${f.diff.removed}
syntax: keyword ${f.ansi.yellow}, string ${f.ansi.green}, comment ${f.muted}, number and constant ${f.ansi.magenta}, type and builtin ${f.ansi.cyan}, function and tag ${f.ansi.blue}`).join('\n')}
\`\`\`

生成后在 Plugins → Installed 里打开它，点 Apply。
` };

export default { ...delta, 'tools/tmux/tmux.conf': tmux, ...lazygit, ...btop, ...zellij, 'tools/vim/colors/pinesoot.vim': vim(), 'agents/codex/pinesoot.tmTheme': codex(), ...claude, ...antigravity, ...antigravityApp };
