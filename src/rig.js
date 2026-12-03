// Lädt die in Blender erzeugten Figuren (im Bundle eingebettet → funktioniert auch per Doppelklick)
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js';
import * as SkeletonUtils from 'three/examples/jsm/utils/SkeletonUtils.js';
import studentGlb from '../assets/student.glb';
import filchGlb from '../assets/filch.glb';
import adultGlb from '../assets/adult.glb';
import elfGlb from '../assets/elf.glb';

const MODELS = {};
export async function loadModels() {
  const loader = new GLTFLoader();
  for (const [k, bin] of Object.entries({ student: studentGlb, filch: filchGlb, adult: adultGlb, elf: elfGlb })) {
    const buf = bin.buffer.slice(bin.byteOffset, bin.byteOffset + bin.byteLength);
    MODELS[k] = await loader.parseAsync(buf, '');
  }
}
export function instantiate(name) { return SkeletonUtils.clone(MODELS[name].scene); }
