" Pinesoot 松烟 · generated from palette.json, do not edit by hand
" Vim / Neovim 配色：set background=dark|light 切换深浅
" 建议开启 termguicolors；不开时使用终端自己的 16 色
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'pinesoot'

if &background ==# 'dark'
  hi Normal guifg=#CACACA guibg=#212121 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi NormalFloat guifg=#CACACA guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi FloatBorder guifg=#9D9D9D guibg=#2C2C2C gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi Cursor guifg=#212121 guibg=#F3A27B gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi CursorLine guifg=NONE guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi CursorColumn guifg=NONE guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi ColorColumn guifg=NONE guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi LineNr guifg=#9D9D9D guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi CursorLineNr guifg=#E0BB6E guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi SignColumn guifg=#9D9D9D guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi FoldColumn guifg=#9D9D9D guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Folded guifg=#9D9D9D guibg=#2C2C2C gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi VertSplit guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi WinSeparator guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi StatusLine guifg=#CACACA guibg=#2C2C2C gui=bold ctermfg=NONE ctermbg=0 cterm=bold
  hi StatusLineNC guifg=#9D9D9D guibg=#2C2C2C gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLine guifg=#9D9D9D guibg=#2C2C2C gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLineFill guifg=#9D9D9D guibg=#2C2C2C gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLineSel guifg=#E0BB6E guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi Visual guifg=NONE guibg=#424242 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi Search guifg=#212121 guibg=#E0BB6E gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi IncSearch guifg=#212121 guibg=#F3A27B gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi CurSearch guifg=#212121 guibg=#F3A27B gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi MatchParen guifg=#F3A27B guibg=#424242 gui=bold ctermfg=0 ctermbg=3 cterm=bold
  hi Pmenu guifg=#CACACA guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi PmenuSel guifg=#212121 guibg=#E0BB6E gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi PmenuSbar guifg=NONE guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi PmenuThumb guifg=NONE guibg=#9D9D9D gui=NONE ctermfg=NONE ctermbg=8 cterm=NONE
  hi NonText guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi SpecialKey guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Whitespace guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi EndOfBuffer guifg=#383838 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Directory guifg=#69A7D4 guibg=NONE gui=bold ctermfg=4 ctermbg=NONE cterm=bold
  hi Title guifg=#E0BB6E guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi Question guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi MoreMsg guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi ModeMsg guifg=#CACACA guibg=NONE gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
  hi ErrorMsg guifg=#EA8180 guibg=NONE gui=bold ctermfg=1 ctermbg=NONE cterm=bold
  hi WarningMsg guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi WildMenu guifg=#212121 guibg=#E0BB6E gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi QuickFixLine guifg=NONE guibg=#424242 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi Conceal guifg=#9D9D9D guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi DiffAdd guifg=NONE guibg=#2A3528 gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi DiffChange guifg=NONE guibg=#2C2C2C gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi DiffDelete guifg=#EA8180 guibg=#3F2C2A gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi DiffText guifg=NONE guibg=#394E35 gui=bold ctermfg=0 ctermbg=3 cterm=bold
  hi Added guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Changed guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Removed guifg=#EA8180 guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi diffAdded guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi diffRemoved guifg=#EA8180 guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi SpellBad guifg=#EA8180 guibg=NONE gui=underline ctermfg=1 ctermbg=NONE cterm=underline
  hi SpellCap guifg=#E0BB6E guibg=NONE gui=underline ctermfg=3 ctermbg=NONE cterm=underline
  hi SpellRare guifg=#79CAB5 guibg=NONE gui=underline ctermfg=6 ctermbg=NONE cterm=underline
  hi SpellLocal guifg=#79CAB5 guibg=NONE gui=underline ctermfg=6 ctermbg=NONE cterm=underline
  hi Comment guifg=#9D9D9D guibg=NONE gui=italic ctermfg=8 ctermbg=NONE cterm=NONE
  hi String guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Character guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Number guifg=#F3A27B guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Float guifg=#F3A27B guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Boolean guifg=#F3A27B guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Constant guifg=#F3A27B guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Identifier guifg=#CACACA guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi Function guifg=#69A7D4 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi Statement guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Conditional guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Repeat guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Label guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Keyword guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Exception guifg=#EA8180 guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi Operator guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi PreProc guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Include guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Define guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Macro guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Type guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi StorageClass guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Structure guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Typedef guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Special guifg=#4EB2A6 guibg=NONE gui=NONE ctermfg=12 ctermbg=NONE cterm=NONE
  hi SpecialChar guifg=#4EB2A6 guibg=NONE gui=NONE ctermfg=12 ctermbg=NONE cterm=NONE
  hi Delimiter guifg=#CACACA guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi Tag guifg=#69A7D4 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi Underlined guifg=#69A7D4 guibg=NONE gui=underline ctermfg=4 ctermbg=NONE cterm=underline
  hi Error guifg=#EA8180 guibg=NONE gui=bold ctermfg=1 ctermbg=NONE cterm=bold
  hi Todo guifg=#E0BB6E guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi DiagnosticError guifg=#EA8180 guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi DiagnosticWarn guifg=#E0BB6E guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi DiagnosticInfo guifg=#69A7D4 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi DiagnosticHint guifg=#79CAB5 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi DiagnosticOk guifg=#9CC47D guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
