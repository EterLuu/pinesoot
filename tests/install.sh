#!/usr/bin/env bash
# 安装脚本测试：装完再卸载，用户目录必须和原来一模一样（内容、权限、符号链接、目录）
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf -- "${TMP:?}"' EXIT
has_line() { case "$1" in *"$2"*) return 0 ;; esac; return 1; }
fail() { echo "✗ $1" >&2; exit 1; }
ok() { echo "✓ $1"; }

H=""
SHIM="" # 放假命令的目录，用来模拟失败
run() { env -i HOME="$H" PATH="${SHIM:+$SHIM:}$PATH" TERM=dumb "$BASH" ./install.sh "$@" </dev/null; }
shim() { # shim <命令> <参数里出现这段文字时失败>
  SHIM="$TMP/shim-$1"
  mkdir -p "$SHIM"
  printf '#!/bin/sh\ncase "$*" in *"%s"*) head -c 10 /dev/zero; exit 1 ;; esac\nexec "%s" "$@"\n' "$2" "$(command -v "$1")" >"$SHIM/$1"
  chmod +x "$SHIM/$1"
}

# macOS 没设 XDG_CONFIG_HOME 时，nushell 的配置在另一个位置
NU_CONFIG=".config/nushell/config.nu"
if [ "$(uname -s)" = Darwin ]; then NU_CONFIG="Library/Application Support/nushell/config.nu"; fi

mode_of() { find "$1" -prune -printf '%m' 2>/dev/null || stat -f %Lp "$1"; }

# 列出目录下每一项的类型、权限、链接目标和内容哈希
snap() {
  (cd "$H" && find . | LC_ALL=C sort | while IFS= read -r p; do
    if [ -L "$p" ]; then echo "L $p -> $(readlink "$p")"
    elif [ -d "$p" ]; then echo "D $p"
    else echo "F $p $(mode_of "$p") $(cksum <"$p")"; fi
  done)
}
same() { # same <名称> <之前> <之后>
  if [ "$2" != "$3" ]; then
    diff <(printf '%s\n' "$2") <(printf '%s\n' "$3") >&2 || true
    fail "$1"
  fi
  ok "$1"
}

# 造一个情况复杂的用户目录，路径里带空格
fresh() {
  H="$TMP/$1 home"
  mkdir -p "$H/.config/fish/themes" "$H/dotfiles" "$H/.config/kitty"
  printf 'export A=1\nalias ll="ls -l"' >"$H/.zshrc"                 # 末尾没有换行
  printf '# bash\n\n\n' >"$H/dotfiles/bashrc"                        # 末尾多个空行
  ln -s dotfiles/bashrc "$H/.bashrc"                                 # 配置是符号链接
  printf '[user]\n\tname = me\n' >"$H/.gitconfig"; chmod 600 "$H/.gitconfig" # 权限特殊
  printf 'my own theme\n' >"$H/.config/fish/themes/Pinesoot.theme"   # 同名文件，内容不同
  printf 'x\n' >"$H/dotfiles/ink.conf"
  mkdir -p "$H/.config/kitty/themes"
  ln -s ../../../dotfiles/ink.conf "$H/.config/kitty/themes/pinesoot-ink.conf" # 同名文件是符号链接
}

fresh dry; before="$(snap)"
run --all --enable --dry-run >/dev/null
same "预览不写任何文件" "$before" "$(snap)"

fresh copy; before="$(snap)"
run --all >/dev/null
[ "$(snap)" != "$before" ] || fail "没有安装任何文件"
grep -q pinesoot "$H/.zshrc" && fail "没选启用却改了 .zshrc"
run --uninstall >/dev/null
same "只装文件 → 卸载：完全还原" "$before" "$(snap)"

fresh full; before="$(snap)"
run --all --enable >/dev/null
for f in .zshrc .bashrc .gitconfig .tmux.conf .vimrc .config/kitty/kitty.conf .config/ghostty/config .config/nvim/init.lua .config/fish/config.fish "$NU_CONFIG"; do
  [ "$(grep -c '>>> pinesoot >>>' "$H/$f")" -eq 1 ] || fail "$f 没有启用"
