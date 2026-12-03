// Exportiert die Schlosswelt (Hof, Korridor, Galerie-Raum) als .glb + Kollisions-/Licht-Daten als JSON für Godot.
import * as THREE from 'three';
import { GLTFExporter } from 'three/examples/jsm/exporters/GLTFExporter.js';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';
import { buildWorld, makeArmor } from '../src/world.js';

const b64 = (buf) => { let s = ''; const b = new Uint8Array(buf); for (let i = 0; i < b.length; i += 0x8000) s += String.fromCharCode.apply(null, b.subarray(i, i + 0x8000)); return btoa(s); };
const v3 = (v) => [+v.x.toFixed(4), +v.y.toFixed(4), +v.z.toFixed(4)];

function cleanForExport(root) {
  root.traverse((n) => { n.userData = {}; });
  root.traverse((n) => {
    if (!n.geometry) return;
    for (const name of ['position', 'normal', 'uv', 'uv1', 'tangent', 'color']) {
      const at = n.geometry.attributes[name];
      if (!at || (at.array instanceof Float32Array && !at.isInterleavedBufferAttribute)) continue;
      const f = new Float32Array(at.count * at.itemSize);
      for (let i = 0; i < at.count; i++) for (let c = 0; c < at.itemSize; c++) f[i * at.itemSize + c] = at.getComponent(i, c);
      n.geometry.setAttribute(name, new THREE.BufferAttribute(f, at.itemSize));
    }
  });
}

async function exportObj(o) {
  cleanForExport(o);
  const buf = await new GLTFExporter().parseAsync(o, { binary: true, onlyVisible: true, maxTextureSize: 1024 });
  return b64(buf);
}

window.exportWorld = async () => {
  const canvas = document.createElement('canvas'); canvas.width = canvas.height = 64;
  const renderer = new THREE.WebGLRenderer({ canvas });
  const scene = new THREE.Scene();
  const W = buildWorld(scene, renderer);
  const data = { colliders: W.colliders, sightBoxes: W.sightBoxes, spots: {}, lights: [], torches: [], armor: [], galleryDoor: W.galleryDoor, galleryRoom: W.galleryRoom, interiorZ: W.interiorZ, sunOffset: v3(W.sunOffset) };
  for (const [k, v] of Object.entries(W.spots)) data.spots[k] = v3(v);
  const remove = [];
  let addN = 0, waterN = 0;
  scene.traverse((o) => {
    if (o === W.sky) remove.push(o);
    else if (o.isLight) {
      if (o.isPointLight) data.lights.push({ p: v3(o.position), c: '#' + o.color.getHexString(), i: o.intensity, d: o.distance, decay: o.decay });
      if (o.isPointLight || o.isHemisphereLight || o.isDirectionalLight) remove.push(o);
    } else if (o.isSprite) {
      const add = o.material.blending === THREE.AdditiveBlending;
      if (add && o.scale.x < 1) data.torches.push(v3(o.position));
      remove.push(o);
    } else if (o.isMesh && o.material && o.material.blending === THREE.AdditiveBlending) {
      o.name = 'ADD_' + (addN++);
    } else if (o.isMesh && o.material && o.material.map && o.material.transparent && !o.material.alphaTest && o.material.isMeshBasicMaterial && o.position.y < 10 && o.geometry.parameters && o.geometry.parameters.width < 1) {
      o.name = 'WATER_' + (waterN++);
    }
  });
  // Bump-Maps (von Godot nicht unterstützt) in Normal-Maps umrechnen
  const nmCache = new Map();
  const toNormal = (tex) => {
    if (nmCache.has(tex)) return nmCache.get(tex);
    const img = tex.image, w = img.width, h = img.height;
    const c = document.createElement('canvas'); c.width = w; c.height = h;
    const x = c.getContext('2d'); x.drawImage(img, 0, 0);
    const src = x.getImageData(0, 0, w, h).data, out = x.createImageData(w, h), o = out.data;
    const H = (i, j) => src[(((j + h) % h) * w + ((i + w) % w)) * 4] / 255;
    const k = 3.0;
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
      const dx = (H(i + 1, j) - H(i - 1, j)) * k, dy = (H(i, j + 1) - H(i, j - 1)) * k;
      const L = Math.hypot(dx, dy, 1), q = (j * w + i) * 4;
      o[q] = (-dx / L * 0.5 + 0.5) * 255; o[q + 1] = (dy / L * 0.5 + 0.5) * 255; o[q + 2] = (1 / L * 0.5 + 0.5) * 255; o[q + 3] = 255;
    }
    x.putImageData(out, 0, 0);
    const t = new THREE.CanvasTexture(c);
    t.wrapS = tex.wrapS; t.wrapT = tex.wrapT; t.repeat.copy(tex.repeat);
    nmCache.set(tex, t);
    return t;
  };
  scene.traverse((o) => {
    if (!o.isMesh) return;
    for (const m of [].concat(o.material)) if (m.bumpMap && !m.normalMap) { m.normalMap = toNormal(m.bumpMap); m.bumpMap = null; }
  });
  let cloudN = 0;
  scene.traverse((o) => { if (o.isMesh && o.geometry.parameters && o.geometry.parameters.width === 160) o.name = 'CLOUD_' + (cloudN++); });
  // Rüstungen separat (werden im Spiel verändert)
  scene.traverse((o) => { if (o.isGroup && o.children.some((c) => c.name === 'helm')) { data.armor.push({ p: v3(o.position), r: o.rotation.y }); remove.push(o); } });
  remove.forEach((o) => o.parent && o.parent.remove(o));
  // InstancedMesh (Geländer) in normale Meshes umwandeln
  const inst = [];
  scene.traverse((o) => { if (o.isInstancedMesh) inst.push(o); });
  for (const im of inst) {
    const geos = [];
    const m4 = new THREE.Matrix4();
    for (let i = 0; i < im.count; i++) { im.getMatrixAt(i, m4); geos.push(im.geometry.clone().applyMatrix4(m4)); }
    const mesh = new THREE.Mesh(mergeGeometries(geos), im.material);
    im.parent.add(mesh); im.parent.remove(im);
  }
  const root = new THREE.Group(); root.name = 'World';
  while (scene.children.length) root.add(scene.children[0]);
  const worldGlb = await exportObj(root);
  // Rüstung mit benannten Teilen
  const armorGlb = await exportObj(makeArmor(W.M));
  return { worldGlb, armorGlb, json: JSON.stringify(data) };
};
