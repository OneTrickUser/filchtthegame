// node scripts/export-godot-chars.cjs  →  godot/models/*.glb
const { execSync } = require('child_process');
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
(async () => {
  const tmp = path.join(require('os').tmpdir(), 'godot-export');
  fs.mkdirSync(tmp, { recursive: true });
  execSync(`npx esbuild scripts/export-godot-chars.js --bundle --format=iife --outfile=${tmp}/exp.js --loader:.glb=binary`, { stdio: 'inherit' });
  fs.writeFileSync(`${tmp}/index.html`, '<!doctype html><meta charset="utf-8"><script src="exp.js"></script>');
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const p = await b.newPage();
  p.on('pageerror', (e) => console.error('PAGEERR', e.message));
  await p.goto('file://' + tmp + '/index.html');
  await p.waitForTimeout(1500);
  p.on('crash', () => console.error('CRASH'));
  fs.mkdirSync('godot/models', { recursive: true });
  for (const k of await p.evaluate(() => window.exportNames())) {
    const v = await p.evaluate((k) => window.exportOne(k), k); fs.writeFileSync(`godot/models/${k}.glb`, Buffer.from(v, 'base64')); console.log(k, Math.round(Buffer.from(v, 'base64').length / 1024) + ' KB'); }
  await b.close();
})();
