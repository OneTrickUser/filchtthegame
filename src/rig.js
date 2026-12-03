// Lädt die in Blender erzeugten Figuren (im Bundle eingebettet → funktioniert auch per Doppelklick).
// Die Modelle sind mit meshopt komprimiert (npm run pack), das macht game.js ca. 6x kleiner.
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js';
import { MeshoptDecoder } from 'three/examples/jsm/libs/meshopt_decoder.module.js';
import * as SkeletonUtils from 'three/examples/jsm/utils/SkeletonUtils.js';
import studentGlb from '../assets/packed/student.glb';
import filchGlb from '../assets/packed/filch.glb';
import adultGlb from '../assets/packed/adult.glb';
import elfGlb from '../assets/packed/elf.glb';

const MODELS = {};
export async function loadModels() {
  const loader = new GLTFLoader();
  loader.setMeshoptDecoder(MeshoptDecoder);
  for (const [k, bin] of Object.entries({ student: studentGlb, filch: filchGlb, adult: adultGlb, elf: elfGlb })) {
    const buf = bin.buffer.slice(bin.byteOffset, bin.byteOffset + bin.byteLength);
    MODELS[k] = await loader.parseAsync(buf, '');
  }
}
export function instantiate(name) { return SkeletonUtils.clone(MODELS[name].scene); }