else
  hi Normal guifg=#393632 guibg=#F5F2ED gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi NormalFloat guifg=#393632 guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi FloatBorder guifg=#706D67 guibg=#E8E5DF gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi Cursor guifg=#F5F2ED guibg=#994515 gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi CursorLine guifg=NONE guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi CursorColumn guifg=NONE guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi ColorColumn guifg=NONE guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi LineNr guifg=#706D67 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi CursorLineNr guifg=#865E00 guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi SignColumn guifg=#706D67 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi FoldColumn guifg=#706D67 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Folded guifg=#706D67 guibg=#E8E5DF gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi VertSplit guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi WinSeparator guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi StatusLine guifg=#393632 guibg=#E8E5DF gui=bold ctermfg=NONE ctermbg=0 cterm=bold
  hi StatusLineNC guifg=#706D67 guibg=#E8E5DF gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLine guifg=#706D67 guibg=#E8E5DF gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLineFill guifg=#706D67 guibg=#E8E5DF gui=NONE ctermfg=8 ctermbg=0 cterm=NONE
  hi TabLineSel guifg=#865E00 guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi Visual guifg=NONE guibg=#CFCAC3 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi Search guifg=#F5F2ED guibg=#865E00 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi IncSearch guifg=#F5F2ED guibg=#994515 gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi CurSearch guifg=#F5F2ED guibg=#994515 gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
  hi MatchParen guifg=#994515 guibg=#CFCAC3 gui=bold ctermfg=0 ctermbg=3 cterm=bold
  hi Pmenu guifg=#393632 guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi PmenuSel guifg=#F5F2ED guibg=#865E00 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi PmenuSbar guifg=NONE guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi PmenuThumb guifg=NONE guibg=#706D67 gui=NONE ctermfg=NONE ctermbg=8 cterm=NONE
  hi NonText guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi SpecialKey guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Whitespace guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi EndOfBuffer guifg=#D5D1CB guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi Directory guifg=#196A98 guibg=NONE gui=bold ctermfg=4 ctermbg=NONE cterm=bold
  hi Title guifg=#865E00 guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi Question guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi MoreMsg guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi ModeMsg guifg=#393632 guibg=NONE gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
  hi ErrorMsg guifg=#96232E guibg=NONE gui=bold ctermfg=1 ctermbg=NONE cterm=bold
  hi WarningMsg guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi WildMenu guifg=#F5F2ED guibg=#865E00 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi QuickFixLine guifg=NONE guibg=#CFCAC3 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
  hi Conceal guifg=#706D67 guibg=NONE gui=NONE ctermfg=8 ctermbg=NONE cterm=NONE
  hi DiffAdd guifg=NONE guibg=#DAE9D7 gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi DiffChange guifg=NONE guibg=#E8E5DF gui=NONE ctermfg=NONE ctermbg=0 cterm=NONE
  hi DiffDelete guifg=#96232E guibg=#F4DBD9 gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi DiffText guifg=NONE guibg=#BED7B8 gui=bold ctermfg=0 ctermbg=3 cterm=bold
  hi Added guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Changed guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Removed guifg=#96232E guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi diffAdded guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi diffRemoved guifg=#96232E guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi SpellBad guifg=#96232E guibg=NONE gui=underline ctermfg=1 ctermbg=NONE cterm=underline
  hi SpellCap guifg=#865E00 guibg=NONE gui=underline ctermfg=3 ctermbg=NONE cterm=underline
  hi SpellRare guifg=#267760 guibg=NONE gui=underline ctermfg=6 ctermbg=NONE cterm=underline
  hi SpellLocal guifg=#267760 guibg=NONE gui=underline ctermfg=6 ctermbg=NONE cterm=underline
  hi Comment guifg=#706D67 guibg=NONE gui=italic ctermfg=8 ctermbg=NONE cterm=NONE
  hi String guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Character guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
  hi Number guifg=#994515 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Float guifg=#994515 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Boolean guifg=#994515 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Constant guifg=#994515 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
  hi Identifier guifg=#393632 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi Function guifg=#196A98 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi Statement guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Conditional guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Repeat guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Label guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Keyword guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Exception guifg=#96232E guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi Operator guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi PreProc guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Include guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Define guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Macro guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Type guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi StorageClass guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi Structure guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Typedef guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi Special guifg=#146866 guibg=NONE gui=NONE ctermfg=12 ctermbg=NONE cterm=NONE
  hi SpecialChar guifg=#146866 guibg=NONE gui=NONE ctermfg=12 ctermbg=NONE cterm=NONE
  hi Delimiter guifg=#393632 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
  hi Tag guifg=#196A98 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi Underlined guifg=#196A98 guibg=NONE gui=underline ctermfg=4 ctermbg=NONE cterm=underline
  hi Error guifg=#96232E guibg=NONE gui=bold ctermfg=1 ctermbg=NONE cterm=bold
  hi Todo guifg=#865E00 guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
  hi DiagnosticError guifg=#96232E guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
  hi DiagnosticWarn guifg=#865E00 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
  hi DiagnosticInfo guifg=#196A98 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
  hi DiagnosticHint guifg=#267760 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
  hi DiagnosticOk guifg=#446D18 guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
