#!/usr/bin/env bash
# Pinesoot 松烟 安装脚本（Linux / macOS / WSL，兼容 bash 3.2）
#
# 原则：能完整还原。
#   - 覆盖任何已有文件之前先备份，卸载时放回原处
#   - 你改过的文件不会被直接删除，会先存进备份目录
#   - 只有选择「启用」才会改配置文件，而且只增删带标记的那几行
set -euo pipefail

if [ -z "${HOME:-}" ]; then
  echo "没有设置 HOME，无法继续。" >&2
  exit 1
fi

# 顺着符号链接找到真正的仓库目录
SELF="${BASH_SOURCE[0]}"
while [ -L "$SELF" ]; do
  link="$(readlink "$SELF")"
  case "$link" in /*) SELF="$link" ;; *) SELF="$(dirname "$SELF")/$link" ;; esac
done
ROOT="$(CDPATH='' cd -- "$(dirname "$SELF")" && pwd -P)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/pinesoot"
MANIFEST="$STATE/manifest.tsv" # 类型 目标 路径 哈希 备份（制表符分隔）
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
BACKUP="$STATE/backups/$STAMP"
OMZ="${ZSH:-$HOME/.oh-my-zsh}"
OMZ_CUSTOM="${ZSH_CUSTOM:-}" # 没有指定时，沿用上次的，见下
CLAUDE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
TAB="$(printf '\t')"
if [ -z "$OMZ_CUSTOM" ] && [ -f "$MANIFEST" ]; then
  OMZ_CUSTOM="$(awk -F '\t' '$1 == "meta" && $3 == "zsh_custom" {print $4}' "$MANIFEST")"
fi
OMZ_CUSTOM="${OMZ_CUSTOM:-$OMZ/custom}"

CMD="${PINESOOT_CMD:-./install.sh}" # 提示里显示的命令，get.sh 会换成 curl 那一条

MODE=install
DRY=0
ALL=0
ENABLE=ask
FLAVOR="" # 空表示沿用上次的选择，第一次默认深色
GIVEN=0
KEEP_RC=0
FAILED=0
WANT=()
HINTS=()
SAVED=0
FINISHED=0
WINDOWS=0
WIN_FAILED=0

TARGETS="zsh oh-my-zsh bash fish starship nushell powershell \
warp alacritty kitty wezterm ghostty foot konsole xfce4-terminal ptyxis tilix rio \
delta tmux lazygit btop zellij vim neovim codex claude-code antigravity"
CAN_ENABLE="zsh bash fish nushell kitty ghostty delta tmux vim neovim"

usage() {
  # 用 awk 逐段替换：CMD 里可能有 sed 的特殊字符
  C="$CMD" awk '{ out = ""; while (i = index($0, "./install.sh")) { out = out substr($0, 1, i - 1) ENVIRON["C"]; $0 = substr($0, i + 12) } print out $0 }' <<'EOF'
用法：./install.sh [选项] [目标...]

不写目标时，自动检测已安装的程序，只处理对应的主题。

安装
  -e, --enable     安装后自动启用：在配置文件里加几行带标记的内容（会先备份）
      --no-enable  只放主题文件，不改配置，也不询问
      --paper      启用浅色版（默认深色版）；--ink 换回深色版
      --all        处理所有目标，不管有没有装
      --windows    在 WSL 里同时处理 Windows 那边（Windows Terminal、Warp 等），
                   可以和 -n、-s、-u 一起用。Windows 那边总是全部处理，不看目标
      --windows-only  只处理 Windows 那边，不动 WSL 这边

查看
  -l, --list       列出所有目标和检测结果
  -s, --status     查看已安装的文件、是否被改过、是否有更新
  -n, --dry-run    只显示会做什么，不写任何文件（安装和卸载都能用）

还原
  -u, --uninstall  卸载并还原；后面写目标可以只卸载其中几项

  -h, --help       显示帮助

例：
  ./install.sh -e              检测、安装并启用
  ./install.sh zsh tmux        只装这两项
  ./install.sh -u tmux         只卸载 tmux
  ./install.sh -u -n           看看卸载会做什么
EOF
}

die() { echo "$1" >&2; exit 1; }
has() { command -v "$1" >/dev/null 2>&1; }
contains() { case " $1 " in *" $2 "*) return 0 ;; esac; return 1; }
short() { case "$1" in "$HOME"/*) printf '~%s' "${1#"$HOME"}" ;; *) printf '%s' "$1" ;; esac; }
exists() { [ -e "$1" ] || [ -L "$1" ]; }

hash_of() {
  if has sha256sum; then sha256sum <"$1" | cut -d' ' -f1
  elif has shasum; then shasum -a 256 <"$1" | cut -d' ' -f1
  else cksum <"$1" | tr ' ' '-'; fi
}

# ---------- 各目标的定义 ----------

detected() {
  case "$1" in
    oh-my-zsh) [ -f "$OMZ/oh-my-zsh.sh" ] ;;
    nushell) has nu ;;
    powershell) has pwsh ;;
    warp) has warp-terminal || [ -d "$DATA/warp-terminal" ] || [ -d "$HOME/.warp" ] ;;
    ghostty) has ghostty || [ -d "$CONFIG/ghostty" ] ;;
    neovim) has nvim ;;
    claude-code) has claude || [ -d "$CLAUDE" ] ;;
    codex) has codex || [ -d "${CODEX_HOME:-$HOME/.codex}" ] ;;
    antigravity) has agy || [ -d "$HOME/.gemini/antigravity-cli" ] ;;
    *) has "$1" ;;
  esac
}

pair() { printf '%s\t%s\n' "$1" "$2"; }
both() { # both <目录> <后缀> <目标目录>
  pair "$1/pinesoot-ink$2" "$3/pinesoot-ink$2"
  pair "$1/pinesoot-paper$2" "$3/pinesoot-paper$2"
}

# 输出「仓库内路径 <制表符> 目标路径」
files_of() {
  local dir
  case "$1" in
    zsh) pair shells/zsh/pinesoot.zsh "$CONFIG/pinesoot/pinesoot.zsh" ;;
    oh-my-zsh)
      pair shells/oh-my-zsh/pinesoot.zsh-theme "$OMZ_CUSTOM/themes/pinesoot.zsh-theme"
      # 整个仓库已经克隆成插件时，不要覆盖它自己的文件
      if [ ! -e "$OMZ_CUSTOM/plugins/pinesoot/.git" ]; then
        pair shells/zsh/pinesoot.zsh "$OMZ_CUSTOM/plugins/pinesoot/pinesoot.plugin.zsh"
      fi ;;
    bash) pair shells/bash/pinesoot.bash "$CONFIG/pinesoot/pinesoot.bash" ;;
    fish)
      pair shells/fish/themes/Pinesoot.theme "$CONFIG/fish/themes/Pinesoot.theme"
      pair shells/fish/pinesoot.fish "$CONFIG/pinesoot/pinesoot.fish" ;;
    starship) pair shells/starship/pinesoot.toml "$CONFIG/pinesoot/starship.toml" ;;
    nushell) pair shells/nushell/pinesoot.nu "$CONFIG/pinesoot/pinesoot.nu" ;;
    powershell) pair shells/powershell/Pinesoot.ps1 "$CONFIG/pinesoot/Pinesoot.ps1" ;;
    warp)
      dir="$DATA/warp-terminal/themes"
      if [ "$(uname -s)" = Darwin ]; then dir="$HOME/.warp/themes"; fi
      pair terminals/warp/pinesoot_ink.yaml "$dir/pinesoot_ink.yaml"
      pair terminals/warp/pinesoot_paper.yaml "$dir/pinesoot_paper.yaml" ;;
    alacritty) both terminals/alacritty .toml "$CONFIG/alacritty/themes" ;;
    kitty) both terminals/kitty .conf "$CONFIG/kitty/themes" ;;
    wezterm)
      pair "terminals/wezterm/Pinesoot Ink.toml" "$CONFIG/wezterm/colors/Pinesoot Ink.toml"
      pair "terminals/wezterm/Pinesoot Paper.toml" "$CONFIG/wezterm/colors/Pinesoot Paper.toml" ;;
    ghostty)
      pair "terminals/ghostty/Pinesoot Ink" "$CONFIG/ghostty/themes/Pinesoot Ink"
      pair "terminals/ghostty/Pinesoot Paper" "$CONFIG/ghostty/themes/Pinesoot Paper" ;;
    foot)
      pair terminals/foot/pinesoot.ini "$CONFIG/foot/themes/pinesoot.ini"
      both terminals/foot .ini "$CONFIG/foot/themes" ;;
    konsole) both terminals/konsole .colorscheme "$DATA/konsole" ;;
    xfce4-terminal) both terminals/xfce4-terminal .theme "$DATA/xfce4/terminal/colorschemes" ;;
    ptyxis) pair terminals/ptyxis/pinesoot.palette "$DATA/org.gnome.Ptyxis/palettes/pinesoot.palette" ;;
    tilix) both terminals/tilix .json "$CONFIG/tilix/schemes" ;;
    rio) both terminals/rio .toml "$CONFIG/rio/themes" ;;
    delta) both tools/delta .gitconfig "$CONFIG/pinesoot/delta" ;;
    tmux) pair tools/tmux/tmux.conf "$CONFIG/pinesoot/tmux.conf" ;;
    lazygit) both tools/lazygit .yml "$CONFIG/pinesoot/lazygit" ;;
    btop) both tools/btop .theme "$CONFIG/btop/themes" ;;
    zellij) pair tools/zellij/pinesoot.kdl "$CONFIG/zellij/themes/pinesoot.kdl" ;;
    vim) pair tools/vim/colors/pinesoot.vim "$HOME/.vim/colors/pinesoot.vim" ;;
    neovim) pair tools/vim/colors/pinesoot.vim "$CONFIG/nvim/colors/pinesoot.vim" ;;
    codex) pair agents/codex/pinesoot.tmTheme "${CODEX_HOME:-$HOME/.codex}/themes/pinesoot.tmTheme" ;;
    claude-code) both agents/claude-code .json "$CLAUDE/themes" ;;
    antigravity) both agents/antigravity .json "$HOME/.gemini/antigravity-cli/themes" ;;
  esac
}

# 启用时要改的配置文件
rc_of() {
  case "$1" in
    zsh) echo "${ZDOTDIR:-$HOME}/.zshrc" ;;
    bash) echo "$HOME/.bashrc" ;;
    fish) echo "$CONFIG/fish/config.fish" ;;
    nushell)
      if [ "$(uname -s)" = Darwin ] && [ -z "${XDG_CONFIG_HOME:-}" ]; then echo "$HOME/Library/Application Support/nushell/config.nu"
      else echo "$CONFIG/nushell/config.nu"; fi ;;
    kitty) echo "$CONFIG/kitty/kitty.conf" ;;
    ghostty) echo "$CONFIG/ghostty/config" ;;
    delta)
      if [ ! -e "$HOME/.gitconfig" ] && [ -e "$CONFIG/git/config" ]; then echo "$CONFIG/git/config"
      else echo "$HOME/.gitconfig"; fi ;;
    tmux)
      if [ ! -e "$HOME/.tmux.conf" ] && [ -e "$CONFIG/tmux/tmux.conf" ]; then echo "$CONFIG/tmux/tmux.conf"
      else echo "$HOME/.tmux.conf"; fi ;;
    vim)
      if [ ! -e "$HOME/.vimrc" ] && [ -e "$HOME/.vim/vimrc" ]; then echo "$HOME/.vim/vimrc"
      else echo "$HOME/.vimrc"; fi ;;
    neovim)
      if [ -e "$CONFIG/nvim/init.vim" ]; then echo "$CONFIG/nvim/init.vim"
      else echo "$CONFIG/nvim/init.lua"; fi ;;
  esac
}

comment_of() { case "$1" in *.lua) echo '--' ;; *vimrc | *.vim) echo '"' ;; *) echo '#' ;; esac; }

# lines_of <目标> [new] [版本]：启用时写入的内容；new 表示配置文件是新建的
# shellcheck disable=SC2016 # $VIMRUNTIME 要原样写进 vimrc
lines_of() {
  local bg=dark flavor="${3:-$FLAVOR}"
  if [ "$flavor" = paper ]; then bg=light; fi
  case "$1" in
    zsh) echo "[ -f \"$CONFIG/pinesoot/pinesoot.zsh\" ] && source \"$CONFIG/pinesoot/pinesoot.zsh\"" ;;
    bash) echo "[ -f \"$CONFIG/pinesoot/pinesoot.bash\" ] && source \"$CONFIG/pinesoot/pinesoot.bash\"" ;;
    fish) printf 'test -f "%s"; and source "%s"\nstatus is-interactive; and fish_config theme choose Pinesoot\n' "$CONFIG/pinesoot/pinesoot.fish" "$CONFIG/pinesoot/pinesoot.fish" ;;
    nushell) echo "source \"$CONFIG/pinesoot/pinesoot.nu\"" ;;
    kitty) echo "include themes/pinesoot-$flavor.conf" ;;
    ghostty) if [ "$flavor" = paper ]; then echo "theme = Pinesoot Paper"; else echo "theme = Pinesoot Ink"; fi ;;
    delta) printf '[include]\n\tpath = "%s"\n' "$CONFIG/pinesoot/delta/pinesoot-$flavor.gitconfig" ;;
    tmux) echo "source-file \"$CONFIG/pinesoot/tmux.conf\"" ;;
    vim)
      # 一旦有了 vimrc，Vim 就不再读默认设置。文件由我们新建时，把默认设置补回来
      if [ "${2:-}" = new ]; then
        printf 'if filereadable($VIMRUNTIME . "/defaults.vim")\n  unlet! skip_defaults_vim\n  source $VIMRUNTIME/defaults.vim\nendif\n'
      fi
      printf 'set background=%s\nsilent! colorscheme pinesoot\n' "$bg" ;;
    neovim)
      case "$(rc_of neovim)" in
        *.vim) printf 'set background=%s\nsilent! colorscheme pinesoot\n' "$bg" ;;
        *) printf "vim.o.background = '%s'\npcall(vim.cmd.colorscheme, 'pinesoot')\n" "$bg" ;;
      esac ;;
  esac
}

# 不能自动启用的，告诉用户怎么做
hint_of() {
  local name="Pinesoot Ink"
  if [ "$FLAVOR" = paper ]; then name="Pinesoot Paper"; fi
  case "$1" in
    oh-my-zsh) echo "oh-my-zsh：想用配套提示符，把 ~/.zshrc 里的 ZSH_THEME 改成 \"pinesoot\"" ;;
    starship) echo "starship：设 STARSHIP_CONFIG=\"$CONFIG/pinesoot/starship.toml\"，或合并进自己的 starship.toml" ;;
    powershell) echo "PowerShell：在 \$PROFILE 里加  . \"$CONFIG/pinesoot/Pinesoot.ps1\"" ;;
    warp) echo "Warp：Settings → Appearance → Themes，选 $name" ;;
    alacritty) echo "Alacritty：在 alacritty.toml 的 [general] 里加  import = [\"$CONFIG/alacritty/themes/pinesoot-$FLAVOR.toml\"]（0.14 以前的版本写在文件最上面，不要 [general]）" ;;
    wezterm) echo "WezTerm：在 wezterm.lua 里设  config.color_scheme = '$name'" ;;
    foot)
      if foot --version 2>/dev/null | awk '{ for (i = 1; i <= NF; i++) if ($i ~ /^[0-9]+\.[0-9]+/) { split($i, v, "."); exit !(v[1] > 1 || v[2] >= 26) } exit 1 }'; then
        echo "foot：在 foot.ini 开头加  include=$CONFIG/foot/themes/pinesoot.ini（含深浅两版，跟随系统）"
      else
        echo "foot：在 foot.ini 开头加  include=$CONFIG/foot/themes/pinesoot-$FLAVOR.ini（1.26 以上改用 pinesoot.ini）"
      fi ;;
    konsole) echo "Konsole：编辑方案 → 外观，选 $name" ;;
    xfce4-terminal) echo "Xfce 终端：首选项 → 颜色 → 预设，选 $name" ;;
    ptyxis) echo "Ptyxis：首选项 → 配色，选 Pinesoot" ;;
    tilix) echo "Tilix：首选项 → 配置文件 → 颜色，选 $name" ;;
    rio) echo "Rio：在 config.toml 里设  theme = \"pinesoot-$FLAVOR\"" ;;
    lazygit) echo "lazygit：把 $CONFIG/pinesoot/lazygit/pinesoot-$FLAVOR.yml 合并进它的 config.yml" ;;
    btop) echo "btop：Esc → Options → Color theme，选 pinesoot-$FLAVOR" ;;
    zellij) echo "Zellij：在 config.kdl 里设  theme \"pinesoot-$FLAVOR\"" ;;
    codex) echo "Codex：输入 /theme，选 pinesoot" ;;
    claude-code) echo "Claude Code：输入 /theme，选 $name" ;;
    antigravity) echo "Antigravity CLI（1.6.1 以上）：输入 /theme，选 $name" ;;
  esac
}

# ---------- 安装记录 ----------
# 注意：下面很多函数会在 if 或 || 里调用，这时 set -e 不起作用，
# 所以每一步可能失败的操作都要自己写 || return 1

rec_find() { # rec_find <类型> <路径>：输出整行
  [ -f "$MANIFEST" ] || return 0
  K="$1" P="$2" awk -F '\t' '$1 == ENVIRON["K"] && $3 == ENVIRON["P"]' "$MANIFEST"
}
rec_del() {
  [ -f "$MANIFEST" ] || return 0
  K="$1" P="$2" awk -F '\t' '!($1 == ENVIRON["K"] && $3 == ENVIRON["P"])' "$MANIFEST" >"$MANIFEST.tmp" || return 1
  mv -f "$MANIFEST.tmp" "$MANIFEST"
}
rec_put() { # rec_put <类型> <目标> <路径> <哈希> <备份>
  [ "$(rec_find "$1" "$3")" != "$1$TAB$2$TAB$3$TAB$4$TAB$5" ] || return 0
  # 一次写好再替换，磁盘满时不会丢掉已有的记录
  {
    K="$1" P="$3" awk -F '\t' '!($1 == ENVIRON["K"] && $3 == ENVIRON["P"])' "$MANIFEST" &&
      printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$5"
  } >"$MANIFEST.tmp" || return 1
  mv -f "$MANIFEST.tmp" "$MANIFEST"
}
field() { printf '%s' "$1" | cut -f"$2"; }

missing_dirs() { # 列出还不存在的各级目录，由浅到深
  local dir="$1" out=""
  while [ ! -d "$dir" ]; do
    out="$dir
$out"
    dir="$(dirname "$dir")"
  done
  printf '%s' "$out"
}

# 创建目录，并记下哪些是新建的，卸载时只删这些。先记录再创建，中断也不会漏
ensure_dir() {
  local missing d
  missing="$(missing_dirs "$1")"
  [ -n "$missing" ] || return 0
  while IFS= read -r d; do
    if [ -n "$d" ] && [ -z "$(rec_find dir "$d")" ]; then rec_put dir - "$d" - - || return 1; fi
  done <<EOF
$missing
EOF
  mkdir -p "$1"
}

init_state() {
  [ "$DRY" -eq 0 ] || return 0
  if [ ! -f "$MANIFEST" ]; then
    local missing d
    missing="$(missing_dirs "$STATE")"
    mkdir -p "$(dirname "$STATE")"
    (umask 077 && mkdir -p "$STATE") # 里面有配置文件的备份，只允许自己读
    : >"$MANIFEST"
    while IFS= read -r d; do
      if [ -n "$d" ]; then rec_put dir - "$d" - -; fi
    done <<EOF
$missing
EOF
  fi
}

# 把文件原样存进备份目录（保留权限、时间和符号链接），核对无误才算成功，输出备份路径
save_copy() {
  local to="$BACKUP$1" n=1
  while exists "$to"; do to="$BACKUP$1.$n"; n=$((n + 1)); done
  mkdir -p "$(dirname "$to")" || return 1
  if cp -pPR "$1" "$to"; then # 旧版 macOS 上，-P 要和 -R 一起写才不会跟随符号链接
    if [ -L "$1" ]; then [ "$(readlink "$1")" = "$(readlink "$to")" ]; else cmp -s "$1" "$to"; fi &&
      { printf '%s' "$to"; return 0; }
  fi
  rm -f -- "$to" # 不留下残缺的备份
  return 1
}

# 顺着符号链接找到真正的文件
real_path() {
  local p="$1" l
  while [ -L "$p" ]; do
    l="$(readlink "$p")"
    case "$l" in /*) p="$l" ;; *) p="$(dirname "$p")/$l" ;; esac
  done
  # 化简目录里的 ..，备份路径才稳定
  if [ -d "$(dirname "$p")" ]; then p="$(CDPATH='' cd -- "$(dirname "$p")" && pwd -P)/$(basename "$p")"; fi
  printf '%s' "$p"
}

# 用 <新内容> 替换 <文件>：先在旁边写好并核对，再一次性换过去。
# 中途失败或磁盘满时，原文件不受影响；权限和符号链接保留
replace_content() {
  local real tmp keep links=1
  real="$(real_path "$1")"
  tmp="$real.pinesoot-tmp"
  if [ -e "$real" ]; then
    # shellcheck disable=SC2012 # 只取硬链接数，find -printf 在 macOS 上没有
    links="$(ls -ld "$real" | awk '{print $2}')"
  fi
  if [ "$links" = 1 ] && { [ ! -e "$real" ] || { [ -O "$real" ] && cp -p "$real" "$tmp" 2>/dev/null; }; }; then
    if cat "$2" >"$tmp" && cmp -s "$2" "$tmp" && mv -f "$tmp" "$real" 2>/dev/null; then return 0; fi
  fi
  rm -f -- "$tmp" 2>/dev/null
  [ -e "$real" ] || return 1
  # 有硬链接、属主是别人、或旁边不能建文件（只读目录、挂载进来的文件）：
  # 改为原地写入。先在备份目录存一份完整的，只有写成功才删掉它，
  # 这样写坏了、断电或被强制结束，都还能找回来
  keep="$(save_copy "$real")" || return 1
  if cat "$2" >"$real" && cmp -s "$2" "$real"; then rm -f -- "$keep"; return 0; fi
  if cat "$keep" >"$real" && cmp -s "$keep" "$real"; then rm -f -- "$keep"; return 1; fi
  echo "  写入中断，$(short "$1") 可能不完整。完整内容在 $(short "$keep")" >&2
  return 2 # 2 表示文件可能已经变了
}

# ---------- 标记内容 ----------

MARK_BEGIN='>>> pinesoot >>>'
MARK_END='<<< pinesoot <<<'

# none：没有标记；ok：正好一对；bad：不成对或有多对，不能自动处理
block_state() {
  [ -f "$1" ] || { echo none; return 0; }
  awk -v b="$MARK_BEGIN" -v e="$MARK_END" '
    index($0, b) { nb++; if (nb != ne + 1) bad = 1 }
    index($0, e) { ne++; if (ne != nb) bad = 1 }
    END { if (!nb && !ne) print "none"; else if (!bad && nb == 1 && ne == 1) print "ok"; else print "bad" }' "$1"
}

block_body() {
  awk -v b="$MARK_BEGIN" -v e="$MARK_END" 'index($0, e) {on=0} on {print} index($0, b) {on=1}' "$1"
}

text_hash() { printf '%s\n' "$1" >"$STATE/hash.tmp" && hash_of "$STATE/hash.tmp"; rm -f -- "$STATE/hash.tmp"; }

# 标记里的内容是不是被人改过。没有哈希时，和我们写过的各种标准内容比对
block_modified() { # block_modified <目标> <文件> <记录的哈希>
  local body f kind
  body="$(block_body "$2")"
  if [ "$3" != - ] && [ -n "$3" ]; then
    [ "$(text_hash "$body")" != "$3" ]
    return
  fi
  for f in ink paper; do
    for kind in - new; do
      if [ "$body" = "$(lines_of "$1" "$kind" "$f")" ]; then return 1; fi
    done
  done
  return 0
}

# 去掉标记内容，写到标准输出
strip_block() {
  local rest
  case "$(block_state "$1")" in
    none) cat "$1"; return ;; # awk 会给末尾补换行，没有标记时原样输出
    bad) return 1 ;;
  esac
  if grep -qF "$MARK_BEGIN (nonl)" "$1" && tail -n 1 "$1" | grep -qF "$MARK_END"; then
    # 原文件末尾没有换行，还原时也去掉
    rest="$(awk -v b="$MARK_BEGIN" -v e="$MARK_END" 'index($0, b) {skip=1} !skip {print} index($0, e) {skip=0}' "$1")" || return 1
    printf '%s' "$rest"
  else
    awk -v b="$MARK_BEGIN" -v e="$MARK_END" 'index($0, b) {skip=1} !skip {print} index($0, e) {skip=0}' "$1"
  fi
}

# ---------- 安装 ----------

install_file() { # install_file <目标> <仓库内路径> <目标路径>
  local target="$1" src="$ROOT/$2" dest="$3" rec old new backup=- msg="新增" p
  if [ ! -f "$src" ]; then echo "  缺少文件：$2" >&2; return 1; fi
  if [ -d "$dest" ]; then echo "  跳过  $(short "$dest") 是一个目录" >&2; return 1; fi
  new="$(hash_of "$src")"
  rec="$(rec_find file "$dest")"

  if [ -n "$rec" ]; then
    backup="$(field "$rec" 5)"
    old="$(field "$rec" 4)"
    if exists "$dest"; then
      if [ -f "$dest" ] && [ "$(hash_of "$dest")" = "$old" ]; then
        if [ "$old" = "$new" ]; then echo "  已是最新  $(short "$dest")"; return 0; fi
        msg="更新"
        if [ "$backup" = "=" ]; then # 这是安装前就有的文件，更新前要先留下原件
          if [ "$DRY" -eq 0 ]; then backup="$(save_copy "$dest")" || { echo "  备份失败，没有改动  $(short "$dest")" >&2; return 1; }; fi
          SAVED=1
        fi
      else
        msg="更新（你改过的版本已备份）"
        if [ "$DRY" -eq 0 ]; then
          p="$(save_copy "$dest")" || { echo "  备份失败，没有改动  $(short "$dest")" >&2; return 1; }
          # 安装前就有的文件：你改过的这份就是要还原的原件
          # 记录的备份不见了也一样：说明原件已经放回来过
          if [ "$backup" = "=" ] || { [ "$backup" != - ] && ! exists "$backup"; }; then backup="$p"; fi
        fi
        SAVED=1
      fi
    elif [ "$backup" = "=" ]; then
      backup=- # 安装前就有的那份已经被你删掉，这次写入的是我们的，卸载时要删
    fi
  elif exists "$dest"; then
    # 同一个文件的另一个路径（例如 ~/.config/nvim 链接到 ~/.vim），已经装过了
    if [ -f "$MANIFEST" ]; then
      while IFS= read -r p; do
        if [ -n "$p" ] && [ "$dest" -ef "$p" ]; then echo "  和 $(short "$p") 是同一个文件"; return 0; fi
      done <<EOF
$(awk -F '\t' '$1 == "file" {print $3}' "$MANIFEST")
EOF
    fi
    if [ ! -L "$dest" ] && [ -f "$dest" ] && [ "$(hash_of "$dest")" = "$new" ]; then
      # 安装前就在：只做记录，不重写，卸载时保留
      if [ "$DRY" -eq 0 ]; then rec_put file "$target" "$dest" "$new" "=" || return 1; fi
      echo "  已有相同的文件  $(short "$dest")"
      return 0
    else
      msg="替换（原文件已备份）"
      if [ "$DRY" -eq 0 ]; then backup="$(save_copy "$dest")" || { echo "  备份失败，没有改动  $(short "$dest")" >&2; return 1; }; fi
      SAVED=1
    fi
  fi

  if [ "$DRY" -eq 0 ]; then
    ensure_dir "$(dirname "$dest")" || return 1
    # 先记录再写入：中途失败也能用 --uninstall 还原
    rec_put file "$target" "$dest" "$new" "$backup" || return 1
    if ! cp "$src" "$dest.pinesoot-tmp" || ! mv -f "$dest.pinesoot-tmp" "$dest"; then
      rm -f -- "$dest.pinesoot-tmp"
      echo "  写入失败  $(short "$dest")" >&2
      return 1
    fi
  fi
  echo "  $msg  $(short "$dest")"
}

# 你自己已经写过 pinesoot 配置
configured_by_hand() {
  # 不用 grep -q：它提前退出会让前面的命令收到 SIGPIPE，在 pipefail 下误判
  # ZSH_THEME="pinesoot" 只是提示符，不算启用
  grep -vE '^[[:space:]]*(#|"|--|(export[[:space:]]+)?ZSH_THEME=)' "$1" | grep -iE \
    '(source|include|import|colorscheme|theme|plugins|zinit|antidote|zplug|antigen)[^#]*pinesoot|(^|[[:space:]&;])\.[[:space:]].*pinesoot|^[[:space:]]*pinesoot[[:space:])]*$|path[[:space:]]*=.*pinesoot.*gitconfig' >/dev/null
}

last_line() { awk 'NF && $1 !~ /^(#|--|")/ {l=$0} END {print l}' "$1"; }

enable_target() {
  local target="$1" rc c body flag="" rec backup=new old="" state tmp tail p
  rc="$(rc_of "$target")"
  c="$(comment_of "$rc")"
  rec="$(rec_find block "$rc")"

  case "$CONFIG" in
    *[\"\`\$\\]*) echo "  跳过  ${target}：路径里有特殊字符，请手动启用"; return 0 ;;
  esac
  if [ -L "$rc" ] && [ ! -e "$rc" ]; then
    echo "  跳过  $(short "$rc") 是失效的符号链接"
    return 0
  fi
  if [ -d "$rc" ]; then echo "  跳过  $(short "$rc") 是一个目录"; return 0; fi

  if [ -z "$rec" ] && [ -f "$MANIFEST" ] && [ -e "$rc" ]; then
    while IFS= read -r p; do
      if [ -n "$p" ] && [ "$p" != "$rc" ] && [ "$rc" -ef "$p" ]; then
        echo "  和 $(short "$p") 是同一个文件"
        return 0
      fi
    done <<EOF
$(awk -F '\t' '$1 == "block" {print $3}' "$MANIFEST")
EOF
  fi
  if [ -n "$rec" ]; then backup="$(field "$rec" 5)"; old="$(field "$rec" 4)"
  elif [ -e "$rc" ]; then backup=-; fi
  state="$(block_state "$rc")"
  # 记录丢了，但文件里只有我们的标记内容：说明当初是我们新建的
  if [ -z "$rec" ] && [ "$state" = ok ] && [ -z "$(strip_block "$rc")" ]; then backup=new; fi
  body="$(lines_of "$target" "$backup")"

  case "$state" in
    bad)
      echo "  跳过  $(short "$rc") 里的 pinesoot 标记不成对，请手动检查"
      return 0 ;;
    ok)
      if [ "$(block_body "$rc")" = "$body" ]; then
        # 记录丢了（例如配置从别的电脑同步过来）就补上，之后才能卸载
        if [ -z "$rec" ] && [ "$DRY" -eq 0 ]; then rec_put block "$target" "$rc" "$(text_hash "$body")" "$backup" || return 1; fi
        echo "  已启用  $(short "$rc")"
        return 0
      fi ;;
    none)
      if [ -f "$rc" ]; then
        if configured_by_hand "$rc"; then
          echo "  跳过  $(short "$rc") 里已经有你自己写的 pinesoot 配置"
          return 0
        fi
        tail="$(last_line "$rc" | sed 's/^[[:space:]]*//')"
        # Lua 的 return 可以跨多行，直接找顶格的 return
        case "$rc" in *.lua) if grep -E '^return([^[:alnum:]_]|$)' "$rc" >/dev/null; then tail="return"; fi ;; esac
        case "$tail" in
          exec\ [0-9\<\>\&]*) ;; # 只是重定向
          "exec "* | return | "return "*)
            echo "  跳过  $(short "$rc") 以 exec 或 return 结尾，加在后面不会生效。请把下面的内容加到那一行之前："
            printf '%s\n' "$body" | sed 's/^/      /'
            return 0 ;;
        esac
      fi ;;
  esac
  if [ -e "$rc" ] && [ ! -w "$rc" ]; then
    echo "  跳过  $(short "$rc") 是只读的"
    return 0
  fi
  if [ "$DRY" -eq 1 ]; then echo "  启用  $(short "$rc")"; return 0; fi

  # 第一次改动，或标记里的内容被你改过：先存一份完整备份
  if [ -e "$rc" ]; then
    if [ -z "$rec" ] && [ "$backup" != new ]; then
      backup="$(save_copy "$(real_path "$rc")")" || { echo "  备份失败，没有改动  $(short "$rc")" >&2; return 1; }
      SAVED=1
    elif [ "$state" = ok ] && block_modified "$target" "$rc" "$old"; then
      save_copy "$(real_path "$rc")" >/dev/null || { echo "  备份失败，没有改动  $(short "$rc")" >&2; return 1; }
      echo "  标记里有你改过的内容，已备份  $(short "$rc")"
      SAVED=1
    fi
  fi

  ensure_dir "$(dirname "$rc")" || return 1
  tmp="$STATE/block.tmp"
  if [ -f "$rc" ]; then strip_block "$rc" >"$tmp" || return 1; else : >"$tmp" || return 1; fi
  if [ -s "$tmp" ] && [ -n "$(tail -c 1 "$tmp")" ]; then
    flag=" (nonl)"
    printf '\n' >>"$tmp" || return 1
  fi
  printf '%s %s%s\n%s\n%s %s\n' "$c" "$MARK_BEGIN" "$flag" "$body" "$c" "$MARK_END" >>"$tmp" || return 1
  rec_put block "$target" "$rc" "$(text_hash "$body")" "$backup" || return 1
  local code=0
  replace_content "$rc" "$tmp" || code=$?
  if [ "$code" -ne 0 ]; then
    if [ "$code" -eq 1 ]; then echo "  写入失败，没有改动  $(short "$rc")" >&2; fi
    return 1
  fi
  rm -f -- "$tmp"
  echo "  启用  $(short "$rc")"
}

