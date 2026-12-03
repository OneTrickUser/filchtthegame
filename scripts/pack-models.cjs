// Komprimiert die Blender-Modelle (assets/*.glb) nach assets/packed/ (meshopt).
// Positionen bleiben Fließkommazahlen (der Umhang wird per Code bewegt), Knotennamen bleiben erhalten.
const { execFileSync } = require('child_process');
const path = require('path'), fs = require('fs');
const root = path.join(__dirname, '..');
const bin = path.join(root, 'node_modules', '.bin', process.platform === 'win32' ? 'gltfpack.cmd' : 'gltfpack');
fs.mkdirSync(path.join(root, 'assets', 'packed'), { recursive: true });
for (const f of ['student', 'adult', 'elf', 'filch']) {
  const i = path.join(root, 'assets', f + '.glb'), o = path.join(root, 'assets', 'packed', f + '.glb');
  execFileSync(bin, ['-i', i, '-o', o, '-cc', '-kn', '-km', '-ke', '-kv', '-vpf', '-vtf', '-vn', '12'], { stdio: 'inherit', shell: process.platform === 'win32' });
  console.log(f, (fs.statSync(i).size / 1e6).toFixed(1) + ' MB ->', (fs.statSync(o).size / 1e6).toFixed(2) + ' MB');
}