done
[ -L "$H/.bashrc" ] || fail ".bashrc 的符号链接被替换了"
[ "$(mode_of "$H/.gitconfig")" = 600 ] || fail ".gitconfig 权限变了"
grep -q 'my own theme' "$H/.config/fish/themes/Pinesoot.theme" && fail "主题没有写入"
once="$(snap)"
run --all --enable >/dev/null
same "重复安装：没有任何变化" "$once" "$(snap)"
run --uninstall --dry-run >/dev/null
same "预览卸载：没有任何变化" "$once" "$(snap)"
run --uninstall >/dev/null
same "安装并启用 → 卸载：完全还原" "$before" "$(snap)"

fresh paper
run zsh vim kitty --enable >/dev/null
run zsh vim kitty --enable --paper >/dev/null
grep -q 'background=light' "$H/.vimrc" || fail "没有换成浅色"
[ "$(grep -c 'pinesoot-.*\.conf' "$H/.config/kitty/kitty.conf")" -eq 1 ] || fail "深浅切换后内容重复"
run --uninstall >/dev/null
ok "切换深浅版：替换原来的内容，不重复"

fresh edit
run zsh fish --enable >/dev/null
printf 'export B=2\n' >>"$H/.zshrc"
echo '# mine' >>"$H/.config/pinesoot/pinesoot.fish"
has_line "$(run --status)" "你改过" || fail "--status 没发现改动"
run zsh fish >/dev/null
[ "$(grep -rl '# mine' "$H/.local/state/pinesoot/backups" | wc -l | tr -d ' ')" -eq 1 ] || fail "更新时没有备份改过的文件"
echo '# again' >>"$H/.config/pinesoot/pinesoot.fish"
run --uninstall >/dev/null
[ "$(cat "$H/.zshrc")" = "$(printf 'export A=1\nalias ll="ls -l"\nexport B=2')" ] || fail "安装后新加的配置丢了"
grep -rq '# again' "$H/.local/state/pinesoot/backups" || fail "卸载时没有备份改过的文件"
[ "$(cat "$H/.config/fish/themes/Pinesoot.theme")" = "my own theme" ] || fail "原主题没有还原"
ok "你改过的内容：更新和卸载都不会丢"

fresh part
run zsh tmux --enable >/dev/null
run --uninstall tmux >/dev/null
[ ! -e "$H/.tmux.conf" ] || fail "tmux 没有卸载"
grep -q pinesoot "$H/.zshrc" || fail "误卸载了 zsh"
has_line "$(run --status)" "pinesoot.zsh  [正常]" || fail "zsh 状态不对"
run --uninstall >/dev/null
ok "单独卸载一项：不影响其他"

fresh manual
printf '\nsource ~/pinesoot.zsh\n' >>"$H/.zshrc"; keep="$(cksum <"$H/.zshrc")"
run zsh --enable >/dev/null
[ "$(cksum <"$H/.zshrc")" = "$keep" ] || fail "重复启用了手动配置"
printf '# >>> pinesoot >>>\nbroken\n' >"$H/.tmux.conf"; keep="$(cksum <"$H/.tmux.conf")"
run tmux --enable >/dev/null
[ "$(cksum <"$H/.tmux.conf")" = "$keep" ] || fail "改动了标记不完整的文件"
ok "手动配置过或标记损坏的文件：不碰"

fresh none; before="$(snap)"
has_line "$(run --uninstall)" "不需要卸载" || fail "提示不对"
if run no-such-thing 2>/dev/null; then fail "未知目标应报错"; fi
same "没装过就卸载、写错目标：不留痕迹" "$before" "$(snap)"

# ---------- 以下每条对应一个复检发现的问题 ----------

fresh nobackup
run kitty zsh --enable >/dev/null
echo '# MY EDIT' >>"$H/.config/kitty/themes/pinesoot-paper.conf"
shim cp /backups/
if run --uninstall >/dev/null 2>&1; then fail "备份失败时应返回错误"; fi
SHIM=""
grep -q 'MY EDIT' "$H/.config/kitty/themes/pinesoot-paper.conf" || fail "备份失败却删除了改过的文件"
run --uninstall >/dev/null
grep -rq 'MY EDIT' "$H/.local/state/pinesoot/backups" || fail "重试后没有存进备份"
ok "备份失败：不删除改过的文件，可以重试"