is_enabled() {
  local rc
  rc="$(rc_of "$1")"
  [ "$(block_state "$rc")" = ok ]
}

pick_flavor() {
  local saved="" t rc
  if [ -f "$MANIFEST" ]; then saved="$(awk -F '\t' '$1 == "meta" && $3 == "flavor" {print $4}' "$MANIFEST")"; fi
  if [ -z "$saved" ]; then # 没有记录时，看看已启用的是哪个
    for t in kitty ghostty delta vim neovim; do
      rc="$(rc_of "$t")"
      if [ "$(block_state "$rc")" = ok ] && block_body "$rc" | grep -iE 'paper|light' >/dev/null; then saved=paper; fi
    done
  fi
  if [ -z "$FLAVOR" ]; then
    FLAVOR="${saved:-ink}"
    if [ "$FLAVOR" = paper ]; then echo "沿用上次选的浅色版（换回深色用 --ink）"; fi
  fi
  if [ "$DRY" -eq 0 ]; then rec_put meta - flavor "$FLAVOR" -; fi
}

do_install() {
  local t src dest can="" active="" bad
  init_state
  pick_flavor
  if [ "$DRY" -eq 0 ] && [ -n "${ZSH_CUSTOM:-}" ] && contains "${WANT[*]}" oh-my-zsh; then rec_put meta - zsh_custom "$ZSH_CUSTOM" -; fi
  for t in "${WANT[@]}"; do
    echo "$t"
    bad=0
    while IFS="$TAB" read -r src dest; do
      if [ -n "$src" ]; then install_file "$t" "$src" "$dest" || { FAILED=1; bad=1; }; fi
    done <<EOF
$(files_of "$t")
EOF
    if [ "$bad" -eq 1 ]; then # 主题文件没到位就启用，程序启动会报错
      if contains "$CAN_ENABLE" "$t"; then echo "  主题文件没有写成功，不启用 $t" >&2; fi
    elif ! contains "$CAN_ENABLE" "$t"; then HINTS+=("$(hint_of "$t")")
    elif is_enabled "$t"; then active="$active $t"
    else can="$can $t"; fi
  done
  FINISHED=1 # 文件已就位，后面取消也不算出错

  if [ "$ENABLE" = ask ]; then
    ENABLE=no
    if [ -n "$can" ] && [ "$DRY" -eq 0 ] && [ -t 0 ] && [ -t 1 ]; then
      local answer=""
      printf '\n要自动启用这些吗：%s\n会在它们的配置文件末尾加几行带标记的内容，改之前先备份，卸载时去掉。[y/N] ' "${can# }"
      read -r answer || true
      case "$answer" in [yY]*) ENABLE=yes ;; esac
    fi
  fi
  echo
  if [ "$ENABLE" = yes ]; then can="$active$can"; else
    for t in $active; do # 已启用的跟着更新；明确写了 --no-enable 就不碰
      [ "$KEEP_RC" -eq 0 ] || break
      if [ "$(block_body "$(rc_of "$t")")" = "$(lines_of "$t" "$(field "$(rec_find block "$(rc_of "$t")")" 5)")" ]; then continue; fi
      enable_target "$t" || FAILED=1
    done
    if [ -n "$active" ]; then echo "已启用：${active# }"; fi
  fi
  if [ -n "$can" ]; then
    if [ "$ENABLE" = yes ]; then
      echo "启用"
      for t in $can; do enable_target "$t" || FAILED=1; done
      if contains "$can" delta && has git && ! git config --get core.pager 2>/dev/null | grep -q delta; then
        HINTS+=("delta：Git 还没有使用 delta，运行  git config --global core.pager delta")
      fi
    else
      echo "还没有启用：${can# }"
      if [ "$GIVEN" -eq 1 ]; then t="$can"; else t=""; fi
      echo "运行 $CMD$t --enable 自动启用，或把下面的内容加到对应文件末尾："
      for t in $can; do
        echo "  $(short "$(rc_of "$t")")"
        lines_of "$t" | sed 's/^/      /'
      done
    fi
  fi

  if [ ${#HINTS[@]} -gt 0 ]; then
    printf '\n还需要你动手的：\n'
    for t in "${HINTS[@]}"; do echo "  • $t"; done
  fi
  if [ "$SAVED" -eq 1 ]; then
    if [ "$DRY" -eq 1 ]; then printf '\n有文件会被替换或修改，实际运行时会先备份。\n'
    else printf '\n备份在 %s\n' "$(short "$BACKUP")"; fi
  fi
  if [ "$WINDOWS" -eq 0 ] && grep -qi microsoft /proc/version 2>/dev/null && has wslpath; then
    printf '\n检测到 WSL。Windows Terminal 和 Windows 版 Warp 的配色要另外装，运行：\n  %s --windows-only\n' "$CMD"
  fi
}

# ---------- 卸载 ----------

remove_file() { # remove_file <路径> <哈希> <备份>
  local path="$1" want="$2" backup="$3"
  if [ -d "$path" ] && [ ! -L "$path" ]; then
    echo "  $(short "$path") 现在是一个目录，没有改动" >&2
    return 1
  fi
  if [ "$backup" = "=" ]; then
    if exists "$path"; then echo "  保留（安装前就有）  $(short "$path")"; fi
    return 0
  fi
  if [ "$backup" != - ] && ! exists "$backup"; then
    # 现在这份不是我们写的：上次卸载刚放回原文件就中断了，或是你自己的版本
    if [ -f "$path" ] && [ "$(hash_of "$path")" != "$want" ]; then
      echo "  保留（不是松烟写的内容）  $(short "$path")"
      return 0
    fi
    echo "  原文件的备份不见了，没有改动  $(short "$path")（备份应在 $(short "$backup")）" >&2
    return 1
  fi
  if exists "$path" && { [ ! -f "$path" ] || [ "$(hash_of "$path")" != "$want" ]; }; then
    if [ "$DRY" -eq 0 ] && ! save_copy "$path" >/dev/null; then
      echo "  你改过这个文件，但备份失败，没有删除  $(short "$path")" >&2
      return 1
    fi
    echo "  你改过这个文件，已存进备份  $(short "$path")"
    SAVED=1
  fi
  if [ "$backup" != - ]; then
    if [ "$DRY" -eq 0 ]; then
      mkdir -p "$(dirname "$path")" || return 1
      mv -f "$backup" "$path" || return 1
    fi
    echo "  还原原文件  $(short "$path")"
  elif exists "$path"; then
    if [ "$DRY" -eq 0 ]; then rm -f -- "$path" || return 1; fi
    echo "  删除  $(short "$path")"
  fi
  if [ "$DRY" -eq 0 ]; then rm -f -- "$path.pinesoot-tmp"; fi
}

remove_block() { # remove_block <目标> <路径> <哈希> <备份>
  local target="$1" path="$2" want="$3" backup="$4" tmp="$STATE/block.tmp"
  case "$(block_state "$path")" in
    bad)
      echo "  $(short "$path") 里的标记不成对，没有改动，请手动检查" >&2
      return 1 ;;
    ok)
      if [ ! -w "$path" ]; then
        echo "  $(short "$path") 是只读的，没有改动" >&2
        return 1
      fi
      if [ "$DRY" -eq 1 ]; then echo "  去掉启用内容  $(short "$path")"; return 0; fi
      if block_modified "$target" "$path" "$want"; then
        if ! save_copy "$(real_path "$path")" >/dev/null; then
          echo "  标记里有你改过的内容，但备份失败，没有改动  $(short "$path")" >&2
          return 1
        fi
        echo "  标记里有你改过的内容，已备份  $(short "$path")"
      fi
      strip_block "$path" >"$tmp" || { rm -f -- "$tmp"; echo "  处理失败，没有改动  $(short "$path")" >&2; return 1; }
      if [ "$backup" = new ] && [ ! -s "$tmp" ]; then rm -f -- "$path" || return 1
      else
        local code=0
        replace_content "$path" "$tmp" || code=$?
        if [ "$code" -ne 0 ]; then
          rm -f -- "$tmp"
          if [ "$code" -eq 1 ]; then echo "  写入失败，没有改动  $(short "$path")" >&2; fi
          return 1
        fi
      fi
      rm -f -- "$tmp"
      echo "  去掉启用内容  $(short "$path")" ;;
  esac
  [ "$DRY" -eq 0 ] || return 0
  rm -f -- "$(real_path "$path").pinesoot-tmp" # 上次写到一半被强制结束时留下的
  # 和原文件完全一致时，备份就不需要了；否则留着
  case "$backup" in
    new | -) ;;
    *) if [ -f "$backup" ] && [ -f "$path" ] && cmp -s "$path" "$backup"; then rm -f -- "$backup"; fi ;;
  esac
}