endif

" 内置终端也用同一套颜色
if has('terminal') && !has('nvim')
  if &background ==# 'dark'
    let g:terminal_ansi_colors = ['#2F2F2F', '#EA8180', '#9CC47D', '#E0BB6E', '#69A7D4', '#F3A27B', '#79CAB5', '#CACACA', '#9D9D9D', '#F39392', '#ADD191', '#ECCA86', '#4EB2A6', '#FDB390', '#90D2BA', '#DDDDDD']
  else
    let g:terminal_ansi_colors = ['#F1EEE9', '#96232E', '#446D18', '#865E00', '#196A98', '#994515', '#267760', '#393632', '#706D67', '#801C25', '#3A5D13', '#745100', '#146866', '#843B10', '#206752', '#25221F']
  endif
endif
if has('nvim')
  if &background ==# 'dark'
    let g:terminal_color_0 = '#2F2F2F'
    let g:terminal_color_1 = '#EA8180'
    let g:terminal_color_2 = '#9CC47D'
    let g:terminal_color_3 = '#E0BB6E'
    let g:terminal_color_4 = '#69A7D4'
    let g:terminal_color_5 = '#F3A27B'
    let g:terminal_color_6 = '#79CAB5'
    let g:terminal_color_7 = '#CACACA'
    let g:terminal_color_8 = '#9D9D9D'
    let g:terminal_color_9 = '#F39392'
    let g:terminal_color_10 = '#ADD191'
    let g:terminal_color_11 = '#ECCA86'
    let g:terminal_color_12 = '#4EB2A6'
    let g:terminal_color_13 = '#FDB390'
    let g:terminal_color_14 = '#90D2BA'
    let g:terminal_color_15 = '#DDDDDD'
  else
    let g:terminal_color_0 = '#F1EEE9'
    let g:terminal_color_1 = '#96232E'
    let g:terminal_color_2 = '#446D18'
    let g:terminal_color_3 = '#865E00'
    let g:terminal_color_4 = '#196A98'
    let g:terminal_color_5 = '#994515'
    let g:terminal_color_6 = '#267760'
    let g:terminal_color_7 = '#393632'
    let g:terminal_color_8 = '#706D67'
    let g:terminal_color_9 = '#801C25'
    let g:terminal_color_10 = '#3A5D13'
    let g:terminal_color_11 = '#745100'
    let g:terminal_color_12 = '#146866'
    let g:terminal_color_13 = '#843B10'
    let g:terminal_color_14 = '#206752'
    let g:terminal_color_15 = '#25221F'
  endif
endif
