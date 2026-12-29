#!/usr/bin/env bash
# 一键安装脚本测试：用本地打的包代替 GitHub，走一遍 curl | sh
set -euo pipefail
cd "$(dirname "$0")/.."

TMP="$(mktemp -d)"
trap 'rm -rf -- "${TMP:?}"' EXIT
fail() { echo "✗ $1" >&2; exit 1; }
ok() { echo "✓ $1"; }

tar -czf "$TMP/repo.tar.gz" --exclude=.git --exclude=node_modules -C "$(dirname "$PWD")" "$(basename "$PWD")"
H="$TMP/home"; mkdir -p "$H" "$TMP/tmp"
printf 'export A=1\n' >"$H/.zshrc"; before="$(cksum <"$H/.zshrc")"
get() { # get <包的地址> [参数...]
  local url="$1"; shift
  curl -fsSL "file://$PWD/get.sh" | env -i HOME="$H" PATH="$PATH" TMPDIR="$TMP/tmp" PINESOOT_URL="$url" sh -s -- "$@"
}

out="$(get "file://$TMP/repo.tar.gz" zsh)"
grep -q pinesoot "$H/.zshrc" && fail "没有加 -e 却改了配置"
case "$out" in *"/main/get.sh | PINESOOT_URL='file://$TMP/repo.tar.gz' sh -s -- zsh --enable"*) ;; *) fail "提示里的命令不对" ;; esac
get "file://$TMP/repo.tar.gz" zsh -e >/dev/null
grep -q '>>> pinesoot' "$H/.zshrc" || fail "没有启用"
[ -z "$(ls -A "$TMP/tmp")" ] || fail "临时目录没有删掉"
get "file://$TMP/repo.tar.gz" -u >/dev/null
clean() { [ "$(cksum <"$H/.zshrc")" = "$before" ] && [ "$(find "$H" -mindepth 1)" = "$H/.zshrc" ] && [ -z "$(ls -A "$TMP/tmp")" ]; }
clean || fail "没有完全还原"
ok "一键安装：安装、启用、卸载，不留下任何东西"

# shellcheck disable=SC2016 # 变量由里面的 sh 展开
out="$(PATH="$PATH" env PINESOOT_REF="fix/a&b#1" sh -c 'curl -fsSL "file://$1/get.sh" | env -i HOME="$2" PATH="$PATH" PINESOOT_REF="$PINESOOT_REF" PINESOOT_URL="$3" sh -s -- --help' _ "$PWD" "$H" "file://$TMP/repo.tar.gz")"
case "$out" in *"/fix/a&b#1/get.sh' | PINESOOT_REF='fix/a&b#1' PINESOOT_URL="*) ;; *) fail "没有带上指定的分支：$out" ;; esac
ok "一键安装：提示的命令带上你指定的分支和镜像"

if get "file://$TMP/none.tar.gz" zsh 2>/dev/null; then fail "下载失败时应报错"; fi
echo '<html>' >"$TMP/bad.tar.gz"
if get "file://$TMP/bad.tar.gz" zsh 2>/dev/null; then fail "内容不对时应报错"; fi
clean || fail "失败后留下了文件"
ok "一键安装：下载失败或内容不对时，什么都不改"

# 传到一半断开：不能执行半个脚本
head -c 1500 get.sh | env -i HOME="$H" PATH="$PATH" sh >/dev/null 2>&1 || true
clean || fail "执行了不完整的脚本"
ok "一键安装：脚本没下载完时不会执行"