# 没有记录、但配置里有标记的（例如配置从别的电脑同步过来），也能卸载
orphan_blocks() {
  local t rc p known
  for t in $CAN_ENABLE; do
    if [ ${#WANT[@]} -gt 0 ] && ! contains "${WANT[*]}" "$t"; then continue; fi
    rc="$(rc_of "$t")"
    known="$(rec_find block "$rc")"
    if [ -z "$known" ] && [ -f "$MANIFEST" ]; then # 同一个文件的另一个路径，已经有记录
      while IFS= read -r p; do
        if [ -n "$p" ] && [ "$rc" -ef "$p" ]; then known=1; fi
      done <<EOF
$(awk -F '\t' '$1 == "block" {print $3}' "$MANIFEST")
EOF
    fi
    if [ -z "$known" ] && [ "$(block_state "$rc")" != none ]; then
      printf 'block\t%s\t%s\t-\t-\n' "$t" "$rc"
    fi
  done
}

do_uninstall() {
  local type target path hash backup list orphans n=0 dirs keep=0 held=""
  orphans="$(orphan_blocks)"
  if [ ! -f "$MANIFEST" ]; then
    if [ -z "$orphans" ]; then echo "没有找到安装记录，不需要卸载。"; return 0; fi
    init_state
  fi
  # 只有 meta 或是空的：安装刚开始就中断，或者记录被清空了
  local empty=0
  if [ -f "$MANIFEST" ] && ! grep -v "^meta$TAB" "$MANIFEST" | grep . >/dev/null; then empty=1; fi
  if [ "$empty" -eq 1 ] && [ -z "$orphans" ] && [ ! -d "$STATE/backups" ]; then
    if [ "$DRY" -eq 0 ]; then rm -f -- "$MANIFEST" "$MANIFEST.tmp"; rmdir -- "$STATE" 2>/dev/null || true; fi
    echo "上次安装没有写入任何内容，不需要卸载。"
    return 0
  fi
  if { [ "$empty" -eq 1 ] && [ -d "$STATE/backups" ]; } ||
    { [ "$empty" -eq 0 ] && [ -f "$MANIFEST" ] && ! grep -E "^(dir|file|block)$TAB" "$MANIFEST" >/dev/null; }; then
    echo "安装记录损坏或是空的：$(short "$MANIFEST")" >&2
    echo "请把它移走，重新运行 $CMD 重建记录，再卸载。你的原文件如有备份，在 $(short "$STATE/backups")，需要手动放回。" >&2
    return 1
  fi
  # 先去掉配置里的启用内容，再删它引用的文件。顺序反了，中途失败会让配置加载不了
  list="$orphans"
  if [ -f "$MANIFEST" ]; then list="$orphans
$(grep "^block$TAB" "$MANIFEST" || true)
$(grep "^file$TAB" "$MANIFEST" || true)"; fi
  while IFS="$TAB" read -r type target path hash backup; do
    [ -n "$type" ] || continue
    if [ ${#WANT[@]} -gt 0 ] && ! contains "${WANT[*]}" "$target"; then continue; fi
    case "$type" in
      file)
        n=$((n + 1))
        if contains "$held" "$target"; then
          echo "  先保留 $(short "$path")，$target 的配置还在用它" >&2
          continue
        fi
        if ! remove_file "$path" "$hash" "$backup"; then FAILED=1
        elif [ "$DRY" -eq 0 ]; then rec_del file "$path" || FAILED=1; fi ;;
      block)
        n=$((n + 1))
        if ! remove_block "$target" "$path" "$hash" "$backup"; then FAILED=1; held="$held $target"
        elif [ "$DRY" -eq 0 ]; then rec_del block "$path" || FAILED=1; fi ;;
    esac
  done <<EOF
$list
EOF
  if [ "$n" -eq 0 ] && [ ${#WANT[@]} -gt 0 ]; then echo "没有安装过：${WANT[*]}"; return 0; fi
  [ "$DRY" -eq 0 ] || return 0

  # 清掉用完的空备份目录，再删当初新建的空目录（先深后浅）
  rm -f -- "$STATE/block.tmp" "$STATE/hash.tmp" "$MANIFEST.tmp"
  if [ -d "$STATE/backups" ]; then find "$STATE/backups" -depth -type d -exec rmdir {} \; 2>/dev/null || true; fi
  dirs="$(awk -F '\t' '$1 == "dir" {print length($3) "\t" $3}' "$MANIFEST" | sort -rn | cut -f2-)"
  if ! grep -qE '^(file|block)' "$MANIFEST" && [ ! -d "$STATE/backups" ]; then rm -f -- "$MANIFEST"; else keep=1; fi
  while IFS= read -r path; do
    if [ -n "$path" ] && { [ ! -d "$path" ] || rmdir -- "$path" 2>/dev/null; } && [ "$keep" -eq 1 ]; then rec_del dir "$path"; fi
  done <<EOF
$dirs
EOF
  if [ "$FAILED" -eq 0 ] && [ -d "$STATE/backups" ] && ! grep -qE '^(file|block)' "$MANIFEST"; then
    echo
    echo "备份里还有内容（你改过的文件，或安装后又编辑过的配置原件）："
    find "$STATE/backups" \( -type f -o -type l \) | while IFS= read -r path; do echo "  $(short "$path")"; done
    echo "确认不需要后可以自行删除 $(short "$STATE")"
  fi
  if [ "$FAILED" -eq 1 ]; then
    echo "有几项没能还原，原因见上面。安装记录还在，处理后可以再运行一次 --uninstall。" >&2
    return 1
  fi
  echo "卸载完成。"
}

# ---------- 查看 ----------

do_status() {
  local type target path hash backup src dest now n=0
  if [ ! -f "$MANIFEST" ]; then echo "还没有安装。"; return 0; fi
  while IFS="$TAB" read -r type target path hash backup; do
    case "$type" in
      file)
        n=$((n + 1))
        now="正常"
        if ! exists "$path"; then now="缺失"
        elif [ ! -f "$path" ] || [ "$(hash_of "$path")" != "$hash" ]; then now="你改过"
        else
          while IFS="$TAB" read -r src dest; do
            if [ "$dest" = "$path" ] && [ -f "$ROOT/$src" ] && [ "$(hash_of "$ROOT/$src")" != "$hash" ]; then now="有更新"; fi
          done <<EOF
$(files_of "$target")
EOF
        fi
        case "$backup" in
          -) ;;
          =) now="${now}，安装前就有" ;;
          *) now="${now}，原文件有备份" ;;
        esac ;;
      block)
        n=$((n + 1))
        case "$(block_state "$path")" in
          ok) now="已启用" ;;
          none) now="启用内容被删掉了" ;;
          *) now="标记不成对" ;;
        esac ;;
      *) continue ;;
    esac
    echo "$target  $(short "$path")  [$now]"
  done <"$MANIFEST"
  if [ "$n" -eq 0 ]; then echo "还没有安装。"; fi
}

