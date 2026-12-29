# 参与贡献

## 添加一个新程序

1. 在 `scripts/ports/` 里找到对应的文件：终端放 `terminals.mjs`，shell 放 `shells.mjs`，其他放 `tools.mjs`。
2. 写一个生成函数，返回 `{ '仓库内路径': '文件内容' }`，并加进文件末尾的导出。
3. 需要安装的话，在 `install.sh` 的 `TARGETS` 和 `files_of` 里各加一条；能用一两行配置启用的，再加进 `CAN_ENABLE`、`rc_of` 和 `lines_of`，否则在 `hint_of` 里写明怎么启用。
4. 运行 `npm run build && npm test`。
5. 在 README 的表格里加一行，如实写明验证方式。没在程序里打开过就写「格式比对」或「未验证」。

shell 和工具请优先使用 16 色编号，只有程序不支持时才写具体色值。

## 改颜色

只改 `palette.json`。运行 `npm run tweak` 可以边改边看，满意后 `npm run build`。`npm run tweak` 和测试用同一套规则（`scripts/lib.mjs` 里的 `check`）检查对比度和色差。提交时请附上改动前后的截图。

除了 `terminals/README.md`，不要手动修改 `terminals/`、`shells/`、`tools/`、`agents/`、`assets/` 和 `docs/palette.md`，它们会被覆盖。
