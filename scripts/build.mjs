#!/usr/bin/env node
// 从 palette.json 生成全部主题文件
//   node scripts/build.mjs           写入
//   node scripts/build.mjs --check   只检查生成结果是否与仓库一致（CI 使用）
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { ROOT } from './lib.mjs';
import terminals from './ports/terminals.mjs';
import shells from './ports/shells.mjs';
import tools from './ports/tools.mjs';
import preview from './ports/preview.mjs';
import docs from './ports/docs.mjs';

const DIRS = ['terminals', 'shells', 'tools', 'agents', 'assets'];
const BY_HAND = ['terminals/README.md'];

export const files = { ...terminals, ...shells, ...tools, ...preview, ...docs };

if (process.argv[1]?.endsWith('build.mjs')) {
  const check = process.argv.includes('--check');
  const stale = [];
  for (const [path, body] of Object.entries(files)) {
    const full = join(ROOT, path);
    if (check) {
      if (!existsSync(full) || readFileSync(full, 'utf8') !== body) stale.push(path);
    } else {
      mkdirSync(dirname(full), { recursive: true });
      writeFileSync(full, body);
    }
  }
  // 改名或删掉某个程序后，旧文件会留在仓库里，还可能继续被安装
  const extra = DIRS.flatMap((d) => readdirSync(join(ROOT, d), { recursive: true, withFileTypes: true })
    .filter((e) => e.isFile()).map((e) => relative(ROOT, join(e.parentPath ?? e.path, e.name)).replaceAll('\\', '/')))
    .filter((p) => !(p in files) && !BY_HAND.includes(p) && !p.split('/').pop().startsWith('.'));
  if (extra.length) {
    console.error(`这些文件不是由 palette.json 生成的，如果是改名留下的请删掉：\n  ${extra.join('\n  ')}`);
    if (check) process.exit(1);
  }
  if (stale.length) {
    console.error(`这些文件和 palette.json 不一致，请运行 npm run build：\n  ${stale.join('\n  ')}`);
    process.exit(1);
  }
  console.log(check ? `一致：${Object.keys(files).length} 个文件` : `已生成 ${Object.keys(files).length} 个文件`);
}
