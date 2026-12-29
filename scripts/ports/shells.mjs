// Shell：只引用终端的 16 色编号，不写死色值，换深浅版本时自动跟随
import { NOTE, bare, flavors } from '../lib.mjs';

const LS = 'ow=01;34:tw=01;34;04:st=01;34;04:su=01;31:sg=01;33:or=01;31:mi=01;31';
const FZF = '--color=16,fg:-1,bg:-1,fg+:-1:bold,bg+:0,hl:3,hl+:3,pointer:1,marker:2,prompt:4,info:8,border:8,header:6,gutter:-1';

// bash 和 zsh 共用
const posix = `# ls、tree、eza 和 zsh 补全菜单：去掉柔和配色下看不清的色块
# 必须先删旧条目再添加：重复时 ls 用最后一条，zsh 用第一条
if [ -z "\${LS_COLORS:-}" ] && command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
if command -v sed >/dev/null 2>&1; then
  LS_COLORS="$(printf '%s' "\${LS_COLORS:-}" | sed -E 's/(^|:)(ow|tw|st|su|sg|or|mi)=[^:]*//g; s/^:+//; s/:+$//')"
  export LS_COLORS="\${LS_COLORS:+\${LS_COLORS}:}${LS}"
fi

# 你已有的 bat、fzf 颜色设置优先，包括写在它们配置文件里的
if [ -z "\${BAT_THEME:-}" ] && ! grep -qs -e '^[[:space:]]*--theme' "\${BAT_CONFIG_PATH:-\${XDG_CONFIG_HOME:-$HOME/.config}/bat/config}"; then
  export BAT_THEME=ansi
fi
case "\${FZF_DEFAULT_OPTS:-}$(cat "\${FZF_DEFAULT_OPTS_FILE:-/dev/null}" 2>/dev/null)" in
  *--color*) ;;
  *) export FZF_DEFAULT_OPTS="${FZF}\${FZF_DEFAULT_OPTS:+ \${FZF_DEFAULT_OPTS}}" ;;
esac
`;

const bash = `# ${NOTE}
# 用法：在 ~/.bashrc 末尾加载本文件
# shellcheck shell=bash

${posix}`;

const zsh = `# ${NOTE}
# 用法：在 ~/.zshrc 末尾加载本文件，或作为 oh-my-zsh / zinit / antidote 插件使用
# shellcheck disable=all

${posix}
# 补全菜单跟随 LS_COLORS，选中项用黄底深字
# 第二条更具体：oh-my-zsh 会在加载插件之后重设第一条
zstyle ':completion:*' list-colors "\${(s.:.)LS_COLORS}" 'ma=30;43'
zstyle ':completion:*:default' list-colors "\${(s.:.)LS_COLORS}" 'ma=30;43'

# 语法高亮插件默认用黑色写注释，深色背景下看不见
typeset -gA ZSH_HIGHLIGHT_STYLES FAST_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
FAST_HIGHLIGHT_STYLES[comment]='fg=8'
: \${ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE:=fg=8}
`;

const omz = `# ${NOTE}
# oh-my-zsh 提示符：路径、git 分支，出错时箭头变红
# 用法：放进 $ZSH_CUSTOM/themes/，然后设置 ZSH_THEME="pinesoot"

_pinesoot_context() {
  [[ -n "$SSH_CONNECTION" || "$EUID" -eq 0 ]] && print -n '%(!.%F{red}.%F{8})%n@%m%f '
}
_pinesoot_venv() {
  [[ -n "$VIRTUAL_ENV" ]] && print -n "%F{8}(\${VIRTUAL_ENV:t})%f "
}

PROMPT='$(_pinesoot_context)$(_pinesoot_venv)%F{cyan}%~%f$(git_prompt_info)
%(?.%F{green}.%F{red})❯%f '

ZSH_THEME_GIT_PROMPT_PREFIX=' %F{magenta}'
ZSH_THEME_GIT_PROMPT_SUFFIX='%f'
ZSH_THEME_GIT_PROMPT_DIRTY=' %F{yellow}●'
ZSH_THEME_GIT_PROMPT_CLEAN=''
VIRTUAL_ENV_DISABLE_PROMPT=1
`;

