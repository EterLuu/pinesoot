<h1 align="center">松烟 Pinesoot</h1>

<p align="center">为长时间使用终端而做的低刺激配色：中性灰底，颜色分得清，不刺眼。</p>
<p align="center"><b>简体中文</b> · <a href="README.en.md">English</a></p>

![Pinesoot Ink 预览](assets/preview-ink.svg)
![Pinesoot Paper 预览](assets/preview-paper.svg)

松烟是烧松木收集烟灰制成的墨。底色像墨，黄色像松脂，绿色像松针。

- **墨 Ink**：深色
- **纸 Paper**：浅色

## 快速开始

Linux、macOS、WSL：

```bash
curl -fsSL https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.sh | sh -s -- -e
```

它会检测已安装的程序，备份、安装并启用主题，不留下临时文件。去掉 `-e` 时会先问你要不要启用。

**用 WSL 的话**，加上 `--windows`，同时给 Windows Terminal 装配色：

```bash
curl -fsSL https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.sh | sh -s -- -e --windows
```

**只用 Windows、没有 WSL**，在 PowerShell 里运行：

```powershell
irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1 | iex
```

卸载并还原：

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/EterLuu/pinesoot/main/get.ps1))) -Uninstall
```

更新时重新运行同一条命令。Linux、macOS 和 WSL 上，把 `-e` 换成 `-u` 就是卸载并还原，换成 `-n` 只预览。

## 从仓库安装

克隆本仓库，然后在仓库目录里运行：

```bash
./install.sh -e          # 检测已安装的程序，安装主题并启用
```

想先看看再决定：

```bash
./install.sh -n          # 预览会做什么，不写任何文件
./install.sh             # 只放主题文件；在终端里运行时会问你要不要启用
./install.sh zsh warp    # 只装指定的几项
./install.sh -s          # 查看状态：是否正常、改过、有更新
./install.sh -u          # 卸载并还原；-u tmux 只卸载一项
./install.sh -e --paper  # 换成浅色版；换回深色用 --ink
./install.sh -e --windows  # 在 WSL 里同时处理 Windows 那边；只处理那边用 --windows-only
```

**更新**：`git pull && ./install.sh`。已经启用的会跟着更新，深浅沿用上次的选择。

Windows Terminal，以及 Windows 版的 Warp、Alacritty、WezTerm 和 PowerShell，在 PowerShell 里运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

Windows 脚本也支持 `-WhatIf`（预览）、`-Status`（状态）和 `-Uninstall`（卸载）。

### 会改动什么

- **默认只放主题文件。** 加 `-e` 才会修改配置，内容写在 `>>> pinesoot >>>` 和 `<<< pinesoot <<<` 两行标记之间。支持 zsh、bash、fish、Nushell、Kitty、Ghostty、delta、tmux、Vim、Neovim；其他程序会告诉你在哪里选。只读、标记不成对或以 `exec`、`return` 结尾的配置文件会跳过，并说明原因。
- **覆盖或修改之前先备份。** 备份在 `~/.local/state/pinesoot/backups`（Windows 是 `%LOCALAPPDATA%\Pinesoot\backups`）。
- **卸载会还原。** 原来的文件放回原处，标记里的内容去掉，新建的空目录删掉。你安装后自己加的配置会保留。
- **你改过的主题文件不会丢。** 更新或卸载前会先存进备份。

> **用 WSL 时两边都要装**：shell 的颜色在 WSL 里，色值在 Windows Terminal 里。`--windows` 会替你运行 `install.ps1`，其中的 `-ExecutionPolicy Bypass` 只对这一次运行有效，不会改变系统设置。

## 支持的程序

验证方式：**实测**是在真实程序里运行并检查过画面；**本体校验**是用程序自带的配置检查通过；**格式比对**是和现有主题文件逐项核对过字段，没有在程序里打开。

### 终端

| 程序 | 文件 | 验证 |
| --- | --- | --- |
| Windows Terminal | [`terminals/windows-terminal`](terminals/windows-terminal) | 官方 schema 校验 |
| Warp | [`terminals/warp`](terminals/warp) | 格式比对 |
| Kitty | [`terminals/kitty`](terminals/kitty) | 本体校验 |
| foot | [`terminals/foot`](terminals/foot) | 本体校验（1.26 以前用 `pinesoot-ink.ini` 或 `pinesoot-paper.ini`）；1.26 以上用 `pinesoot.ini`，仅格式比对 |
| Alacritty、WezTerm、Ghostty、Rio | [`terminals`](terminals) | 格式比对 |
| iTerm2、Konsole、Xfce 终端、Termux、VS Code 终端、PuTTY | [`terminals`](terminals) | 格式比对 |
| GNOME Terminal、Ptyxis、Tilix、Terminator、Xresources | [`terminals`](terminals) | 未验证 |

没有自动安装的终端，做法见 [`terminals/README.md`](terminals/README.md)。

### Shell

| 程序 | 文件 | 验证 |
| --- | --- | --- |
| zsh（含补全菜单、语法高亮、自动建议） | [`shells/zsh`](shells/zsh) | 实测 |
| oh-my-zsh（插件和提示符） | [`shells/oh-my-zsh`](shells/oh-my-zsh) | 实测 |
| fish | [`shells/fish`](shells/fish) | 实测（3.7） |
| bash | [`shells/bash`](shells/bash) | 实测 |
| Nushell | [`shells/nushell`](shells/nushell) | 实测（0.118） |
| Starship | [`shells/starship`](shells/starship) | 实测（1.28） |
| PowerShell | [`shells/powershell`](shells/powershell) | 7.0 加载通过，未在 Windows 上看过画面 |

### 工具

| 程序 | 文件 | 验证 |
| --- | --- | --- |
| ls、tree、eza、fzf、bat | 由 shell 脚本设置 | 实测 |
| delta、tmux | [`tools`](tools) | 实测 |
| Vim、Neovim | [`tools/vim`](tools/vim) | 实测 |
| lazygit、btop、Zellij | [`tools`](tools) | 未验证 |
| Codex、Claude Code | [`agents`](agents) | 按源码和官方文档编写，未实测 |
| Antigravity CLI（1.6.1 以上） | [`agents/antigravity`](agents/antigravity) | 字段按官方文档核对，未实测 |
| Antigravity 桌面版 | [`app-prompt.md`](agents/antigravity/app-prompt.md) | 提供生成用的提示词，未实测 |

## 插件管理器

仓库根目录有 `pinesoot.plugin.zsh`，可以直接当 zsh 插件用：

```zsh
# oh-my-zsh
git clone https://github.com/EterLuu/pinesoot "${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins/pinesoot"
plugins=(... pinesoot)

