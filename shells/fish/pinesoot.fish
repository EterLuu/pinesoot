# Pinesoot 松烟 · generated from palette.json, do not edit by hand
# 用法：在 ~/.config/fish/config.fish 里 source 本文件，再加一行 fish_config theme choose Pinesoot

status is-interactive; or exit

if not set -q LS_COLORS; and type -q dircolors
    set -l parsed (dircolors -b | string match -r "^LS_COLORS='(.*)';")
    set -q parsed[2]; and set -gx LS_COLORS $parsed[2]
end
set -l kept (string split : -- "$LS_COLORS" | string match -rv '^(ow|tw|st|su|sg|or|mi)=|^$')
set -gx LS_COLORS (string join : -- $kept 'ow=01;34:tw=01;34;04:st=01;34;04:su=01;31:sg=01;33:or=01;31:mi=01;31')

# 你已有的 bat、fzf 颜色设置优先，包括写在它们配置文件里的
set -l config_home (set -q XDG_CONFIG_HOME; and echo $XDG_CONFIG_HOME; or echo ~/.config)
set -l bat_config (set -q BAT_CONFIG_PATH; and echo $BAT_CONFIG_PATH; or echo $config_home/bat/config)
set -q BAT_THEME; or grep -qs -e '^[[:space:]]*--theme' $bat_config; or set -gx BAT_THEME ansi

string match -q -- '*--color*' "$FZF_DEFAULT_OPTS"
or begin; set -q FZF_DEFAULT_OPTS_FILE; and grep -qs -e --color $FZF_DEFAULT_OPTS_FILE; end
or set -gx FZF_DEFAULT_OPTS (string trim -- "--color=16,fg:-1,bg:-1,fg+:-1:bold,bg+:0,hl:3,hl+:3,pointer:1,marker:2,prompt:4,info:8,border:8,header:6,gutter:-1 $FZF_DEFAULT_OPTS")