const fishTheme = `# name: 'Pinesoot'
# preferred_background: ${bare(flavors[0].bg)}

fish_color_normal normal
fish_color_command green
fish_color_keyword yellow
fish_color_quote yellow
fish_color_redirection blue
fish_color_end blue
fish_color_error red --bold
fish_color_param normal
fish_color_option cyan
fish_color_comment brblack
fish_color_operator cyan
fish_color_escape cyan
fish_color_autosuggestion brblack
fish_color_valid_path --underline
fish_color_selection black --background=yellow
fish_color_search_match black --background=yellow
fish_color_history_current --bold
fish_color_cancel brblack
fish_color_cwd cyan
fish_color_cwd_root red
fish_color_user green
fish_color_host blue
fish_color_host_remote magenta
fish_color_status red
fish_pager_color_completion normal
fish_pager_color_description brblack
fish_pager_color_prefix yellow --bold
fish_pager_color_progress brblack
fish_pager_color_selected_background --background=yellow
fish_pager_color_selected_completion black
fish_pager_color_selected_description black
fish_pager_color_selected_prefix black --bold
`;

const fishConf = `# ${NOTE}
# 用法：在 ~/.config/fish/config.fish 里 source 本文件，再加一行 fish_config theme choose Pinesoot

status is-interactive; or exit

if not set -q LS_COLORS; and type -q dircolors
    set -l parsed (dircolors -b | string match -r "^LS_COLORS='(.*)';")
    set -q parsed[2]; and set -gx LS_COLORS $parsed[2]
end
set -l kept (string split : -- "$LS_COLORS" | string match -rv '^(ow|tw|st|su|sg|or|mi)=|^$')
set -gx LS_COLORS (string join : -- $kept '${LS}')

# 你已有的 bat、fzf 颜色设置优先，包括写在它们配置文件里的
set -l config_home (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo ~/.config)
set -l bat_config (set -q BAT_CONFIG_PATH; and echo $BAT_CONFIG_PATH; or echo $config_home/bat/config)
set -q BAT_THEME; or grep -qs -e '^[[:space:]]*--theme' $bat_config; or set -gx BAT_THEME ansi

string match -q -- '*--color*' "$FZF_DEFAULT_OPTS"
or begin; set -q FZF_DEFAULT_OPTS_FILE; and grep -qs -e --color $FZF_DEFAULT_OPTS_FILE; end
or set -gx FZF_DEFAULT_OPTS (string trim -- "${FZF} $FZF_DEFAULT_OPTS")
`;

// 开头的 BOM 让 Windows PowerShell 5.1 按 UTF-8 读取中文注释
const powershell = `\uFEFF# ${NOTE}
# 用法：在 $PROFILE 里加一行  . "$HOME/.config/pinesoot/Pinesoot.ps1"

$esc = [char]27
if (Get-Module -ListAvailable PSReadLine) {
    $colors = @{
        Command   = "$esc[32m"
        Keyword   = "$esc[33m"
        String    = "$esc[33m"
        Parameter = "$esc[36m"
        Operator  = "$esc[36m"
        Variable  = "$esc[34m"
        Number    = "$esc[35m"
        Type      = "$esc[34m"
        Member    = "$esc[39m"
        Comment   = "$esc[90m"
        Error     = "$esc[31m"
        Emphasis  = "$esc[33m"
        Selection = "$esc[30;43m"
        Default   = "$esc[39m"
        ContinuationPrompt = "$esc[90m"
    }
    # 预测文本的颜色只有新版 PSReadLine 支持
    if ((Get-Module -ListAvailable PSReadLine | Sort-Object Version -Descending | Select-Object -First 1).Version -ge [version]'2.2.0') {
        $colors.InlinePrediction = "$esc[90m"
        $colors.ListPrediction = "$esc[33m"
        $colors.ListPredictionSelected = "$esc[30;43m"
    }
    Set-PSReadLineOption -Colors $colors
}

if ($PSStyle -and $PSStyle.FileInfo) {
    $PSStyle.FileInfo.Directory = "$esc[34;1m"
    $PSStyle.FileInfo.SymbolicLink = "$esc[36;1m"
    $PSStyle.FileInfo.Executable = "$esc[32;1m"
    $PSStyle.Formatting.TableHeader = "$esc[33;1m"
    $PSStyle.Formatting.FormatAccent = "$esc[33m"
    $PSStyle.Formatting.Error = "$esc[31m"
    $PSStyle.Formatting.Warning = "$esc[33m"
}

# 你已有的 bat 颜色设置优先
$batConfig = if ($env:BAT_CONFIG_PATH) { $env:BAT_CONFIG_PATH } elseif ($env:APPDATA) { Join-Path $env:APPDATA 'bat/config' } else { Join-Path $HOME '.config/bat/config' }
if (-not $env:BAT_THEME -and -not ((Test-Path -LiteralPath $batConfig) -and (Select-String -LiteralPath $batConfig -Pattern '^\\s*--theme' -Quiet))) {
    $env:BAT_THEME = 'ansi'
}
if ($env:FZF_DEFAULT_OPTS -notlike '*--color*') {
    $env:FZF_DEFAULT_OPTS = "${FZF} $env:FZF_DEFAULT_OPTS".Trim()
}
`;

