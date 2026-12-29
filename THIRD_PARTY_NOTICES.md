# 第三方说明

松烟的色值、生成脚本、安装脚本、提示符和文档都是为本项目编写的，以 [MIT](LICENSE) 许可发布。仓库里不包含字体、图片、图标或其他项目的源代码。

## 使用的公开算法

- **Oklab 色彩空间**，作者 Björn Ottosson：<https://bottosson.github.io/posts/oklab/>。`scripts/lib.mjs` 用它的转换矩阵计算色差。作者把参考实现放入公有领域，并可选择按 MIT 许可使用：Copyright (c) 2020 Björn Ottosson。
- **WCAG 2.x 相对亮度与对比度公式**，W3C：<https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio>。这里只实现了公式，没有收录标准原文。

## 参考过的项目

编写时对照了下面这些项目公开的配置格式和字段名，以保证文件能被程序识别。没有复制它们的代码、注释或配色。

- [iTerm2-Color-Schemes](https://github.com/mbadolato/iTerm2-Color-Schemes)（MIT）
- [Catppuccin](https://github.com/catppuccin/catppuccin)（MIT）
- [Tokyo Night](https://github.com/folke/tokyonight.nvim)（Apache-2.0）
- [Oh My Zsh](https://github.com/ohmyzsh/ohmyzsh)（MIT）：提示符使用了它提供的 `git_prompt_info` 接口
- [Warp themes](https://github.com/warpdotdev/themes)（Apache-2.0）

## 商标

文中出现的产品名称（如 Windows Terminal、Warp、Codex、Claude Code、Antigravity）属于各自的所有者，只用来说明兼容性。本项目与它们没有隶属关系，也没有得到它们的认可。
