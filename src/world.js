// Level: Schlosshof + Korridor zu Filchs Büro
import * as THREE from 'three';
import * as TX from './textures.js';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';

export function worldUV(geo, s) {
  const p = geo.attributes.position, n = geo.attributes.normal, uv = geo.attributes.uv;
  for (let i = 0; i < p.count; i++) {
    const x = p.getX(i), y = p.getY(i), z = p.getZ(i);
    const nx = Math.abs(n.getX(i)), ny = Math.abs(n.getY(i)), nz = Math.abs(n.getZ(i));
    let u, v;
    if (ny >= nx && ny >= nz) { u = x; v = z; }
    else if (nx >= nz) { u = z; v = y; }
    else { u = x; v = y; }
    uv.setXY(i, u / s, v / s);
  }
  uv.needsUpdate = true;
}

function archPath(path, w, h, cx = 0) {
  const r = w / 2;
  path.moveTo(cx - r, 0);
  path.lineTo(cx - r, h - r);
  path.absarc(cx, h - r, r, Math.PI, 0, true);
  path.lineTo(cx + r, 0);
  path.lineTo(cx - r, 0);
  return path;
}

export function buildWorld(scene, renderer) {
  const W = {
    colliders: [], sightBoxes: [], camBlockers: [], updaters: [], spots: {},
    lights: [], interiorZ: -20.5,
  };

  // ---------- Materialien ----------
  const T = {
    sand: TX.blockTexture({ palette: ['#b8925f', '#c49d68', '#a9834f', '#caa673', '#b58a55', '#d0ad7a'], mortar: '#6e5d48', seed: 11, cracks: true }),
    grey: TX.blockTexture({ palette: ['#7d8580', '#8a918b', '#6f7873', '#949a92', '#7a8079'], mortar: '#3e423d', seed: 21, minW: 90, maxW: 180, cracks: true }),
    floor: TX.blockTexture({ palette: ['#9aa38f', '#a7ae98', '#8f9884', '#b0b49c', '#a19f88', '#9ca896'], mortar: '#5e6455', seed: 31, tiles: true, rowH: 64, gap: 2 }),
    floorIn: TX.blockTexture({ palette: ['#6d685e', '#77726a', '#625e56', '#807a70'], mortar: '#2e2c28', seed: 41, tiles: true, rowH: 128, gap: 3 }),
    roof: TX.blockTexture({ palette: ['#6a6080', '#776d8c', '#5d5470', '#837a96', '#6f6585'], mortar: '#352f40', seed: 51, rowH: 32, minW: 36, maxW: 52, gap: 2, noise: 20 }),
    trim: TX.blockTexture({ palette: ['#6e5235', '#7a5c3c', '#654a30'], mortar: '#3a2a1a', seed: 61, rowH: 128, minW: 200, maxW: 400 }),
    light: TX.blockTexture({ palette: ['#d6c09a', '#cfb68c', '#dcc7a2'], mortar: '#8a7a60', seed: 71, minW: 120, maxW: 200 }),
  };
  const mat = (t, scale, o = {}) => {
    const m = new THREE.MeshStandardMaterial({ map: t.map, bumpMap: t.bump, bumpScale: 2.5, roughness: 0.93, metalness: 0, ...o });
    m.userData.scale = scale;
    return m;
  };
  const M = {
    sand: mat(T.sand, 4),
    grey: mat(T.grey, 4),
    floor: mat(T.floor, 4),
    floorIn: mat(T.floorIn, 4, { color: 0xcfc6b8 }),
    roof: mat(T.roof, 2.5),
    trim: mat(T.trim, 4),
    light: mat(T.light, 4),
    grass: new THREE.MeshStandardMaterial({ map: TX.grassTexture(), roughness: 1 }),
    dirt: new THREE.MeshStandardMaterial({ map: TX.dirtTexture(), roughness: 1 }),
    wood: new THREE.MeshStandardMaterial({ map: TX.woodTexture(3), roughness: 0.85 }),
    darkWood: new THREE.MeshStandardMaterial({ map: TX.woodTexture(4, '#3e2716'), roughness: 0.8 }),
    iron: new THREE.MeshStandardMaterial({ color: 0x2a2a2e, roughness: 0.5, metalness: 0.7 }),
    recess: new THREE.MeshBasicMaterial({ color: 0x2a1f18 }),
    leaf: new THREE.MeshStandardMaterial({ color: 0x3f6b2a, roughness: 0.9, flatShading: true }),
    leaf2: new THREE.MeshStandardMaterial({ color: 0x55803a, roughness: 0.9, flatShading: true }),
    bark: new THREE.MeshStandardMaterial({ color: 0x5a4030, roughness: 1, flatShading: true }),
  };
  M.grass.userData.scale = 4; M.dirt.userData.scale = 2; M.wood.userData.scale = 2; M.darkWood.userData.scale = 2;
  M.grass.map.wrapS = M.grass.map.wrapT = THREE.RepeatWrapping;
  W.M = M;

  // Metall mit Umgebungsreflexion
  const pmrem = new THREE.PMREMGenerator(renderer);
  const envScene = new THREE.Scene();
  envScene.background = new THREE.Color(0x8a7a6a);
  const envL = new THREE.Mesh(new THREE.SphereGeometry(5, 16, 8), new THREE.MeshBasicMaterial({ color: 0xfff0d0, side: THREE.BackSide }));
  envScene.add(envL);
  const box2 = new THREE.Mesh(new THREE.BoxGeometry(2, 0.3, 6), new THREE.MeshBasicMaterial({ color: 0xffffff }));
  box2.position.set(0, 4, 0); envScene.add(box2);
  const envTex = pmrem.fromScene(envScene, 0.04).texture;
  M.metal = new THREE.MeshStandardMaterial({ color: 0x8c9098, roughness: 0.38, metalness: 0.85, envMap: envTex, envMapIntensity: 0.45 });
  M.gold = new THREE.MeshStandardMaterial({ color: 0xd4a640, roughness: 0.35, metalness: 0.9, envMap: envTex });
  W.envTex = envTex;

  // ---------- Helfer ----------
  function addMesh(geo, m, o = {}) {
    const mesh = new THREE.Mesh(geo, m);
    mesh.castShadow = o.cast !== false;
    mesh.receiveShadow = true;
    scene.add(mesh);
    if (o.cam !== false) W.camBlockers.push(mesh);
    if (!Array.isArray(m) && !o.keep) statics.push({ mesh, cam: o.cam !== false });
    return mesh;
  }
  const statics = [];
  function box(x, y, z, w, h, d, m, o = {}) {
    const geo = new THREE.BoxGeometry(w, h, d);
    geo.translate(x, y + h / 2, z);
    if (o.uv !== false) worldUV(geo, o.scale || (Array.isArray(m) ? m[0] : m).userData.scale || 4);
    const mesh = addMesh(geo, m, o);
    if (o.collide !== false && y < 1.9) {
      W.colliders.push({ minX: x - w / 2, maxX: x + w / 2, minZ: z - d / 2, maxZ: z + d / 2, top: y + h, bottom: y });
    }
    return mesh;
  }
  W.box = box;
  function cyl(x, y, z, r, h, m, o = {}) {
    const geo = new THREE.CylinderGeometry(o.rTop ?? r, r, h, o.seg || 20, 1, !!o.open);
    const s = m.userData.scale || 4;
    const uv = geo.attributes.uv;
    for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * (2 * Math.PI * r) / s, uv.getY(i) * h / s);
    geo.translate(x, y + h / 2, z);
    const mesh = addMesh(geo, m, o);
    if (o.collide !== false && y < 1.9) W.colliders.push({ minX: x - r * 0.85, maxX: x + r * 0.85, minZ: z - r * 0.85, maxZ: z + r * 0.85, top: y + h, bottom: y });
    return mesh;
  }
  function cone(x, y, z, r, h, m, o = {}) {
    const geo = new THREE.ConeGeometry(r, h, o.seg || 20);
    const s = m.userData.scale || 4;
    const uv = geo.attributes.uv;
    for (let i = 0; i < uv.count; i++) uv.setXY(i, uv.getX(i) * (2 * Math.PI * r) / s, uv.getY(i) * h / s);
    geo.translate(x, y + h / 2, z);
    return addMesh(geo, m, { cam: false, ...o });
  }

  // Wand (achsenparallel), mit grauem Sockel und Holz-/Steinbändern wie im Original-Look
  function wall(cx, cz, lx, lz, h) {
    const thinX = lx < lz;
    const p = 0.3;
    const tw = thinX ? lx + p : lx, td = thinX ? lz : lz + p;
    box(cx, 0, cz, thinX ? lx + 0.16 : lx, 0.35, thinX ? lz : lz + 0.16, M.grey, { cam: false });
    box(cx, 0, cz, lx, 2.0, lz, M.grey);
    box(cx, 2.0, cz, tw, 0.28, td, M.trim, { collide: false, cam: false });
    box(cx, 2.28, cz, lx, h - 2.28 - 0.45, lz, M.sand);
    box(cx, h - 0.45, cz, tw, 0.45, td, M.trim, { collide: false, cam: false });
    W.colliders.push({ minX: cx - lx / 2, maxX: cx + lx / 2, minZ: cz - lz / 2, maxZ: cz + lz / 2, top: h, bottom: 0 }); // ganz massiv (man kann springen)
  }

  // Bogen-Dekor an einer Wandfläche (normal zeigt in den Hof)
  function blindArch(px, pz, nx, nz, w, h, o = {}) {
    const ang = Math.atan2(nx, nz);
    const frame = new THREE.Shape();
    archPath(frame, w + 0.9, h + 0.45);
    const hole = new THREE.Path();
    archPath(hole, w, h);
    frame.holes.push(hole);
    const g = new THREE.ExtrudeGeometry(frame, { depth: 0.25, bevelEnabled: false, curveSegments: 16 });
    g.rotateY(ang); g.translate(px, (o.y || 0) - (o.y > 0 ? 0 : 0.05), pz); // am Boden: Unterkante der Aussparung unter den Boden (sonst flimmern zwei Texturen auf einer Fläche)
    worldUV(g, 2);
    addMesh(g, M.light, { cam: false });
    if (!o.open) {
      const sg = new THREE.ShapeGeometry(archPath(new THREE.Shape(), w, h), 16);
      // Tür-Bögen am Boden: Türblatt vor Sockel und Steinband, sonst laufen die Bänder durch die Tür
      const off = o.door ? 0.18 : 0.01;
      sg.rotateY(ang); sg.translate(px + nx * off, o.y || 0, pz + nz * off);
      const rm = new THREE.Mesh(sg, o.recessMat || M.recess);
      scene.add(rm);
    }
  }

  function roofAlong(px, py, pz, ox, oz, L, depth = 8, rise = 4) {
    const s = new THREE.Shape();
    s.moveTo(-0.4, -0.1); s.lineTo(depth / 2, rise); s.lineTo(depth + 0.4, -0.1); s.lineTo(-0.4, -0.1);
    const g = new THREE.ExtrudeGeometry(s, { depth: L, bevelEnabled: false });
    g.translate(0, 0, -L / 2);
    g.rotateY(Math.atan2(-oz, ox));
    g.translate(px, py, pz);
    worldUV(g, 2.5);
    addMesh(g, M.roof, { cam: false });
  }

  // Eisengeländer
  const postGeo = new THREE.BoxGeometry(0.06, 0.9, 0.06);
  function railing(x1, z1, x2, z2, y) {
    const len = Math.hypot(x2 - x1, z2 - z1);
    const n = Math.floor(len / 0.4);
    const im = new THREE.InstancedMesh(postGeo, M.iron, n + 1);
    const m4 = new THREE.Matrix4();
    for (let i = 0; i <= n; i++) {
      const t = i / n;
      m4.makeTranslation(x1 + (x2 - x1) * t, y + 0.45, z1 + (z2 - z1) * t);
      im.setMatrixAt(i, m4);
    }
    im.castShadow = true;
    scene.add(im);
    const rail = new THREE.Mesh(new THREE.BoxGeometry(Math.abs(x2 - x1) + 0.08, 0.08, Math.abs(z2 - z1) + 0.08), M.iron);
    rail.position.set((x1 + x2) / 2, y + 0.9, (z1 + z2) / 2);
    scene.add(rail);
  }

  // ---------- Himmel ----------
  const skyGeo = new THREE.SphereGeometry(500, 32, 16);
  const skyMat = new THREE.ShaderMaterial({
    side: THREE.BackSide, depthWrite: false, fog: false,
    uniforms: { top: { value: new THREE.Color('#3557a0') }, mid: { value: new THREE.Color('#8ea3d6') }, hor: { value: new THREE.Color('#efc1d2') } },
    vertexShader: 'varying vec3 vP; void main(){ vP = normalize(position); gl_Position = projectionMatrix*modelViewMatrix*vec4(position,1.0);}',
    fragmentShader: 'uniform vec3 top; uniform vec3 mid; uniform vec3 hor; varying vec3 vP; void main(){ float h = vP.y; vec3 c = h>0.25 ? mix(mid, top, smoothstep(0.25,0.8,h)) : mix(hor, mid, smoothstep(-0.05,0.25,h)); gl_FragColor = vec4(c,1.0); }',
  });
  const sky = new THREE.Mesh(skyGeo, skyMat);
  sky.renderOrder = -1;
  scene.add(sky);
  W.sky = sky;
  // Wolken
  const clouds = new THREE.Group();
  for (let i = 0; i < 22; i++) {
    const t = TX.cloudTexture(100 + i);
    const m = new THREE.MeshBasicMaterial({ map: t, transparent: true, depthWrite: false, fog: false, opacity: 0.9 });
    const pl = new THREE.Mesh(new THREE.PlaneGeometry(160, 80), m);
    const a = (i / 22) * Math.PI * 2 + Math.random() * 0.3;
    const r = 260 + Math.random() * 80;
    pl.position.set(Math.cos(a) * r, 60 + Math.random() * 90, Math.sin(a) * r);
    pl.lookAt(0, pl.position.y * 0.6, 0);
    clouds.add(pl);
  }
  scene.add(clouds);
  W.updaters.push((dt) => { clouds.rotation.y += dt * 0.004; });

  // ferne Berge
  const mtnMat = new THREE.MeshStandardMaterial({ color: 0x5d6f88, roughness: 1, flatShading: true });
  for (let i = 0; i < 18; i++) {
    const a = (i / 18) * Math.PI * 2;
    const r = 220 + (i % 3) * 25;
    const h = 40 + ((i * 37) % 50);
    const m = new THREE.Mesh(new THREE.ConeGeometry(45 + (i % 4) * 10, h, 6), mtnMat);
    m.position.set(Math.cos(a) * r, h / 2 - 8, Math.sin(a) * r);
    m.rotation.y = i;
    scene.add(m);
  }

  // ---------- Boden ----------
  const fl = new THREE.PlaneGeometry(48, 46);
  fl.rotateX(-Math.PI / 2); fl.translate(0, 0, 1); // endet am Torbogen (kein Übereinander mit dem Korridorboden = kein Flimmern)
  worldUV(fl, 4);
  addMesh(fl, M.floor, { cast: false, cam: false });
  const outer = new THREE.Mesh(new THREE.PlaneGeometry(800, 800).rotateX(-Math.PI / 2), new THREE.MeshStandardMaterial({ color: 0x4f6b3a, roughness: 1 }));
  outer.position.y = -0.3;
  scene.add(outer);

  // Rasen + Beet
  const gg = new THREE.PlaneGeometry(12, 16); gg.rotateX(-Math.PI / 2); gg.translate(8, 0.03, 6); worldUV(gg, 4);
  addMesh(gg, M.grass, { cast: false, cam: false });
  for (const [x, z, w, d] of [[8, -2.1, 12.4, 0.25], [8, 14.1, 12.4, 0.25], [1.9, 6, 0.25, 16.4], [14.1, 6, 0.25, 16.4]]) {
    box(x, 0, z, w, 0.18, d, M.light, { cam: false });
  }
  const dg = new THREE.CircleGeometry(1.9, 20); dg.rotateX(-Math.PI / 2); dg.translate(5, 0.045, 11); worldUV(dg, 2);
  /* Beet entfernt */

  // Baum
  function tree(x, z, s = 1) {
    cyl(x, 0, z, 0.35 * s, 3.2 * s, M.bark, { rTop: 0.22 * s, seg: 7 });
    const crowns = [[0, 4.2, 0, 1.9], [1, 3.6, 0.4, 1.4], [-0.9, 3.8, -0.3, 1.5], [0.2, 5.1, -0.2, 1.3], [-0.3, 3.4, 1, 1.2]];
    crowns.forEach(([dx, dy, dz, r], i) => {
      const m = new THREE.Mesh(new THREE.IcosahedronGeometry(r * s, 1), i % 2 ? M.leaf : M.leaf2);
      m.position.set(x + dx * s, dy * s, z + dz * s);
      m.castShadow = true; m.receiveShadow = true;
      scene.add(m);
    });
  }
  tree(10, 4, 1.1);
  tree(4.4, 11.2, 0.75);
  W.spots.tree = new THREE.Vector3(10, 0, 4);
  // Niedrige Buchsbaumhecken um den Rasen (Lücken für die Wege)
  {
    const hm = new THREE.MeshStandardMaterial({ map: TX.hedgeTexture(), roughness: 0.95 });
    hm.userData.scale = 1.2;
    const hedge = (x, z, w, d) => {
      box(x, 0, z, w, 0.42, d, hm, { cam: false, collide: false });
      W.colliders.push({ minX: x - w / 2, maxX: x + w / 2, minZ: z - d / 2, maxZ: z + d / 2, top: 0.55, bottom: 0 });
      const top = new THREE.CylinderGeometry(0.25, 0.25, Math.max(w, d), 10, 1);
      top.scale(1, 0.45, 1);
      if (w > d) top.rotateZ(Math.PI / 2); else top.rotateX(Math.PI / 2);
      top.translate(x, 0.42, z); worldUV(top, 1.2);
      addMesh(top, hm, { cam: false });
    };
    for (const z of [-1.6, 13.6]) { hedge(4.45, z, 4.9, 0.5); hedge(11.55, z, 4.9, 0.5); }
    for (const x of [2.4, 13.6]) { hedge(x, 1.8, 0.5, 6.2); hedge(x, 10.2, 0.5, 6.2); }
  }
  // Geflügelte Wasserspeier-Statue in der Gartenmitte
  {
    const stone = new THREE.MeshStandardMaterial({ map: T.grey.map, bumpMap: T.grey.bump, bumpScale: 2, color: 0xb8b4a8, roughness: 0.9 });
    stone.userData.scale = 2;
    const sx = 8, sz = 6;
    box(sx, 0, sz, 1.5, 0.3, 1.5, M.light, {});
    box(sx, 0.3, sz, 1.1, 0.9, 1.1, M.light, {});
    box(sx, 1.2, sz, 1.35, 0.15, 1.35, M.light, { collide: false });
    const g = new THREE.Group(); g.position.set(sx, 1.35, sz); g.rotation.y = -Math.PI / 4;
    const part = (geo, x, y, z, rx = 0, ry = 0, rz = 0) => { const m = new THREE.Mesh(geo, stone); m.position.set(x, y, z); m.rotation.set(rx, ry, rz); m.castShadow = true; m.receiveShadow = true; g.add(m); return m; };
    part(new THREE.SphereGeometry(0.38, 12, 10), 0, 0.55, -0.05).scale.set(1, 1.25, 0.9);       // Körper
    part(new THREE.SphereGeometry(0.26, 12, 10), 0, 0.28, 0.1).scale.set(1.3, 0.8, 1.2);       // Bauch/Hocke
    part(new THREE.SphereGeometry(0.24, 12, 10), 0, 1.08, 0.16);                                // Kopf
    part(new THREE.BoxGeometry(0.2, 0.14, 0.22), 0, 1.02, 0.36);                                // Schnauze
    for (const e of [-1, 1]) {
      part(new THREE.ConeGeometry(0.07, 0.3, 6), e * 0.16, 1.32, 0.1, -0.3, 0, -e * 0.35);     // Ohren/Hörner
      part(new THREE.SphereGeometry(0.035, 6, 5), e * 0.08, 1.12, 0.38).material = new THREE.MeshStandardMaterial({ color: 0x1a1a1a });
      part(new THREE.CapsuleGeometry(0.08, 0.36, 4, 8), e * 0.24, 0.12, 0.28, 1.2, 0, 0);       // Beine
      part(new THREE.CapsuleGeometry(0.06, 0.42, 4, 8), e * 0.2, 0.55, 0.34, -0.5, 0, e * 0.2); // Arme
      // Flügel
      const ws = new THREE.Shape();
      ws.moveTo(0, 0); ws.lineTo(0.9, 0.55); ws.lineTo(1.05, 0.2); ws.quadraticCurveTo(0.85, 0.05, 0.8, -0.2);
      ws.quadraticCurveTo(0.6, -0.15, 0.55, -0.45); ws.quadraticCurveTo(0.35, -0.3, 0.25, -0.55); ws.quadraticCurveTo(0.1, -0.3, 0, -0.2); ws.lineTo(0, 0);
      const wg = new THREE.ExtrudeGeometry(ws, { depth: 0.04, bevelEnabled: false });
      const wing = part(wg, e * 0.12, 0.75, -0.25, 0, e > 0 ? -0.5 : Math.PI + 0.5, 0);
      if (e < 0) wing.scale.y = 1; 
    }
    part(new THREE.TorusGeometry(0.3, 0.04, 6, 12, Math.PI * 1.2), 0, 0.1, -0.35, Math.PI / 2, 0, 0); // Schwanz
    scene.add(g);
  }

  // Kieswege über den Rasen (wie im Original-Hof)
  {
    const gm = new THREE.MeshStandardMaterial({ map: TX.gravelTexture(), roughness: 1 });
    gm.userData.scale = 2;
    for (const [x, z, w, d] of [[8, 6, 12, 1.8], [8, 6, 1.8, 16]]) {
      const pg = new THREE.PlaneGeometry(w, d); pg.rotateX(-Math.PI / 2); pg.translate(x, 0.05, z); worldUV(pg, 2);
      addMesh(pg, gm, { cast: false, cam: false });
    }
  }
  // Nadelbäume hinter den Mauern
  const pineM = new THREE.MeshStandardMaterial({ color: 0x2f4f2a, roughness: 1, flatShading: true });
  const pineM2 = new THREE.MeshStandardMaterial({ color: 0x3b5e30, roughness: 1, flatShading: true });
  function pine(x, z, h) {
    const tr = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.45, h * 0.3, 6), M.bark); tr.position.set(x, h * 0.15, z); scene.add(tr);
    for (let i = 0; i < 4; i++) {
      const r = h * (0.28 - i * 0.055), ch = h * 0.38;
      const c = new THREE.Mesh(new THREE.ConeGeometry(r, ch, 8), i % 2 ? pineM : pineM2);
      c.position.set(x, h * 0.25 + i * h * 0.17 + ch / 2, z); c.rotation.y = i; c.castShadow = true;
      scene.add(c);
    }
  }
  for (const [x, z, h] of [[-30, 30, 22], [-12, 34, 18], [14, 33, 20], [30, 28, 24], [36, 10, 19], [-36, -10, 21], [-34, 18, 17], [32, -34, 20], [-30, -36, 23], [26, 44, 22], [-22, 46, 19]]) pine(x, z, h);
  // Efeu an den Mauern
  {
    const ivyT = TX.ivyTexture();
    const ivyM = new THREE.MeshStandardMaterial({ map: ivyT, transparent: true, alphaTest: 0.4, side: THREE.DoubleSide, roughness: 0.9 });
    const ivy = (x, y, z, ry, w, h) => {
      const pl = new THREE.Mesh(new THREE.PlaneGeometry(w, h), ivyM);
      pl.position.set(x, y, z); pl.rotation.y = ry; pl.receiveShadow = true;
      scene.add(pl);
    };
    ivy(19.8, 4.5, -10.4, -Math.PI / 2, 2.2, 7);
    ivy(19.8, 5, 10, -Math.PI / 2, 1.8, 6);
    ivy(-19.8, 4.6, 5.6, Math.PI / 2, 2.0, 7);
    ivy(-18.6, 4.8, 19.8, Math.PI, 2.0, 6.4);
    ivy(18.6, 4.5, 19.8, Math.PI, 2.0, 7);
    ivy(-12, 11, -22.9, 0, 2.6, 7);
  }

  // Büsche in Kübeln
  function planter(x, z) {
    cyl(x, 0, z, 0.55, 0.7, M.light, { rTop: 0.65, seg: 10 });
    const b = new THREE.Mesh(new THREE.IcosahedronGeometry(0.75, 1), M.leaf);
    b.position.set(x, 1.15, z); b.castShadow = true; scene.add(b);
    W.sightBoxes.push({ minX: x - 0.62, maxX: x + 0.62, minY: 0.6, maxY: 1.8, minZ: z - 0.62, maxZ: z + 0.62 }); // Busch verdeckt die Sicht
  }
  planter(-6, 18); planter(6, 18); planter(18, -12); planter(18, 12); planter(-6, -18); planter(6, -18);

  // ---------- Hofmauern ----------
  const H = 8;
  wall(0, 21, 44, 2, H);         // Süd
  wall(21, 0, 2, 40, H);         // Ost
  wall(-21, 0, 2, 40, H);        // West
  wall(-14, -21, 16, 2, H);      // Nord links
  wall(14, -21, 16, 2, H);       // Nord rechts
  // Nord-Torbogen
  {
    const s = new THREE.Shape();
    s.moveTo(-6, 0); s.lineTo(6, 0); s.lineTo(6, H + 0.05); s.lineTo(-6, H + 0.05); s.lineTo(-6, 0);
    s.holes.push(archPath(new THREE.Path(), 6, 6.2));
    const g = new THREE.ExtrudeGeometry(s, { depth: 2, bevelEnabled: false, curveSegments: 20 });
    g.translate(0, -0.05, -22); // Unterkante der Toröffnung unter dem Boden (keine Fläche auf dem Boden = kein Flimmern)
    worldUV(g, 4);
    addMesh(g, M.sand);
    W.colliders.push({ minX: -6, maxX: -3, minZ: -22, maxZ: -20, top: H, bottom: 0 });
    W.colliders.push({ minX: 3, maxX: 6, minZ: -22, maxZ: -20, top: H, bottom: 0 });
    box(-4.47, 0, -21, 3.06, 2.0, 2.1, M.grey, { collide: false }); // ragt 3 cm in den Durchgang: keine deckungsgleiche Fläche mit der Bogenwand
    box(4.47, 0, -21, 3.06, 2.0, 2.1, M.grey, { collide: false });
    box(0, H - 0.45, -21, 12, 0.48, 2.3, M.trim, { collide: false, cam: false });
    blindArch(0, -19.99, 0, 1, 6, 6.2, { open: true });
    // Wappen über dem Tor
    const crest = new THREE.Mesh(new THREE.PlaneGeometry(1.6, 2.2), new THREE.MeshStandardMaterial({ map: TX.bannerTexture('#5a1414', '#d4a640', 7), transparent: true }));
    crest.position.set(0, 7.2, -19.7);
    scene.add(crest);
  }

  // Blindbögen (wie Durchgänge im Screenshot)
  // Hof-Türen: Holztür mit Eisenbändern statt grauer Fläche
  function yardDoor(px, pz, nx, nz) {
    blindArch(px, pz, nx, nz, 2.6, 3.6, { door: true, recessMat: M.darkWood });
    const along = nz !== 0;
    const fx = px + nx * 0.22, fz = pz + nz * 0.22;
    for (const y of [0.7, 2.5]) {
      const g = new THREE.BoxGeometry(along ? 2.5 : 0.05, 0.12, along ? 0.05 : 2.5);
      g.translate(fx, y, fz);
      addMesh(g, M.iron, { cam: false });
    }
    // Mittelfuge + Ring
    const fg = new THREE.BoxGeometry(along ? 0.05 : 0.04, 3.55, along ? 0.04 : 0.05);
    fg.translate(px + nx * 0.2, 1.77, pz + nz * 0.2);
    addMesh(fg, M.iron, { cam: false });
    for (const s of [-0.25, 0.25]) {
      const rg = new THREE.TorusGeometry(0.11, 0.022, 6, 14);
      if (!along) rg.rotateY(Math.PI / 2);
      rg.translate(fx + (along ? s : 0), 1.45, fz + (along ? 0 : s));
      addMesh(rg, M.iron, { cam: false });
    }
  }
  for (const x of [-12, -4, 4, 12]) yardDoor(x, 19.99, 0, -1);
  for (const z of [-12, 12]) yardDoor(-19.99, z, 1, 0);
  for (const z of [-14, -6, 14]) yardDoor(19.99, z, -1, 0);
  // Fenster oben
  const winMat = new THREE.MeshStandardMaterial({ map: TX.windowTexture(), roughness: 0.3, metalness: 0.3 });
  function windowAt(px, pz, nx, nz) {
    blindArch(px, pz, nx, nz, 1.2, 2.4, { y: 4.4, recessMat: winMat });
  }
  for (const x of [-16, -8, 0, 8, 16]) windowAt(x, 19.99, 0, -1);
  for (const z of [-16, -8, 0, 8, 16]) { windowAt(-19.99, z, 1, 0); if (z !== 0 && z !== 8) windowAt(19.99, z, -1, 0); }

  // Dächer + Geländer
  roofAlong(0, H, 22, 0, 1, 50);
  roofAlong(22, H, 0, 1, 0, 46);
  roofAlong(-22, H, 0, -1, 0, 46);
  railing(-20, 20.1, 20, 20.1, H);
  railing(19.9, -20, 19.9, 20, H);
  railing(-19.9, -20, -19.9, 20, H);

  // Ecktürme
  function tower(x, z, r, h, roofH) {
    cyl(x, 0, z, r, 2, M.grey, { seg: 18 });
    cyl(x, 2, z, r, h - 2, M.sand, { seg: 18 });
    cyl(x, h, z, r + 0.35, 0.5, M.trim, { seg: 18, collide: false });
    cone(x, h + 0.5, z, r + 0.6, roofH, M.roof, { seg: 18 });
    W.colliders.push({ minX: x - r * 0.85, maxX: x + r * 0.85, minZ: z - r * 0.85, maxZ: z + r * 0.85, top: h, bottom: 0 });
  }
  tower(-21.5, 21.5, 3.4, 14, 7);
  tower(21.5, 21.5, 3.4, 14, 7);
  tower(-21.5, -21.5, 3.4, 16, 8);
  tower(21.5, -21.5, 3.4, 16, 8);

  // Hauptgebäude (Norden) über dem Korridor
  box(-14, 0, -46, 18, 15, 46, M.sand, { collide: false, cam: false });
  // Ostflügel mit Aussparung für die Figuren-Galerie (sonst steht seine Außenwand mitten im Raum)
  box(14, 0, -59.5, 18, 15, 19, M.sand, { collide: false, cam: false });
  box(14, 0, -29, 18, 15, 12, M.sand, { collide: false, cam: false });
  box(21.25, 0, -42.5, 3.5, 15, 15, M.sand, { collide: false, cam: false });
  box(12.25, 5.6, -42.5, 14.5, 9.4, 15, M.sand, { collide: false, cam: false });
  box(0, 7.5, -46, 10, 7.5, 46, M.sand, { collide: false, cam: false });
  box(0, 15, -46, 46.4, 0.5, 46.4, M.trim, { collide: false, cam: false });
  roofAlong(0, 15.5, -23, 0, -1, 46, 23, 9);
  roofAlong(0, 15.5, -69, 0, 1, 46, 23, 9);
  for (const x of [-16, -8, 8, 16]) blindArch(x, -22.99, 0, 1, 1.4, 2.8, { y: 10.5, recessMat: winMat });
  // großer Turm im Hintergrund
  tower(-12, -52, 5, 30, 12);
  tower(14, -60, 4, 24, 10);
  tower(0, 46, 5.5, 26, 11);
  tower(-34, 10, 4, 20, 9);
  tower(34, -6, 4.5, 22, 9);

  // ---------- Terrasse (West) ----------
  const terr = [M.grey, M.grey, M.floor, M.grey, M.grey, M.grey];
  box(-15, 0, -8, 10, 1.2, 24, terr);
  for (let k = 1; k <= 3; k++) {
    box(-10 + (k * 0.9) / 2, 0, -1, k * 0.9, 1.2 - k * 0.3, 6, [M.light, M.light, M.floor, M.light, M.light, M.light]);
  }
  // Brüstung (mit Lücke bei der Treppe)
  box(-10.2, 1.2, -13, 0.4, 0.8, 14, M.light);
  box(-10.2, 1.2, 3, 0.4, 0.8, 2, M.light);
  box(-15, 1.2, 3.8, 10, 0.8, 0.4, M.light);
  // Statue auf der Terrasse
  function statue(x, y, z, rot = 0) {
    const g = new THREE.Group();
    const stoneM = new THREE.MeshStandardMaterial({ color: 0xbab4a6, roughness: 0.9, flatShading: true });
    const ped = new THREE.Mesh(new THREE.BoxGeometry(1.4, 1.2, 1.4), M.light); ped.position.y = 0.6;
    const robe = new THREE.Mesh(new THREE.ConeGeometry(0.7, 2.2, 8), stoneM); robe.position.y = 2.3;
    const head = new THREE.Mesh(new THREE.SphereGeometry(0.28, 8, 6), stoneM); head.position.y = 3.55;
    const hat = new THREE.Mesh(new THREE.ConeGeometry(0.35, 0.9, 8), stoneM); hat.position.y = 4.1; hat.rotation.z = 0.2;
    const brim = new THREE.Mesh(new THREE.CylinderGeometry(0.55, 0.55, 0.05, 10), stoneM); brim.position.y = 3.72;
    const beard = new THREE.Mesh(new THREE.ConeGeometry(0.2, 0.7, 6), stoneM); beard.position.set(0, 3.15, 0.18); beard.rotation.x = Math.PI;
    const staff = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.05, 2.8, 5), stoneM); staff.position.set(0.55, 2.4, 0.2);
    [ped, robe, head, hat, brim, beard, staff].forEach((m) => { m.castShadow = true; m.receiveShadow = true; g.add(m); });
    g.position.set(x, y, z); g.rotation.y = rot;
    scene.add(g);
    W.colliders.push({ minX: x - 0.7, maxX: x + 0.7, minZ: z - 0.7, maxZ: z + 0.7, top: y + 4, bottom: y });
    W.camBlockers.push(ped, robe);
  }
  statue(-16, 1.2, -12, Math.PI / 2);
  statue(-16, 1.2, -2, Math.PI / 2);
  statue(16.5, 0, -17, -Math.PI / 4);

  // Bänke
  function bench(x, z, rotY) {
    const g = new THREE.Group();
    const seat = new THREE.Mesh(new THREE.BoxGeometry(2.2, 0.12, 0.6), M.wood); seat.position.y = 0.5;
    const back = new THREE.Mesh(new THREE.BoxGeometry(2.2, 0.6, 0.1), M.wood); back.position.set(0, 0.85, -0.28);
    for (const dx of [-0.95, 0.95]) {
      const leg = new THREE.Mesh(new THREE.BoxGeometry(0.1, 0.5, 0.5), M.iron); leg.position.set(dx, 0.25, 0); g.add(leg);
    }
    g.add(seat, back);
    g.traverse((m) => { m.castShadow = true; m.receiveShadow = true; });
    g.position.set(x, 0, z); g.rotation.y = rotY;
    scene.add(g);
    const along = Math.abs(Math.sin(rotY)) > 0.5;
    W.colliders.push(along ? { minX: x - 0.35, maxX: x + 0.35, minZ: z - 1.1, maxZ: z + 1.1, top: 1.1, bottom: 0 } : { minX: x - 1.1, maxX: x + 1.1, minZ: z - 0.35, maxZ: z + 0.35, top: 1.1, bottom: 0 });
  }
  bench(0, 19.2, Math.PI);
  bench(-8, 19.2, Math.PI);
  bench(19.2, -4, -Math.PI / 2);

  // Banner der Häuser
  const houses = [['#7a1010', '#d4a640'], ['#1a4a2a', '#c0c0c0'], ['#1a2a6a', '#b08040'], ['#c8a018', '#1a1a1a']];
  const banners = [];
  houses.forEach((c, i) => {
    const m = new THREE.MeshStandardMaterial({ map: TX.bannerTexture(c[0], c[1], i + 3), transparent: true, side: THREE.DoubleSide, alphaTest: 0.1 });
    const geo = new THREE.PlaneGeometry(1.4, 3.5, 1, 8);
    const pl = new THREE.Mesh(geo, m);
    pl.position.set([-12, -4, 4, 12][i], 5.8, 19.7);
    pl.rotation.y = Math.PI;
    pl.castShadow = true;
    scene.add(pl);
    banners.push(pl);
  });
  W.updaters.push((dt, t) => {
    banners.forEach((b, i) => {
      const p = b.geometry.attributes.position;
      for (let k = 0; k < p.count; k++) {
        const y = p.getY(k);
        const f = (1.75 - y) / 3.5;
        p.setZ(k, Math.sin(t * 1.5 + y * 2 + i) * 0.08 * f);
      }
      p.needsUpdate = true;
    });
  });

  // ---------- Brunnen mit Wasserspeier (Ost) ----------
  {
    const fz = 5;
    box(19.9, 2.5, fz, 0.25, 2.2, 2.2, M.trim, { collide: false, cam: false });
    const gm = new THREE.MeshStandardMaterial({ map: TX.gargoyleTexture(), roughness: 0.8 });
    const plaque = new THREE.Mesh(new THREE.BoxGeometry(0.3, 1.8, 1.8), [M.grey, gm, M.grey, M.grey, M.grey, M.grey]);
    plaque.position.set(19.8, 3.6, fz);
    plaque.castShadow = true;
    scene.add(plaque);
    // Speier-Schnauze
    const snout = new THREE.Mesh(new THREE.CylinderGeometry(0.18, 0.22, 0.5, 8), new THREE.MeshStandardMaterial({ color: 0x6b7a9c, roughness: 0.8 }));
    snout.rotation.z = Math.PI / 2; snout.position.set(19.5, 3.25, fz); scene.add(snout);
    // Becken
    box(17, 0, fz, 0.4, 0.75, 4.4, M.light, { collide: false });
    box(18.5, 0, fz - 2.0, 3.4, 0.75, 0.4, M.light, { collide: false });
    box(18.5, 0, fz + 2.0, 3.4, 0.75, 0.4, M.light, { collide: false });
    W.colliders.push({ minX: 16.7, maxX: 20, minZ: fz - 2.25, maxZ: fz + 2.25, top: 0.75, bottom: 0 });
    const poolT = TX.poolTexture();
    const pool = new THREE.Mesh(new THREE.PlaneGeometry(2.8, 3.6).rotateX(-Math.PI / 2), new THREE.MeshStandardMaterial({ map: poolT, roughness: 0.1, metalness: 0.2, transparent: true, opacity: 0.88 }));
    pool.position.set(18.5, 0.6, fz);
    scene.add(pool);
    const wt = TX.waterTexture();
    wt.repeat.set(1, 2);
    const wm = new THREE.MeshBasicMaterial({ map: wt, transparent: true, depthWrite: false, side: THREE.DoubleSide });
    const stream = new THREE.Group();
    const s1 = new THREE.Mesh(new THREE.PlaneGeometry(0.42, 2.75), wm);
    const s2 = s1.clone(); s2.rotation.y = Math.PI / 2;
    stream.add(s1, s2);
    stream.position.set(19.3, 0.6 + 2.75 / 2, fz);
    stream.rotation.z = -0.08;
    scene.add(stream);
    // Gischt
    const foamT = TX.glowTexture(235, 250, 255);
    const foam = [];
    for (let i = 0; i < 14; i++) {
      const sp = new THREE.Sprite(new THREE.SpriteMaterial({ map: foamT, transparent: true, depthWrite: false, opacity: 0.7 }));
      sp.scale.setScalar(0.35);
      sp.userData.t = Math.random();
      scene.add(sp); foam.push(sp);
    }
    W.updaters.push((dt, t) => {
      wt.offset.y += dt * 2.2;
      poolT.offset.x += dt * 0.03; poolT.offset.y += dt * 0.05;
      foam.forEach((sp, i) => {
        sp.userData.t = (sp.userData.t + dt * 1.3) % 1;
        const k = sp.userData.t, a = i * 2.4;
        sp.position.set(19.2 + Math.cos(a) * k * 0.7, 0.65 + Math.sin(k * Math.PI) * 0.45, fz + Math.sin(a) * k * 0.7);
        sp.material.opacity = 0.75 * (1 - k);
      });
    });
    W.spots.fountain = new THREE.Vector3(17.5, 0, fz);
  }

  // ---------- Korridor ----------
  const CZ0 = -22, CZ1 = -62;
  const clen = CZ0 - CZ1;
  const cmid = (CZ0 + CZ1) / 2;
  const cfl = new THREE.PlaneGeometry(8, clen); cfl.rotateX(-Math.PI / 2); cfl.translate(0, 0.01, cmid); worldUV(cfl, 4);
  addMesh(cfl, M.floorIn, { cast: false, cam: false });
  // Läufer-Teppich mit Muster
  const rugT = TX.rugTexture(); rugT.repeat.set(1, (clen - 4) / 4.4);
  const rug = new THREE.Mesh(new THREE.PlaneGeometry(2.4, clen - 4).rotateX(-Math.PI / 2), new THREE.MeshStandardMaterial({ map: rugT, roughness: 1 }));
  rug.position.set(0, 0.02, cmid); rug.receiveShadow = true; scene.add(rug);
  // Holzvertäfelung unten an den Wänden
  // Tür zur Figuren-Galerie in der Ostwand
  const GD = { z: -42.5, w: 2.2, h: 2.7 };
  W.galleryDoor = GD;
  const gz0 = GD.z + GD.w / 2, gz1 = GD.z - GD.w / 2;
  for (const sx of [-1, 1]) {
    const segs = sx < 0 ? [[CZ0, CZ1]] : [[CZ0, gz0], [gz1, CZ1]];
    for (const [a, b] of segs) {
      const L = a - b, m = (a + b) / 2;
      box(sx * 3.94, 0, m, 0.12, 1.5, L, M.darkWood, { cam: false, collide: false });
      box(sx * 3.88, 1.5, m, 0.2, 0.1, L, M.wood, { cam: false, collide: false });
      box(sx * 3.9, 0, m, 0.16, 0.18, L, M.wood, { cam: false, collide: false });
    }
    for (let z = CZ0 - 0.6; z > CZ1; z -= 1.6) if (sx < 0 || z > gz0 + 0.1 || z < gz1 - 0.1) box(sx * 3.86, 0.18, z, 0.08, 1.32, 0.09, M.wood, { cam: false, collide: false });
  }
  // Buntglasfenster mit Lichtstrahlen
  {
    const shaftT = TX.shaftTexture();
    const shaftM = new THREE.MeshBasicMaterial({ map: shaftT, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide, opacity: 0.16, fog: false });
    const poolT = TX.glowTexture(255, 200, 140);
    let k = 0;
    for (const [sx, z] of [[-1, -29], [1, -33], [-1, -45], [1, -49], [-1, -57]]) {
      const gm = new THREE.MeshBasicMaterial({ map: TX.stainedGlassTexture(70 + k++), toneMapped: false });
      gm.color.setScalar(1.25);
      const win = new THREE.Mesh(new THREE.PlaneGeometry(0.95, 2.4), gm);
      win.position.set(sx * 3.97, 5.15, z); win.rotation.y = -sx * Math.PI / 2; scene.add(win);
      // Steinrahmen
      box(sx * 3.95, 3.85, z, 0.16, 0.16, 1.25, M.light, { cam: false, collide: false });
      box(sx * 3.95, 3.95, z - 0.58, 0.14, 2.45, 0.14, M.light, { cam: false, collide: false });
      box(sx * 3.95, 3.95, z + 0.58, 0.14, 2.45, 0.14, M.light, { cam: false, collide: false });
      // schräger Lichtstrahl in den Gang
      for (const dz of [-0.25, 0.25]) {
        const sh = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 6.2), shaftM);
        sh.position.set(sx * 2.45, 2.9, z + dz); sh.rotation.z = -sx * 0.55;
        sh.renderOrder = 5; scene.add(sh);
      }
      const pool = new THREE.Mesh(new THREE.PlaneGeometry(2.6, 1.6).rotateX(-Math.PI / 2), new THREE.MeshBasicMaterial({ map: poolT, transparent: true, blending: THREE.AdditiveBlending, depthWrite: false, opacity: 0.35 }));
      pool.position.set(sx * 0.6, 0.03, z); scene.add(pool);
    }
  }
  wall(-4.5, cmid, 1, clen, 7);
  wall(4.5, (CZ0 + gz0) / 2, 1, CZ0 - gz0, 7);
  wall(4.5, (gz1 + CZ1) / 2, 1, gz1 - CZ1, 7);
  box(4.5, GD.h, GD.z, 1, 7 - GD.h, GD.w, M.sand, { collide: false });
  // Türrahmen
  box(3.98, 0, gz0 + 0.1, 0.14, GD.h, 0.2, M.darkWood, { collide: false, cam: false });
  box(3.98, 0, gz1 - 0.1, 0.14, GD.h, 0.2, M.darkWood, { collide: false, cam: false });
  box(3.98, GD.h, GD.z, 0.14, 0.22, GD.w + 0.4, M.darkWood, { collide: false, cam: false });
  {
    const sg = new THREE.Mesh(new THREE.PlaneGeometry(1.5, 0.42), new THREE.MeshStandardMaterial({ map: makeSign('FIGUREN-GALERIE'), roughness: 0.6 }));
    sg.position.set(3.92, GD.h + 0.45, GD.z); sg.rotation.y = -Math.PI / 2; scene.add(sg);
  }
  // ---------- Figuren-Galerie (Raum hinter der Tür) ----------
  {
    const X0 = 5, X1 = 19, Z0 = -35.5, Z1 = -49.5, RH = 5.2;
    W.galleryRoom = { X0, X1, Z0, Z1 };
    // Boden im Türdurchgang
    const df = new THREE.PlaneGeometry(1.1, GD.w); df.rotateX(-Math.PI / 2); df.translate(4.5, 0.01, GD.z); worldUV(df, 4);
    addMesh(df, M.floorIn, { cast: false, cam: false });
    const gf = new THREE.PlaneGeometry(X1 - X0, Z0 - Z1); gf.rotateX(-Math.PI / 2); gf.translate((X0 + X1) / 2, 0.01, (Z0 + Z1) / 2); worldUV(gf, 4);
    addMesh(gf, M.floorIn, { cast: false, cam: false });
    box((X0 + X1) / 2, 0, Z0 + 0.25, X1 - X0, RH, 0.5, M.sand);
    box((X0 + X1) / 2, 0, Z1 - 0.25, X1 - X0, RH, 0.5, M.sand);
    box(X1 + 0.25, 0, (Z0 + Z1) / 2, 0.5, RH, Z0 - Z1 + 1, M.sand);
    box((X0 + X1) / 2, RH, (Z0 + Z1) / 2, X1 - X0 + 1, 0.4, Z0 - Z1 + 1, M.darkWood, { collide: false });
    for (let x = X0 + 1.5; x < X1; x += 3) box(x, RH - 0.35, (Z0 + Z1) / 2, 0.3, 0.35, Z0 - Z1, M.darkWood, { collide: false, cam: false });
    // Holzsockel an den Wänden
    box((X0 + X1) / 2, 0, Z0 - 0.06, X1 - X0, 1.2, 0.12, M.darkWood, { collide: false, cam: false });
    box((X0 + X1) / 2, 0, Z1 + 0.06, X1 - X0, 1.2, 0.12, M.darkWood, { collide: false, cam: false });
    box(X1 - 0.06, 0, (Z0 + Z1) / 2, 0.12, 1.2, Z0 - Z1, M.darkWood, { collide: false, cam: false });
    // Stufen-Podeste (wie für ein Klassenfoto)
    for (let k = 1; k <= 2; k++) box(13.3 + k * 1.5 + (X1 - 13.3 - k * 1.5) / 2 - 0.0, 0, (Z0 + Z1) / 2, X1 - 13.3 - k * 1.5, k * 0.35, Z0 - Z1 - 0.6, M.wood, { cam: false });
  }
  wall(0, CZ1 - 0.5, 10, 1, 7);
  box(0, 7, cmid, 10, 0.5, clen + 1, M.darkWood, { collide: false });
  for (let z = CZ0 - 2; z > CZ1; z -= 4) box(0, 6.6, z, 8, 0.4, 0.35, M.darkWood, { collide: false, cam: false });
  // Bürotür
  {
    blindArch(0, CZ1 + 0.01, 0, 1, 2.2, 3.4, { recessMat: M.darkWood, door: true });
    const knob = new THREE.Mesh(new THREE.SphereGeometry(0.08, 8, 6), M.gold);
    knob.position.set(0.7, 1.3, CZ1 + 0.24); scene.add(knob);
    const sign = new THREE.Mesh(new THREE.PlaneGeometry(1.1, 0.35), new THREE.MeshStandardMaterial({ map: makeSign('HAUSMEISTER'), roughness: 0.6 }));
    sign.position.set(0, 2.55, CZ1 + 0.21); scene.add(sign);
    W.spots.office = new THREE.Vector3(0, 0, CZ1 + 1.6);
  }
  // Fackeln
  const flameT = TX.flameTexture();
  const glowT = TX.glowTexture(255, 170, 70);
  const torches = [];
  function torch(x, z, side, withLight) {
    const bx = x - side * 0.12;
    box(bx, 2.6, z, 0.15, 0.5, 0.15, M.iron, { collide: false, cam: false });
    const stick = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.05, 0.6, 6), M.darkWood);
    stick.position.set(bx - side * 0.15, 3.15, z); stick.rotation.z = side * 0.35; scene.add(stick);
    const fl = new THREE.Sprite(new THREE.SpriteMaterial({ map: flameT, blending: THREE.AdditiveBlending, depthWrite: false, transparent: true }));
    fl.position.set(bx - side * 0.28, 3.55, z); fl.scale.set(0.45, 0.7, 1); scene.add(fl);
    const gl = new THREE.Sprite(new THREE.SpriteMaterial({ map: glowT, blending: THREE.AdditiveBlending, depthWrite: false, transparent: true, opacity: 0.5 }));
    gl.position.copy(fl.position); gl.scale.setScalar(2.2); scene.add(gl);
    let light = null;
    if (withLight) {
      light = new THREE.PointLight(0xffa04a, 14, 13, 1.6);
      light.position.set(bx - side * 0.6, 3.4, z);
      scene.add(light);
    }
    torches.push({ fl, gl, light, ph: Math.random() * 10 });
  }
  let li = 0;
  for (let z = CZ0 - 5; z > CZ1 + 2; z -= 8) {
    torch(-4, z, -1, li % 2 === 0);
    torch(4, z - 4, 1, li % 2 === 1);
    li++;
  }
  W.updaters.push((dt, t) => {
    torches.forEach((o) => {
      const f = 0.85 + Math.sin(t * 13 + o.ph) * 0.08 + Math.sin(t * 7.3 + o.ph * 2) * 0.07;
      o.fl.scale.set(0.45 * f, 0.7 * f, 1);
      if (o.light) o.light.intensity = 14 * f;
    });
  });

  // Portraits
  // belegte Wandstellen je Seite: Fackeln, Buntglasfenster, Galerie-Tür (+ Schild)
  const taken = { '-1': [], '1': [] };
  for (let z = CZ0 - 5, k = 0; z > CZ1 + 2; z -= 8, k++) { taken['-1'].push([z, 0.5]); taken['1'].push([z - 4, 0.5]); }
  for (const [sx, z] of [[-1, -29], [1, -33], [-1, -45], [1, -49], [-1, -57]]) taken[sx].push([z, 0.7]);
  taken['1'].push([GD.z, GD.w / 2 + 0.35]);
  // Rüstungen (die Hellebarde ragt bis unter die Bilder)
  for (const [sx, z] of [[-1, -30], [1, -34], [1, -46], [-1, -54], [-1, -42]]) taken[sx].push([z, 0.6]);
  const free = (sx, z) => taken[sx].every(([tz, r]) => Math.abs(z - tz) > r + 0.75);
  let ps = 1;
  for (let z = CZ0 - 3; z > CZ1 + 2; z -= 2) {
    for (const side of [-1, 1]) {
      if (!free(side, z)) continue;
      taken[side].push([z, 2.2]); // Abstand zum nächsten Bild
      ps++;
      const pm = new THREE.MeshStandardMaterial({ map: TX.portraitTexture(ps * 13), roughness: 0.7 });
      const p = new THREE.Mesh(new THREE.BoxGeometry(0.08, 1.5, 1.2), [pm, pm, M.gold, M.gold, M.gold, M.gold]);
      p.position.set(side * 3.95, 3.6 + (ps % 2) * 0.4, z);
      if (side > 0) p.rotation.y = Math.PI;
      scene.add(p);
    }
  }

  // Ritterrüstungen
  W.armorStands = [];
  for (const [x, z, rot] of [[-3.3, -30, Math.PI / 2], [3.3, -34, -Math.PI / 2], [3.3, -46, -Math.PI / 2], [-3.3, -54, Math.PI / 2]]) {
    const a = makeArmor(M);
    a.position.set(x, 0, z); a.rotation.y = rot;
    scene.add(a);
    W.colliders.push({ minX: x - 0.5, maxX: x + 0.5, minZ: z - 0.5, maxZ: z + 0.5, top: 2.2, bottom: 0 });
  }
  W.spots.brokenArmor = new THREE.Vector3(-3.3, 0, -42);
  W.makeArmor = () => makeArmor(M);
  // Sockel der umgefallenen Rüstung
  box(-3.3, 0, -42, 0.9, 0.15, 0.9, M.darkWood, { cam: false });

  // ---------- Licht ----------
  const hemi = new THREE.HemisphereLight(0xcfdcff, 0x8a7a5a, 1.25);
  scene.add(hemi);
  const sun = new THREE.DirectionalLight(0xffe7c4, 2.7);
  sun.position.set(-30, 45, 25);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  const sc = sun.shadow.camera;
  sc.left = -32; sc.right = 32; sc.top = 32; sc.bottom = -32; sc.near = 1; sc.far = 140;
  sun.shadow.bias = -0.0004;
  sun.shadow.normalBias = 0.03;
  scene.add(sun, sun.target);
  W.sun = sun; W.hemi = hemi;
  W.sunOffset = new THREE.Vector3(-30, 45, 25);

  // Statische Geometrie zusammenfassen (weniger Draw-Calls = mehr FPS)
  const groups = new Map();
  for (const s of statics) {
    const key = s.mesh.material.uuid + (s.cam ? 'c' : 'n') + (s.mesh.castShadow ? 's' : '');
    if (!groups.has(key)) groups.set(key, []);
    groups.get(key).push(s);
  }
  for (const list of groups.values()) {
    if (list.length < 2) continue;
    const geos = list.map((s) => { const g = s.mesh.geometry.index ? s.mesh.geometry.toNonIndexed() : s.mesh.geometry; return g; });
    const attrs = ['position', 'normal', 'uv'];
    geos.forEach((g) => Object.keys(g.attributes).forEach((a) => { if (!attrs.includes(a)) g.deleteAttribute(a); }));
    const merged = mergeGeometries(geos, false);
    if (!merged) continue;
    const mm = new THREE.Mesh(merged, list[0].mesh.material);
    mm.castShadow = list[0].mesh.castShadow; mm.receiveShadow = true;
    scene.add(mm);
    for (const s of list) {
      scene.remove(s.mesh);
      const i = W.camBlockers.indexOf(s.mesh);
      if (i >= 0) W.camBlockers.splice(i, 1);
    }
    if (list[0].cam) W.camBlockers.push(mm);
  }

  return W;
}