# ---------- Windows（从 WSL 里调用） ----------

run_windows() {
  local args=()
  if ! has powershell.exe || ! has wslpath; then
    echo "--windows 只能在 WSL 里用，而且要能运行 powershell.exe。" >&2
    return 1
  fi
  case "$MODE" in uninstall) args+=(-Uninstall) ;; status) args+=(-Status) ;; esac
  if [ "$DRY" -eq 1 ] && [ "$MODE" != status ]; then args+=(-WhatIf); fi
  echo "Windows"
  # Bypass 只对这一次运行有效
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$ROOT/install.ps1")" ${args[@]+"${args[@]}"} </dev/null
}

# ---------- 入口 ----------

while [ $# -gt 0 ]; do
  case "$1" in
    -e | --enable) ENABLE=yes ;;
    --no-enable) ENABLE=no; KEEP_RC=1 ;;
    --paper) FLAVOR=paper ;;
    --ink) FLAVOR=ink ;;
    --all) ALL=1 ;;
    --windows) WINDOWS=1 ;;
    --windows-only) WINDOWS=2 ;;
    -l | --list) MODE=list ;;
    -s | --status) MODE=status ;;
    -n | --dry-run) DRY=1 ;;
    -u | --uninstall) MODE=uninstall ;;
    -h | --help) usage; exit 0 ;;
    -*) echo "未知选项：$1" >&2; usage >&2; exit 2 ;;
    bat | fzf) GIVEN=1; echo "$1 不需要单独安装，由 zsh、bash、fish 的主题设置。" ;;
    *)
      GIVEN=1
      case "$1" in "" | *[[:space:]]*) echo "目标要分开写，例如：$CMD vim neovim" >&2; exit 2 ;; esac
      if contains "$TARGETS" "$1"; then WANT+=("$1"); else echo "不支持的目标：$1（用 --list 查看全部）" >&2; exit 2; fi ;;
  esac
  shift
