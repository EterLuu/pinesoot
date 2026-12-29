# 更新记录

格式参考 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/)，版本号遵循[语义化版本](https://semver.org/lang/zh-CN/)。

## [0.2.0] - 2026-12-29

### 新增

- Antigravity CLI 原生主题，深浅各一份，支持自动切换；行内代码用绿，和链接分开
- Antigravity 桌面版的主题生成提示词
- 安装脚本：覆盖前备份、完整还原、`--enable` 自动启用、`--status` 查看状态、单独卸载某一项
- `get.sh`、`get.ps1`：用一条命令安装、更新或卸载
- `--windows`：在 WSL 里同时处理 Windows 那边
- `npm run tweak`：改 `palette.json` 时，当前终端实时换色
- `install.ps1`：备份、还原和 `-Status`
- 第三方说明 `THIRD_PARTY_NOTICES.md`
- 色板新增 `faint`：深色版里比次要文字更轻，对比度仍不低于 4.5:1；浅色版已经到下限，和次要文字相同

### 修复

- 安装时直接覆盖同名文件、卸载时删除用户改过的文件
- 用户在 bat、fzf 的配置文件里设过颜色时，不再覆盖
- fish 只安装不启用时，不再自动生效
- 深色版的底色、正文和各级灰色改成纯中性灰，原来都略微偏黄
- 深色版的正文压暗，青和亮青跟着加深，减少大段白字的刺眼感
- 深色版的蓝和亮蓝加深：原来和正文亮度太接近，链接和行内代码看久了累
- Rio 的 8 个亮色键名写错，全部没有生效
- Vim、Neovim 不开 `termguicolors` 时，看不出 diff 的新增行，浅色版看不见选区
- lazygit、fish、PowerShell 的选中项在浅色版里几乎看不见
- delta 在没有声明真彩的终端里，新增和删除的底色相同
- 去掉旧版 fzf 不认识的颜色名

## [0.1.0] - 2026-12-29

### 新增

- 两个版本：墨 Ink（深色）和纸 Paper（浅色）
- 19 种终端、7 种 shell 与提示符，以及常用命令行工具和编程助手的主题
- `install.sh` 与 `install.ps1`，支持预览和卸载
- 对比度、色差和 shell 加载测试