function makeSign(text) {
  const c = document.createElement('canvas');
  c.width = 256; c.height = 80;
  const ctx = c.getContext('2d');
  ctx.fillStyle = '#c9a646'; ctx.fillRect(0, 0, 256, 80);
  ctx.fillStyle = '#3a2a10'; ctx.fillRect(6, 6, 244, 68);
  ctx.fillStyle = '#e6c870'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  let fs = 30; do { ctx.font = 'bold ' + fs + 'px Georgia, serif'; } while (ctx.measureText(text).width > 228 && --fs > 12); // langer Text: kleiner statt abgeschnitten
  ctx.fillText(text, 128, 42);
  const t = new THREE.CanvasTexture(c);
  t.colorSpace = THREE.SRGBColorSpace;
  return t;
}

export function makeArmor(M, parts = { helm: true, chest: true, shield: true }) {
  const g = new THREE.Group();
  const add = (geo, m, x, y, z, name) => {
    const mesh = new THREE.Mesh(geo, m);
    mesh.position.set(x, y, z);
    mesh.castShadow = true; mesh.receiveShadow = true;
    if (name) mesh.name = name;
    g.add(mesh);
    return mesh;
  };
  add(new THREE.BoxGeometry(0.9, 0.15, 0.9), M.darkWood, 0, 0.075, 0);
  add(new THREE.CylinderGeometry(0.11, 0.09, 0.85, 8), M.metal, -0.14, 0.58, 0);
  add(new THREE.CylinderGeometry(0.11, 0.09, 0.85, 8), M.metal, 0.14, 0.58, 0);
  add(new THREE.BoxGeometry(0.16, 0.1, 0.3), M.metal, -0.14, 0.2, 0.06);
  add(new THREE.BoxGeometry(0.16, 0.1, 0.3), M.metal, 0.14, 0.2, 0.06);
  add(new THREE.CylinderGeometry(0.3, 0.22, 0.3, 10), M.metal, 0, 1.08, 0);
  if (parts.chest) {
    const ch = new THREE.Group(); ch.name = 'chest';
    const c1 = new THREE.Mesh(new THREE.CylinderGeometry(0.32, 0.27, 0.62, 10), M.metal); c1.castShadow = true;
    const p1 = new THREE.Mesh(new THREE.SphereGeometry(0.17, 8, 6), M.metal); p1.position.set(-0.36, 0.25, 0);
    const p2 = p1.clone(); p2.position.x = 0.36;
    const a1 = new THREE.Mesh(new THREE.CylinderGeometry(0.08, 0.07, 0.6, 7), M.metal); a1.position.set(-0.4, -0.1, 0.05);
    const a2 = a1.clone(); a2.position.x = 0.4;
    ch.add(c1, p1, p2, a1, a2);
    ch.position.y = 1.55;
    g.add(ch);
  }
  if (parts.helm) {
    const hm = new THREE.Group(); hm.name = 'helm';
    const h1 = new THREE.Mesh(new THREE.SphereGeometry(0.2, 10, 8), M.metal); h1.scale.y = 1.2; h1.castShadow = true;
    const v = new THREE.Mesh(new THREE.BoxGeometry(0.22, 0.04, 0.05), new THREE.MeshBasicMaterial({ color: 0x111111 })); v.position.set(0, 0.02, 0.19);
    const plume = new THREE.Mesh(new THREE.ConeGeometry(0.06, 0.35, 6), new THREE.MeshStandardMaterial({ color: 0x8a1a1a })); plume.position.y = 0.33;
    hm.add(h1, v, plume);
    hm.position.y = 2.05;
    g.add(hm);
  }
  if (parts.shield) {
    const sh = new THREE.Mesh(new THREE.CylinderGeometry(0.35, 0.35, 0.05, 6), new THREE.MeshStandardMaterial({ color: 0x7a1414, roughness: 0.6 }));
    sh.rotation.x = Math.PI / 2; sh.position.set(0.48, 1.3, 0.15); sh.name = 'shield'; sh.castShadow = true;
    g.add(sh);
  }
  // Hellebarde
  const pole = new THREE.Mesh(new THREE.CylinderGeometry(0.03, 0.03, 2.6, 5), M.darkWood); pole.position.set(-0.5, 1.4, 0.1);
  const blade = new THREE.Mesh(new THREE.BoxGeometry(0.04, 0.4, 0.3), M.metal); blade.position.set(-0.5, 2.6, 0.2);
  g.add(pole, blade);
  return g;
}