done

if [ "$(id -u)" -eq 0 ] && [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != root ] && [ "$DRY" -eq 0 ]; then
  case "$MODE" in install | uninstall) die "不需要 sudo：主题只装在你自己的目录里。请直接运行 $CMD" ;; esac
fi

if [ "$WINDOWS" -ne 0 ] && [ "$MODE" != list ]; then
  if [ "$WINDOWS" -eq 2 ] && [ "$GIVEN" -eq 1 ]; then echo "--windows-only 总是处理 Windows 那边的全部内容，不能和目标一起用。" >&2; exit 2; fi
  if [ "$MODE" = uninstall ] && [ "$GIVEN" -eq 1 ]; then
    echo "Windows 那边只能全部卸载，不能只卸载几项。请分两次运行：先写目标，再单独用 --uninstall --windows-only。" >&2
    exit 2
  fi
  run_windows || { WIN_FAILED=1; echo "Windows 那边没有完成，原因见上面。" >&2; }
  if [ "$WINDOWS" -eq 2 ]; then exit "$WIN_FAILED"; fi
  printf '\nWSL\n'
fi

case "$MODE" in
  list)
    for t in $TARGETS; do if detected "$t"; then echo "✓ $t"; else echo "  $t"; fi; done
    exit 0 ;;
  status) do_status; exit "$WIN_FAILED" ;;
