// Exportiert die Spielfiguren (inkl. bemalter Gesichter/Stoffe) als .glb für den Godot-Test.
// Wird von scripts/export-godot-chars.cjs im Browser ausgeführt.
import * as THREE from 'three';
import { GLTFExporter } from 'three/examples/jsm/exporters/GLTFExporter.js';
import { loadModels } from '../src/rig.js';
import { makeFilch, makeChar, makeCat, makePeeves } from '../src/characters.js';
import { PERCY, BOMBER } from '../src/roster.js';
import { randomStudent } from '../src/crowd.js';

function nameParts(o) {
  const u = o.userData;
  if (u.kind === 'cat') {
    u.body.name = 'body'; u.head.name = 'head';
    ['legFL', 'legFR', 'legBL', 'legBR'].forEach((n, i) => { if (u.legs[i]) u.legs[i].name = n; });
    u.tail.forEach((s, i) => (s.name = 'tail' + i));
  }
  if (u.kind === 'peeves') for (const k of ['body', 'head', 'armL', 'armR', 'legL', 'legR']) u[k].name = k;
}

let ready = null;
window.exportNames = () => ['filch', 'cat', 'peeves', 'percy', 'bomber', 'mum', 'kid1', 'kid2', 'kid3', 'kid4'];
window.exportOne = async (only) => {
  ready = ready || loadModels();
  await ready;
  let rnd = 4242;
  const rand = () => ((rnd = (rnd * 16807) % 2147483647) / 2147483647);
  const list = {
    filch: () => makeFilch(),
    cat: () => makeCat(),
    peeves: () => makePeeves(),
    percy: () => makeChar(PERCY),
    bomber: () => makeChar(BOMBER),
    mum: () => makeChar({ base: 'adult', female: true, head: 'f', hairStyle: 'bun', hair: '#5a3a2a', robe: '#3a4a6a', lining: '#2a3450', seed: 601, smile: 0.4 }),
    kid1: () => makeChar(randomStudent(rand, { scale: 0.88 })),
    kid2: () => makeChar(randomStudent(rand, { scale: 0.92 })),
    kid3: () => makeChar(randomStudent(rand)),
    kid4: () => makeChar(randomStudent(rand)),
  };
  const out = {};
  const ex = new GLTFExporter();
  for (const [k, mk] of Object.entries(list)) {
    if (k !== only) continue;
    const o = mk();
    o.name = k;
    nameParts(o);
    // Laterne/Mopp: nur die Laterne exportieren
    if (o.userData.mop) o.userData.mop.visible = false;
    if (o.userData.lanternLight) o.userData.lanternLight.parent.remove(o.userData.lanternLight);
    o.traverse((n) => { n.userData = {}; });
    // komprimierte (quantisierte) Vertex-Daten in normale Float-Werte umwandeln – Godot kennt KHR_mesh_quantization nicht
    o.traverse((n) => {
      if (!n.geometry) return;
      for (const name of ['position', 'normal', 'uv', 'uv1', 'tangent', 'color']) {
        const at = n.geometry.attributes[name];
        if (!at || (at.array instanceof Float32Array && !at.isInterleavedBufferAttribute)) continue;
        const f = new Float32Array(at.count * at.itemSize);
        for (let i = 0; i < at.count; i++) for (let c = 0; c < at.itemSize; c++) f[i * at.itemSize + c] = at.getComponent ? at.getComponent(i, c) : [at.getX(i), at.getY(i), at.getZ(i), at.getW(i)][c];
        n.geometry.setAttribute(name, new THREE.BufferAttribute(f, at.itemSize));
      }
    });
    const sc = new THREE.Scene(); sc.add(o); o.updateMatrixWorld(true);
    const buf = await ex.parseAsync(o, { binary: true, onlyVisible: true, maxTextureSize: 1024 });
    let s = ''; const b = new Uint8Array(buf); for (let i = 0; i < b.length; i += 0x8000) s += String.fromCharCode.apply(null, b.subarray(i, i + 0x8000));
    out[k] = btoa(s);
  }
  return out[only];
};
