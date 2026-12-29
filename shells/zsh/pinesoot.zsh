# Pinesoot 松烟 · generated from palette.json, do not edit by hand
# 用法：在 ~/.zshrc 末尾加载本文件，或作为 oh-my-zsh / zinit / antidote 插件使用
# shellcheck disable=all

# ls、tree、eza 和 zsh 补全菜单：去掉柔和配色下看不清的色块
# 必须先删旧条目再添加：重复时 ls 用最后一条，zsh 用第一条
if [ -z "${LS_COLORS:-}" ] && command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
if command -v sed >/dev/null 2>&1; then
  LS_COLORS="$(printf '%s' "${LS_COLORS:-}" | sed -E 's/(^|:)(ow|tw|st|su|sg|or|mi)=[^:]*//g; s/^:+//; s/:+$//')"
  export LS_COLORS="${LS_COLORS:+${LS_COLORS}:}ow=01;34:tw=01;34;04:st=01;34;04:su=01;31:sg=01;33:or=01;31:mi=01;31"
fi

# 你已有的 bat、fzf 颜色设置优先，包括写在它们配置文件里的
if [ -z "${BAT_THEME:-}" ] && ! grep -qs -e '^[[:space:]]*--theme' "${BAT_CONFIG_PATH:-${XDG_CONFIG_HOME:-$HOME/.config}/bat/config}"; then
  export BAT_THEME=ansi
fi
case "${FZF_DEFAULT_OPTS:-}$(cat "${FZF_DEFAULT_OPTS_FILE:-/dev/null}" 2>/dev/null)" in
  *--color*) ;;
  *) export FZF_DEFAULT_OPTS="--color=16,fg:-1,bg:-1,fg+:-1:bold,bg+:0,hl:3,hl+:3,pointer:1,marker:2,prompt:4,info:8,border:8,header:6,gutter:-1${FZF_DEFAULT_OPTS:+ ${FZF_DEFAULT_OPTS}}" ;;
esac

# 补全菜单跟随 LS_COLORS，选中项用黄底深字
# 第二条更具体：oh-my-zsh 会在加载插件之后重设第一条
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" 'ma=30;43'
zstyle ':completion:*:default' list-colors "${(s.:.)LS_COLORS}" 'ma=30;43'

# 语法高亮插件默认用黑色写注释，深色背景下看不见
typeset -gA ZSH_HIGHLIGHT_STYLES FAST_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
FAST_HIGHLIGHT_STYLES[comment]='fg=8'
: ${ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE:=fg=8}