esac

if [ "$GIVEN" -eq 1 ] && [ ${#WANT[@]} -eq 0 ]; then exit "$WIN_FAILED"; fi

on_exit() {
  local code=$?
  if [ "$code" -ne 0 ] && [ "$FINISHED" -eq 0 ] && [ "$MODE" = install ] && [ -f "$MANIFEST" ]; then
    echo "安装中途停止。已完成的部分都有记录，运行 $CMD --uninstall 可以还原。" >&2
  fi
}
trap on_exit EXIT
trap 'echo; exit 130' INT
trap 'exit 143' TERM HUP

if [ "$MODE" = uninstall ]; then do_uninstall; exit "$WIN_FAILED"; fi

if [ ${#WANT[@]} -eq 0 ]; then
  for t in $TARGETS; do
    if [ "$ALL" -eq 1 ] || detected "$t"; then WANT+=("$t"); fi
  done
fi
if [ ${#WANT[@]} -eq 0 ]; then
  echo "没有检测到支持的程序。可以指定目标，例如：$CMD zsh"
  exit "$WIN_FAILED"
fi
do_install
if [ "$FAILED" -eq 1 ]; then
  echo "有几项没有完成，原因见上面。" >&2
  exit 1
fi
if [ "$WIN_FAILED" -eq 1 ]; then exit 1; fi