# zinit
zinit light EterLuu/pinesoot

# antidote：在 .zsh_plugins.txt 里加
EterLuu/pinesoot
```

**Powerlevel10k**：运行 `p10k configure`，在 Prompt Colors 选 **8 colors**，它就会跟随终端配色。

## Antigravity CLI

`./install.sh antigravity` 会放好两个主题，然后输入 `/theme`，选 Pinesoot Ink 或 Pinesoot Paper。

想随终端的深浅自动切换，在 `~/.gemini/antigravity-cli/settings.json` 里合并：

```json
{
  "colorScheme": "adaptive",
  "darkColorScheme": "Pinesoot Ink",
  "lightColorScheme": "Pinesoot Paper"
}
```

**行内代码的颜色**：Antigravity 没有单独的字段。用默认的 `terminal` 配色时，它是终端的 `brightBlue`，和链接的蓝比较接近；用 Pinesoot 主题时，据用户报告它和 `accent` 同色（官方文档没有说明），这里设成了绿，和链接分得开。想换颜色就改主题文件里的 `accent`。

1.6.1 以前的版本不支持自定义主题，用默认的 `terminal` 配色跟随终端即可。

## 设计取舍

- **颜色只在终端里定义一次。** shell 和大多数工具只引用 16 色编号，所以切换深浅版本时不用改它们。
- **对比度有上下限。** 正文 7:1 到 13:1，彩色字放在背景上不低于 4.5:1。由测试保证。放在 diff 的底色上时会低一些，最低约 3.4:1。
- **颜色之间要分得清。** 测试会检查六种基本彩色两两之间、以及它们和正文的感知色差，避免为了柔和把所有颜色调成一样。亮色和对应的基本色本来就是同一色系，不在检查范围内。
- **没有紫色。** `magenta` 的位置是橙色。

完整色值见 [`docs/palette.md`](docs/palette.md)，设计过程和依据见 [`docs/design.md`](docs/design.md)。

## 已知限制

- Windows Terminal 会把「变暗」文字的亮度减半，深色版里正文颜色的“变暗”字对比度只有约 2.8:1。浅色版相反，“变暗”的字会比正文更黑。
- Codex 的子代理路径和部分快捷键提示用的是程序写死的亮蓝，主题改不了。
- 自定义了 `ZSH_CUSTOM` 却没有 `export` 时，安装脚本读不到它。第一次这样运行：`ZSH_CUSTOM=你的目录 ./install.sh oh-my-zsh`，之后更新会记住这个位置。
- fish 3.x 补全菜单选中行的括号颜色由 fish 决定，会偏淡；4.x 正常。
- delta 主题固定输出真彩色。终端完全不支持真彩时（如 macOS 自带的“终端”旧版），请去掉主题文件里的 `true-color` 那一行。

## 开发

所有主题文件都由 [`palette.json`](palette.json) 生成，不要手动改。需要 Node.js 18 以上，没有其他依赖。

```bash
npm run tweak   # 边改边看：保存 palette.json，当前终端立刻换色（浅色版加 -- paper）
npm run build   # 重新生成全部主题文件
npm test        # 对比度、色差、shell 和安装测试
```

**微调颜色**：运行 `npm run tweak`，在编辑器里改 `palette.json`，满意后运行 `npm run build && npm test`，再重新安装。

添加新程序见 [`CONTRIBUTING.md`](CONTRIBUTING.md)。

## 许可证

[MIT](LICENSE)。第三方说明见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。