fresh nospace
run zsh --enable >/dev/null
echo 'export ADDED_LATER=1' >>"$H/.zshrc"; keep="$(cksum <"$H/.zshrc")"
shim cat block.tmp
if run --uninstall >/dev/null 2>&1; then fail "写入失败时应返回错误"; fi
SHIM=""
[ "$(cksum <"$H/.zshrc")" = "$keep" ] || fail "写入失败时破坏了 .zshrc"
run --uninstall >/dev/null
grep -q ADDED_LATER "$H/.zshrc" || fail "重试后丢了内容"
grep -q pinesoot "$H/.zshrc" && fail "重试后没有去掉标记"
ok "写入失败（如磁盘满）：配置文件完好，可以重试"

if [ "$(id -u)" -ne 0 ]; then
  fresh readonly
  run zsh --enable >/dev/null
  chmod 444 "$H/.zshrc"
  if run --uninstall >/dev/null 2>&1; then fail "只读配置应返回错误"; fi
  has_line "$(run --status)" "已启用" || fail "只读配置：记录丢了"
  chmod 644 "$H/.zshrc"
  run --uninstall >/dev/null
  grep -q pinesoot "$H/.zshrc" && fail "恢复权限后仍卸不掉"
  ok "只读配置：保留记录，可以重试"
fi

fresh inside
run zsh --enable >/dev/null
awk '{print} />>> pinesoot >>>/ {print "export INSIDE=1"}' "$H/.zshrc" >"$H/new"; cat "$H/new" >"$H/.zshrc"; rm "$H/new"
run --uninstall >/dev/null
grep -rq INSIDE "$H/.local/state/pinesoot/backups" || fail "标记里的改动没有备份"
ok "写在标记里的内容：卸载前先备份"

fresh unpaired
run zsh --enable >/dev/null
printf '# >>> pinesoot >>>\nsource old\nexport KEEP=1\n' >>"$H/.zshrc"; keep="$(cksum <"$H/.zshrc")"
if run --uninstall >/dev/null 2>&1; then fail "标记不成对应返回错误"; fi
run zsh --enable --paper >/dev/null
[ "$(cksum <"$H/.zshrc")" = "$keep" ] || fail "标记不成对时改动了文件"
ok "标记不成对：不动文件"

fresh dangling; ln -s nowhere/tmux.conf "$H/.tmux.conf"; ln -s ../.vim "$H/.config/nvim"; mkdir "$H/.vim"; before="$(snap)"
run tmux vim neovim --enable >/dev/null
run --uninstall >/dev/null
same "失效的链接、两个路径指向同一目录：完全还原" "$before" "$(snap)"

fresh noinput; before="$(snap)"
run bat >/dev/null
same "bat、fzf：只提示，不会装别的" "$before" "$(snap)"

fresh again
run vim kitty --enable --paper >/dev/null
has_line "$(run vim kitty)" "还没有启用" && fail "已启用却说没有启用"
grep -q 'background=light' "$H/.vimrc" || fail "更新时换回了深色"
grep -q 'defaults.vim' "$H/.vimrc" || fail "新建的 vimrc 丢了 Vim 默认设置"
ok "再次运行：认得已启用的，沿用上次的深浅"

fresh fish
run fish >/dev/null
[ -z "$(find "$H/.config/fish" -path '*conf.d*' -type f)" ] || fail "没启用却放进了 conf.d"
ok "fish：不启用就不生效"

fresh lost; before="$(snap)"
run zsh tmux --enable >/dev/null
mv "$H/.local/state/pinesoot" "$TMP/lost-state"
run --uninstall zsh >/dev/null
grep -q pinesoot "$H/.zshrc" && fail "没有记录时卸不掉标记"
run zsh tmux --enable >/dev/null
run --uninstall >/dev/null
[ -d "$H/.local" ] && find "$H/.local" -depth -type d -exec rmdir {} \;
# 没有记录就分不清是谁放的，所以主题文件会保留，配置文件必须还原
rm -f -- "$H/.config/pinesoot/pinesoot.zsh" "$H/.config/pinesoot/tmux.conf"; rmdir "$H/.config/pinesoot"
same "安装记录丢失：重装后仍能还原配置文件" "$before" "$(snap)"

