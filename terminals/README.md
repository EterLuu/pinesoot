# 手动安装

`install.sh` 和 `install.ps1` 没有覆盖的终端，按下面的方法安装。以深色版为例，浅色版把 `ink` 换成 `paper`。

| 程序 | 做法 |
| --- | --- |
| iTerm2 | 双击 `iterm2/pinesoot-ink.itermcolors`，再到 Settings → Profiles → Colors → Color Presets 选择 |
| GNOME Terminal | 新建一个配置文件并复制它的 UUID，运行 `dconf load /org/gnome/terminal/legacy/profiles:/:UUID/ < gnome-terminal/pinesoot-ink.dconf` |
| Terminator | 把 `terminator/pinesoot-ink.config` 里 `[[Pinesoot Ink]]` 一段放进 `~/.config/terminator/config` 的 `[profiles]` 下 |
| Termux | 复制为 `~/.termux/colors.properties`，运行 `termux-reload-settings` |
| VS Code 终端 | 把 `vscode/pinesoot-ink.json` 的内容合并进 `settings.json` |
| Xresources | `xrdb -merge xresources/pinesoot-ink.Xresources` |
| PuTTY | 双击 `putty/pinesoot-ink.reg`，会新增一个名为 Pinesoot Ink 的会话 |

## Windows Terminal

- `fragment.json`：`install.ps1` 用的文件，通过官方扩展机制添加配色，不改 `settings.json`。
- `pinesoot-ink.json`、`pinesoot-paper.json`：单个配色，可以手动粘贴到 `settings.json` 的 `schemes` 里。
- `settings.example.json`：推荐设置的片段，包括随 Windows 深浅色自动切换，以及和配色一致的标签栏。请挑需要的合并，不要整份覆盖。