const nu = `# ${NOTE}
# 用法：在 config.nu 里加一行  source ~/.config/pinesoot/pinesoot.nu

$env.config.color_config = {
    separator: dark_gray
    leading_trailing_space_bg: { attr: n }
    header: yellow_bold
    empty: blue
    bool: cyan
    int: magenta
    float: magenta
    filesize: cyan
    duration: cyan
    datetime: blue
    range: default
    string: default
    nothing: dark_gray
    binary: magenta
    cell-path: default
    row_index: dark_gray
    record: default
    list: default
    closure: green
    hints: dark_gray
    search_result: { fg: black bg: yellow }
    shape_block: blue
    shape_bool: cyan
    shape_closure: green
    shape_custom: green
    shape_datetime: blue
    shape_directory: cyan
    shape_external: green
    shape_externalarg: default
    shape_external_resolved: green
    shape_filepath: cyan
    shape_flag: cyan
    shape_float: magenta
    shape_garbage: red_bold
    shape_globpattern: cyan
    shape_int: magenta
    shape_internalcall: green
    shape_keyword: yellow
    shape_list: blue
    shape_literal: blue
    shape_match_pattern: green
    shape_nothing: dark_gray
    shape_operator: cyan
    shape_pipe: blue
    shape_range: magenta
    shape_record: blue
    shape_redirection: blue
    shape_signature: green
    shape_string: yellow
    shape_string_interpolation: yellow
    shape_table: blue
    shape_variable: blue
    shape_vardecl: blue
}

# 没设 LS_COLORS 时，nushell 的 ls 会用自带的高饱和颜色
$env.LS_COLORS = (
    if ($env.LS_COLORS? | is-not-empty) {
        $env.LS_COLORS
    } else if (which dircolors | is-not-empty) {
        ^dircolors -b | lines | first | parse -r "LS_COLORS='(?<v>.*)';" | get v.0
    } else {
        'di=01;34:ln=01;36:ex=01;32:pi=33:so=01;35:bd=33;01:cd=33;01:*.zip=01;31:*.tar=01;31:*.gz=01;31:*.png=01;35:*.jpg=01;35'
    }
    | split row ':'
    | where { |it| ($it | is-not-empty) and not ($it =~ '^(ow|tw|st|su|sg|or|mi)=') }
    | append '${LS}'
    | str join ':'
)

# 你已有的 bat 颜色设置优先
let bat_config = ($env.BAT_CONFIG_PATH? | default ($env.XDG_CONFIG_HOME? | default '~/.config' | path join 'bat' 'config') | path expand)
if ($env.BAT_THEME? | is-empty) and not (($bat_config | path exists) and (open --raw $bat_config | str contains '--theme')) {
    $env.BAT_THEME = 'ansi'
}
`;

const starship = `# ${NOTE}
# 用法：复制到 ~/.config/starship.toml，或把需要的段落合并进去
"$schema" = 'https://starship.rs/config-schema.json'

format = """$username$hostname$directory$git_branch$git_status$all$character"""

[character]
success_symbol = "[❯](green)"
error_symbol = "[❯](red)"
vimcmd_symbol = "[❮](cyan)"

[directory]
style = "cyan"
truncation_length = 4

[git_branch]
symbol = ""
format = "[$symbol$branch]($style) "
style = "purple"

[git_status]
style = "yellow"

[username]
style_user = "bright-black"
style_root = "red"
format = "[$user]($style) "

[hostname]
style = "bright-black"
format = "[$hostname]($style) "

[cmd_duration]
style = "yellow"
format = "[$duration]($style) "

[container]
style = "bright-black"

[python]
style = "bright-black"

[nodejs]
style = "bright-black"

[rust]
style = "bright-black"

[golang]
style = "bright-black"

[package]
style = "bright-black"
`;

export default {
  'shells/bash/pinesoot.bash': bash,
  'shells/zsh/pinesoot.zsh': zsh,
  'shells/oh-my-zsh/pinesoot.zsh-theme': omz,
  'shells/fish/themes/Pinesoot.theme': fishTheme,
  'shells/fish/pinesoot.fish': fishConf,
  'shells/powershell/Pinesoot.ps1': powershell,
  'shells/nushell/pinesoot.nu': nu,
  'shells/starship/pinesoot.toml': starship,
};