fresh tail
printf 'return { a = 1 }\n' >"$TMP/init.lua"; mkdir -p "$H/.config/nvim"; cp "$TMP/init.lua" "$H/.config/nvim/init.lua"
printf 'exec fish\n' >>"$H/dotfiles/bashrc"
printf 'alias ps="cd ~/src/pinesoot"\n' >"$H/.zshrc"
run neovim bash zsh --enable >/dev/null
cmp -s "$TMP/init.lua" "$H/.config/nvim/init.lua" || fail "改坏了以 return 结尾的 init.lua"
grep -q pinesoot "$H/dotfiles/bashrc" && fail "加到了 exec 后面"
grep -q '>>> pinesoot' "$H/.zshrc" || fail "无关的 alias 妨碍了启用"
ok "以 return 或 exec 结尾、无关的同名文字：处理正确"

fresh link
ln -s "$PWD/install.sh" "$TMP/pinesoot-install"
(cd / && env -i HOME="$H" PATH="$PATH" CDPATH="/tmp:/" "$BASH" "$TMP/pinesoot-install" zsh </dev/null >/dev/null)
[ -f "$H/.config/pinesoot/pinesoot.zsh" ] || fail "通过符号链接运行失败"
ok "从别的目录、通过符号链接运行：正常"

fresh same; mkdir -p "$H/.config/pinesoot"
cp tools/tmux/tmux.conf "$H/.config/pinesoot/tmux.conf"; before="$(snap)"
run tmux --enable >/dev/null
run --uninstall >/dev/null
same "安装前就有、内容相同的文件：保留" "$before" "$(snap)"

fresh omz; mkdir -p "$H/my custom"
printf 'export ZSH=~/.oh-my-zsh\nZSH_THEME="pinesoot"\nplugins=(git)\n' >"$H/.zshrc"; before="$(snap)"
env -i HOME="$H" PATH="$PATH" ZSH_CUSTOM="$H/my custom" "$BASH" ./install.sh zsh oh-my-zsh --enable </dev/null >/dev/null
grep -q '>>> pinesoot' "$H/.zshrc" || fail "设了 ZSH_THEME 后没有启用"
run oh-my-zsh >/dev/null
[ -f "$H/my custom/themes/pinesoot.zsh-theme" ] || fail "更新时删掉了自定义目录里的主题"
[ ! -e "$H/.oh-my-zsh" ] || fail "更新时没有记住 ZSH_CUSTOM"
run --uninstall >/dev/null
same "oh-my-zsh：能启用，记得自定义目录，完全还原" "$before" "$(snap)"

fresh keep
run kitty --enable --paper >/dev/null; keep="$(cksum <"$H/.config/kitty/kitty.conf")"
run kitty --no-enable --ink >/dev/null
[ "$(cksum <"$H/.config/kitty/kitty.conf")" = "$keep" ] || fail "--no-enable 改了配置"
mkdir -p "$H/.config/nvim"; printf 'local x = 1\nreturn {\n  a = x,\n}\n' >"$H/.config/nvim/init.lua"
run neovim --enable >/dev/null
grep -q pinesoot "$H/.config/nvim/init.lua" && fail "加到了多行 return 后面"
ok "--no-enable 不碰配置；多行 return 能识别"

fresh hard; ln "$H/.zshrc" "$H/dotfiles/zshrc"; before="$(snap)"
run zsh --enable >/dev/null
[ "$H/.zshrc" -ef "$H/dotfiles/zshrc" ] || fail "硬链接断开了"
run --uninstall >/dev/null
[ "$H/.zshrc" -ef "$H/dotfiles/zshrc" ] || fail "卸载后硬链接断开了"
same "硬链接的配置：保持链接，完全还原" "$before" "$(snap)"

fresh inplace; ln "$H/.zshrc" "$H/dotfiles/zshrc"
run zsh --enable >/dev/null
echo 'export ADDED_LATER=1' >>"$H/.zshrc"
SHIM="$TMP/shim-badcat"; mkdir -p "$SHIM"
# 第一次原地写入时把文件写坏，写回时也失败
# shellcheck disable=SC2016 # 这里的 $1 属于生成出来的脚本
printf '#!/bin/sh\ncase "$1" in *block.tmp|*/backups/*zshrc*) printf x; exit 1 ;; esac\nexec "%s" "$@"\n' "$(command -v cat)" >"$SHIM/cat"; chmod +x "$SHIM/cat"
out="$(run --uninstall 2>&1)" && fail "写坏文件时应返回错误"
SHIM=""
has_line "$out" "写入失败，没有改动" && fail "文件已经变了，却说没有改动"
run --uninstall >/dev/null 2>&1 || true
grep -rq ADDED_LATER "$H/.local/state/pinesoot/backups" || fail "完整内容没有留在备份里"
ok "原地写入失败：完整内容一直留在备份里"

