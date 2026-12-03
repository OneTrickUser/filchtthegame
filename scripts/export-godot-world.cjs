// node scripts/export-godot-world.cjs  →  godot/world/castle.glb, armor.glb, castle.json
const { execSync } = require('child_process');
const fs = require('fs'), path = require('path');
const { chromium } = require('playwright');
(async () => {
  const tmp = path.join(require('os').tmpdir(), 'godot-export-world');
  fs.mkdirSync(tmp, { recursive: true });
  execSync(`npx esbuild scripts/export-godot-world.js --bundle --format=iife --outfile=${tmp}/exp.js --loader:.glb=binary`, { stdio: 'inherit' });
  fs.writeFileSync(`${tmp}/index.html`, '<!doctype html><meta charset="utf-8"><script src="exp.js"></script>');
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const p = await b.newPage();
  p.on('pageerror', (e) => console.error('PAGEERR', e.message));
  p.on('crash', () => console.error('CRASH'));
  await p.goto('file://' + tmp + '/index.html');
  await p.waitForTimeout(1000);
  const out = await p.evaluate(() => window.exportWorld());
  fs.mkdirSync('godot/world', { recursive: true });
  fs.writeFileSync('godot/world/castle.glb', Buffer.from(out.worldGlb, 'base64'));
  fs.writeFileSync('godot/world/armor.glb', Buffer.from(out.armorGlb, 'base64'));
  fs.writeFileSync('godot/world/castle.json', JSON.stringify(JSON.parse(out.json), null, 1));
  const j = JSON.parse(out.json);
  console.log('castle.glb', Math.round(fs.statSync('godot/world/castle.glb').size / 1024), 'KB; colliders', j.colliders.length, 'lights', j.lights.length, 'torches', j.torches.length, 'armor', j.armor.length);
  await b.close();
})();
