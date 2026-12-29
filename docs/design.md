# 设计说明

## 目标

长时间看终端时不累，同时一眼分得出目录、链接、错误和普通文字。这两个目标互相拉扯：颜色越淡越柔和，也越难分辨。

## 几条规则

1. **深色版的底色、正文和各级灰色都是纯中性灰（红绿蓝三个值相等）。** 只要带一点暖，铺满一屏就像蒙了黄滤镜；底色偏冷又会把正文衬得发黄。浅色版保留一点纸的暖色。
2. **正文不用纯白。** 深底上的纯白字会显得发光、发糊。深色版正文对比度约 10:1。
3. **彩色字拉开差别。** 用 Oklab 色差衡量：六种基本彩色和正文至少 0.10，两两之间至少 0.07；常夹在正文里的链接和行内代码，和正文至少 0.15。低于这个值时，动作词、行内代码会和正文混在一起。
4. **shell 不写死色值。** 只引用 16 色编号，色值由终端决定。
5. **`black` 只当淡淡的底色，不当选中色。** 它和背景几乎一样，浅色版里尤其看不见。选中的地方用黄底黑字，或者直接用选区色。
6. **不要指望终端自动修正对比度。** Windows Terminal 的 `adjustIndistinguishableColors` 会提亮暗色文字，让主次消失，建议设为 `never`。

## 踩过的坑

- `LS_COLORS` 里同一个键重复时，`ls` 用最后一条，zsh 补全用第一条。所以要先删旧条目再添加。
- 「所有人可写」的目录默认是蓝字绿底。两种颜色亮度接近时完全看不见，WSL 的 `/mnt/c` 下很常见。
- zsh 语法高亮插件默认用黑色写注释，在深色背景下看不见。
- `fzf --color=16` 用黑色画分隔线，也会看不见，需要单独指定。
- oh-my-zsh 在加载插件之后会重设补全菜单颜色，要用更具体的 `:completion:*:default` 才能保留选中项的颜色。

## 参考

- [WCAG 2.2：对比度（最低）](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum)
- [Material Design：深色主题](https://m2.material.io/design/color/dark-theme)
- [Nielsen Norman Group：深色模式与浅色模式](https://www.nngroup.com/articles/dark-mode/)
- 项目组织方式参考了 [Catppuccin](https://github.com/catppuccin/catppuccin) 和 [Tokyo Night](https://github.com/folke/tokyonight.nvim)；各终端的字段名对照了 [iTerm2-Color-Schemes](https://github.com/mbadolato/iTerm2-Color-Schemes)。没有复制它们的代码或配色，详见 [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md)。

配色不能代替休息。屏幕亮度接近环境光、每隔一段时间看看远处，比换任何主题都管用。