fresh sameedit; mkdir -p "$H/.config/pinesoot"
cp tools/tmux/tmux.conf "$H/.config/pinesoot/tmux.conf"; chmod 600 "$H/.config/pinesoot/tmux.conf"; before="$(snap)"
run tmux >/dev/null; run --uninstall >/dev/null
same "安装前就有的相同文件：权限也不变" "$before" "$(snap)"
run tmux >/dev/null
echo '# USER' >>"$H/.config/pinesoot/tmux.conf"
run tmux >/dev/null
run --uninstall >/dev/null
grep -q '# USER' "$H/.config/pinesoot/tmux.conf" || fail "没有还原你改过的版本"
ok "安装前就有、后来又改过的文件：还原你的版本"

fresh shared; mkdir -p "$H/.config/nvim"; ln -s ../../.vimrc "$H/.config/nvim/init.vim"; before="$(snap)"
run vim neovim --enable >/dev/null
run --uninstall neovim >/dev/null
grep -q '>>> pinesoot' "$H/.vimrc" || fail "卸载 neovim 时误伤了 vim"
run --uninstall >/dev/null
same "init.vim 链接到 .vimrc：完全还原" "$before" "$(snap)"

fresh empty; mkdir -p "$H/.local/state/pinesoot"; : >"$H/.local/state/pinesoot/manifest.tsv"
has_line "$(run --uninstall)" "不需要卸载" || fail "空记录的提示不对"
ok "安装刚开始就中断：能正常卸载"

fresh private
run zsh --enable >/dev/null
[ "$(mode_of "$H/.local/state/pinesoot")" = 700 ] || fail "状态目录别人也能读"
ok "备份目录：只有自己能读"

fresh wsl
SHIM="$TMP/shim-wsl"; mkdir -p "$SHIM"
# shellcheck disable=SC2016 # 这里的 $2 属于生成出来的脚本
printf '#!/bin/sh\necho "WIN:$2"\n' >"$SHIM/wslpath"
printf '#!/bin/sh\necho "$@" >>"%s/calls"\n[ ! -e "%s/broken" ]\n' "$SHIM" "$SHIM" >"$SHIM/powershell.exe"
chmod +x "$SHIM/wslpath" "$SHIM/powershell.exe"
run zsh --windows >/dev/null; run -s --windows >/dev/null; run -u -n --windows >/dev/null; run -u --windows >/dev/null
want="install.ps1
install.ps1 -Status
install.ps1 -Uninstall -WhatIf
install.ps1 -Uninstall"
[ "$(sed 's#.*/install.ps1#install.ps1#' "$SHIM/calls")" = "$want" ] || fail "传给 install.ps1 的参数不对：$(cat "$SHIM/calls")"
: >"$SHIM/broken"
if run zsh --windows >/dev/null 2>&1; then fail "Windows 那边失败时应返回错误"; fi
[ -f "$H/.config/pinesoot/pinesoot.zsh" ] || fail "Windows 那边失败时，WSL 这边也应装好"
SHIM=""
if run zsh --windows >/dev/null 2>&1; then fail "不在 WSL 里时应报错"; fi
ok "--windows：参数正确，失败会报告"

fresh order
run nushell tmux --enable >/dev/null
printf '# >>> pinesoot >>>\n' >>"$H/$NU_CONFIG"
run --uninstall >/dev/null 2>&1 && fail "标记损坏时应返回错误"
[ -f "$H/.config/pinesoot/pinesoot.nu" ] || fail "配置还在引用的文件被删了"
[ ! -e "$H/.config/pinesoot/tmux.conf" ] || fail "其他目标应照常卸载"
sed '$d' "$H/$NU_CONFIG" >"$H/nu.tmp" && cat "$H/nu.tmp" >"$H/$NU_CONFIG" && rm "$H/nu.tmp"
run --uninstall >/dev/null || fail "修好后应能卸载"
[ ! -e "$H/.config/pinesoot" ] || fail "没有卸载干净"
ok "去不掉启用内容时，保留它引用的文件"

