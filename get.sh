#!/bin/sh
# Pinesoot 松烟 一键安装：下载仓库到临时目录，运行 install.sh，然后删掉临时目录。
#
#   curl -fsSL https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.sh | sh -s -- -e
#
# 后面的参数原样传给 install.sh。更新时重新运行同一条命令，卸载用 -u。
# 需要时在 sh 前面加：
#   PINESOOT_REF=分支或标签    默认 main
#   PINESOOT_URL=https://...   换成镜像的 tar.gz 地址
set -eu

die() { echo "$1" >&2; exit 1; }
quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }

# 写成函数，最后一行才调用：下载到一半断开时不会执行半个脚本
main() {
  repo="EterLuu/pinesoot"
  ref="${PINESOOT_REF:-main}"
  url="${PINESOOT_URL:-https://github.com/$repo/archive/$ref.tar.gz}"
  case "$url" in https://github.com/OWNER/*) die "get.sh 里的 OWNER 还没有换成仓库所有者。" ;; esac
  for c in curl tar bash mktemp; do
    command -v "$c" >/dev/null 2>&1 || die "缺少 ${c}，请先安装。"
  done

  tmp="$(mktemp -d)"
  trap 'rm -rf -- "${tmp:?}"' EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM HUP

  curl -fsSL "$url" -o "$tmp/pinesoot.tar.gz" || die "下载失败：$url"
  mkdir "$tmp/pinesoot"
  tar -xzf "$tmp/pinesoot.tar.gz" -C "$tmp/pinesoot" --strip-components=1 || die "解压失败：$url"
  [ -f "$tmp/pinesoot/install.sh" ] || die "下载的内容不对：$url"

  # 提示里的命令也换成这一条，因为临时目录马上会删掉
  vars=""
  if [ -n "${PINESOOT_REF:-}" ]; then vars="PINESOOT_REF=$(quote "$PINESOOT_REF") "; fi
  if [ -n "${PINESOOT_URL:-}" ]; then vars="${vars}PINESOOT_URL=$(quote "$PINESOOT_URL") "; fi
  raw="https://raw.githubusercontent.com/$repo/$ref/get.sh"
  if [ -n "${PINESOOT_REF:-}" ]; then raw="$(quote "$raw")"; fi
  PINESOOT_CMD="curl -fsSL $raw | ${vars}sh -s --"
  export PINESOOT_CMD
  # 标准输入是 curl 送来的脚本，询问要从终端读
  if [ -t 1 ] && (: </dev/tty) 2>/dev/null; then bash "$tmp/pinesoot/install.sh" "$@" </dev/tty
  else bash "$tmp/pinesoot/install.sh" "$@" </dev/null; fi
}

main "$@"
