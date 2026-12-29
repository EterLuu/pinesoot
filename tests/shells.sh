#!/usr/bin/env bash
# 在真实的 shell 里加载主题。没装的 shell 会跳过
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf -- "${TMP:?}"' EXIT
fail() { echo "✗ $1" >&2; exit 1; }
ok() { echo "✓ $1"; }

check_env() { # check_env <名称> <输出>：输出三行 ow 条数、fzf --color 段数、BAT_THEME
  [ "$2" = "1 1 ansi" ] || fail "$1：期望 '1 1 ansi'，得到 '$2'"
  ok "$1：重复加载后环境变量仍正确"
}

# shellcheck disable=SC2016
PROBE='printf "%s %s %s" "$(printf %s "$LS_COLORS" | tr : "\n" | grep -c "^ow=")" "$(printf %s "$FZF_DEFAULT_OPTS" | grep -o -e --color | grep -c .)" "$BAT_THEME"'

run() { env -i HOME="$TMP" PATH="$PATH" TERM=xterm-256color "$@"; }

check_env bash "$(run bash -c ". shells/bash/pinesoot.bash; . shells/bash/pinesoot.bash; $PROBE")"

if command -v zsh >/dev/null; then
  check_env zsh "$(run zsh -fc ". ./pinesoot.plugin.zsh; . ./pinesoot.plugin.zsh; $PROBE")"
  [ "$(run zsh -fc '. ./pinesoot.plugin.zsh; print -n $ZSH_HIGHLIGHT_STYLES[comment]')" = "fg=8" ] || fail "zsh 注释颜色"
  run zsh -n shells/oh-my-zsh/pinesoot.zsh-theme || fail "oh-my-zsh 主题语法"
  ok "zsh：插件与 oh-my-zsh 主题"
else echo "- 跳过 zsh"; fi

if command -v fish >/dev/null; then
  check_env fish "$(run fish -N -i -c "source shells/fish/pinesoot.fish; source shells/fish/pinesoot.fish; $PROBE" 2>/dev/null)"
else echo "- 跳过 fish"; fi