fresh blocked; mkdir -p "$H/.config/pinesoot/tmux.conf"
run tmux --enable >/dev/null 2>&1 && fail "主题文件写不进去时应返回错误"
[ ! -e "$H/.tmux.conf" ] || fail "主题文件没到位却启用了"
ok "主题文件没写成功：不启用"

fresh gone; mkdir -p "$H/.config/pinesoot"; cp tools/tmux/tmux.conf "$H/.config/pinesoot/tmux.conf"
run tmux >/dev/null; rm "$H/.config/pinesoot/tmux.conf"; run tmux >/dev/null; run --uninstall >/dev/null
[ ! -e "$H/.config/pinesoot/tmux.conf" ] || fail "留下了我们写的文件"
ok "原有的相同文件被你删掉后重装：卸载时不留下"

fresh cleared; before="$(cksum <"$H/.zshrc")"
run zsh --enable >/dev/null
find "$H/.local/state/pinesoot/backups" -type f -exec rm {} \;; find "$H/.local/state/pinesoot/backups" -depth -type d -exec rmdir {} \;
: >"$H/.local/state/pinesoot/manifest.tsv"
run --uninstall >/dev/null || fail "记录被清空时也应能去掉启用内容"
[ "$(cksum <"$H/.zshrc")" = "$before" ] || fail "没有去掉启用内容"
ok "安装记录被清空：仍能去掉启用内容"

fresh args
if run "vim neovim" >/dev/null 2>&1; then fail "目标写在一起时应报错"; fi
if run --uninstall tmux --windows >/dev/null 2>&1; then fail "--windows 卸载时不能和目标一起用"; fi
has_line "$(run zsh)" "./install.sh zsh --enable" || fail "提示的命令没有带上目标"
ok "写错参数：报错，不会悄悄扩大范围"

fresh cut; before="$(snap)"
run fish >/dev/null
# 模拟卸载刚把原文件放回去就中断：文件已还原，备份没了，记录还在
b="$(awk -F '\t' '/Pinesoot.theme/ {print $5}' "$H/.local/state/pinesoot/manifest.tsv")"
mv "$b" "$H/.config/fish/themes/Pinesoot.theme"
run --uninstall >/dev/null || fail "中断后无法继续卸载"
same "卸载中断后可以继续，原文件还在" "$before" "$(snap)"

fresh markers
printf '# >>> pinesoot >>>\nx\n# <<< pinesoot <<<\n' >>"$H/.gitconfig"
out="$(run --uninstall --dry-run 2>&1)" || fail "没有记录时预览卸载不应报错"
has_line "$out" "去掉启用内容" || fail "没有记录时预览不对"
printf 'copy\n' >"$H/.gitconfig.pinesoot-tmp"
run --uninstall >/dev/null
[ ! -e "$H/.gitconfig.pinesoot-tmp" ] || fail "留下了临时文件"
ok "没有记录、只有标记：预览和卸载都正常，不留临时文件"

fresh dots; mv "$H/.zshrc" "$H/dotfiles/zshrc"; mkdir -p "$H/zd"; ln -s ../dotfiles/zshrc "$H/.config/kitty/kitty.conf"; ln -s dotfiles/zshrc "$H/.zshrc"; before="$(snap)"
run kitty tmux --enable >/dev/null; run --uninstall tmux >/dev/null; run --uninstall >/dev/null
rmdir "$H/zd"; before="$(printf '%s\n' "$before" | grep -v '^D ./zd$')"
[ ! -e "$H/.local/state/pinesoot" ] || fail "留下了多余的备份"
ok "配置是带 .. 的符号链接：分次卸载也不留备份"

fresh winonly; SHIM="$TMP/shim-wsl"; rm -f "$SHIM/broken" "$SHIM/calls"; before="$(snap)"
run --windows-only >/dev/null; run --uninstall --windows-only >/dev/null
[ "$(grep -c install.ps1 "$SHIM/calls")" -eq 2 ] || fail "没有调用 install.ps1"
SHIM=""
same "--windows-only：不动 WSL 这边" "$before" "$(snap)"
