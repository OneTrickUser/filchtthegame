// Figurenliste pro Schuljahr (Hauptfiguren). Jede Figur = Bauplan für makeChar().
// Schüler wachsen von Jahr zu Jahr (größer, Kopf relativ kleiner).

const GRY = { house1: '#8a1414', house2: '#d8a830' };
const SLY = { house1: '#1a5a2a', house2: '#b8bcc0' };
const RAV = { house1: '#1a2a6a', house2: '#a87a3a' };
const HUF = { house1: '#d8b020', house2: '#1a1a1a' };

const kid = (y, o) => ({ base: 'student', scale: 0.93 + 0.025 * (y - 1), headScale: 1 - 0.015 * (y - 1), tie: true, sweater: '#6a6a70', ...o });
const casual = (o) => ({ robeOn: false, tie: false, crest: false, skirtOn: false, trousers: '#2a3a5a', ...o });

const harry = (y) => kid(y, { ...GRY, hair: '#241a14', hairStyle: 'mop', iris: '#3a8a4a', scar: true, acc: ['glasses'], seed: 11, ...(y === 7 ? casual({ sweater: '#4a4038' }) : {}) });
const ron = (y) => kid(y, { ...GRY, hair: '#c0602a', hairStyle: y >= 5 ? 'long' : 'mop', freckles: true, iris: '#4a7ab0', seed: 21, scale: 0.95 + 0.03 * (y - 1),
  ...(y === 1 ? { sweater: '#7a1c1c', letter: 'R', tie: false } : {}), ...(y === 7 ? casual({ sweater: '#6a3a2a' }) : {}) });
const hermine = (y) => kid(y, { ...GRY, female: true, head: 'f', hair: '#6a4426', hairStyle: y >= 5 ? 'straight' : 'long', iris: '#6a4a2a', skirtOn: true, trousers: '#5a5a62', seed: 31,
  ...(y === 7 ? casual({ sweater: '#7a4a5a' }) : {}) });
const neville = (y) => kid(y, { ...GRY, head: 'r', hair: '#6a4a2c', hairStyle: 'side', iris: '#5a7a9a', seed: 41, ...(y === 7 ? casual({ sweater: '#5a4a3a', scars: true }) : {}) });
const draco = (y) => kid(y, { ...SLY, hair: '#e8e0c0', hairStyle: 'slick', iris: '#8a9098', smirk: 1.2, smile: 0.1, seed: 51,
  ...(y === 6 ? casual({ sweater: '#141418', trousers: '#141418', shirt: '#1a1a1e' }) : {}) });
const ginny = (y) => kid(y - 1, { ...GRY, female: true, head: 'f', hair: '#b84a20', hairStyle: 'straight', iris: '#6a5030', freckles: true, skirtOn: true, trousers: '#5a5a62', seed: 61 });
const luna = (y) => kid(y - 1, { ...RAV, female: true, head: 'f', hair: '#e0d098', hairStyle: 'straight', iris: '#8ab0d0', acc: ['radish'], skirtOn: true, trousers: '#5a5a62', seed: 71, face: { eyeW: 0.21, eyeH: 0.14, irisR: 0.095 } });
const cedric = { ...kid(6, { ...HUF, hair: '#7a5232', hairStyle: 'tousled', iris: '#5a6a4a', seed: 81, scale: 1.1 }) };
const cho = { ...kid(5, { ...RAV, female: true, head: 'f', hair: '#141414', hairStyle: 'straight', iris: '#3a2a1a', skin: '#f0d4ae', skirtOn: true, trousers: '#5a5a62', seed: 91 }) };
const krum = { ...kid(7, { hair: '#1a1612', hairStyle: 'buzz', iris: '#3a2a1a', robe: '#7a1a1a', lining: '#4a1010', crest: false, tie: false, sweater: '#5a1414', scale: 1.15, width: 1.1, seed: 101, smile: -0.2 }) };
const fleur = { ...kid(7, { female: true, head: 'f', hair: '#ece4c8', hairStyle: 'straight', iris: '#5a8ad0', robe: '#7aa0d8', lining: '#a8c4ea', crest: false, tie: false, sweater: '#7aa0d8', skirtOn: true, trousers: '#c8d4ea', acc: ['beauxhat'], seed: 111, robeRough: 0.5 }) };

const A = (o) => ({ base: 'adult', crest: false, ...o });
const dumbledore = (y) => A({ head: 'o', hairStyle: 'longwhite', hair: '#e8e4dc', beard: 'long', beardCol: '#ece8e0', iris: '#5a8ad8', acc: ['halfmoon'], robe: '#5a3a7a', stars: 'rgba(216,192,112,0.7)', lining: '#3a2450', wrinkles: true, smile: 0.3, scale: 1.03, seed: 201, blackHand: y === 6 });
const mcgonagall = A({ female: true, head: 'f', hairStyle: 'bun', hair: '#4a4448', robe: '#1e4a2a', lining: '#0e2a16', acc: ['witchhat', 'squareglasses'], hatColor: 0x1e4a2a, wrinkles: true, iris: '#4a6a5a', smile: -0.1, seed: 211, face: { lipUp: 0.5, lipLo: 0.5 } });
const snape = A({ head: 'o', hairStyle: 'straight', hair: '#121214', robe: '#0e0e10', lining: '#0e0e10', vest: '#0e0e10', skin: '#e4d2bc', iris: '#141414', smile: -0.3, seed: 221, hairRough: 0.4 });
const hagrid = A({ head: 'r', hairStyle: 'bushy', hair: '#2e2016', beard: 'bushy', beardCol: '#3a281a', robe: '#5a3e26', lining: '#3a2818', scale: 1.38, width: 1.45, headScale: 0.86, iris: '#2a1a10', skin: '#dcaa8a', smile: 0.5, seed: 231, dirt: 0.4 });
const quirrell = A({ head: 'm', robe: '#3a2a3a', lining: '#5a2a6a', acc: ['turban'], iris: '#5a6a8a', smile: -0.1, seed: 241, face: { browUp: 0.16 } });
const lockhart = A({ head: 'm', hairStyle: 'curly', hair: '#e0b860', iris: '#4a8ae0', robe: '#9a7ab8', lining: '#e0c060', teeth: true, smile: 1, seed: 251, robeRough: 0.5 });
const lucius = (y) => A({ head: 'm', hairStyle: 'straight', hair: '#ece6d0', robe: '#0e0e10', lining: '#1a3a20', vest: '#141414', cane: true, iris: '#9098a0', smile: -0.2, smirk: 0.6, seed: 261, ...(y === 7 ? { bags: true, dirt: 0.4 } : {}) });
const dobby = { base: 'elf', robe: '#c8bea8', iris: '#3f8a3a', seed: 271 };
const lupin = A({ head: 'm', hairStyle: 'short', hair: '#7a5a3a', beard: 'mustache', beardCol: '#6a4a30', scars: true, robe: '#5a4a38', lining: '#3a3024', vest: '#5a4a3a', dirt: 0.45, iris: '#7a6a3a', bags: true, seed: 281 });
const sirius = (y) => A({ head: 'o', hairStyle: 'wild', hair: '#1a1614', beard: 'goatee', beardCol: '#1a1614', iris: '#3a3a4a', seed: 291,
  ...(y === 3 ? { skin: '#dcc4ac', robe: '#3a3432', lining: '#2a2420', dirt: 0.6, bags: true } : { robe: '#2a2026', lining: '#5a1a2a', smile: 0.3 }) });
const pettigrew = A({ head: 'r', hairStyle: 'thin', hair: '#7a6a5a', scale: 0.85, width: 1.15, robe: '#4a4236', lining: '#2a241e', iris: '#4a3a2a', teeth: true, smile: 0.2, seed: 301 });
const trelawney = A({ female: true, head: 'f', hairStyle: 'bigcurly', hair: '#8a6a4a', acc: ['bigglasses'], robe: '#8a6a3a', lining: '#7a2a4a', iris: '#7a8a9a', seed: 311, face: { eyeW: 0.2, eyeH: 0.13, irisR: 0.09 } });
const moody = A({ head: 'o', hairStyle: 'wild', hair: '#a89e8e', acc: ['magiceye'], scars: true, robe: '#3a3028', lining: '#2a2018', vest: '#3a3028', iris: '#5a4a3a', smile: -0.4, seed: 321, dirt: 0.5 });
const voldemort = A({ head: 's', skin: '#e8e4e0', iris: '#c02020', slits: true, robe: '#0c0c0e', lining: '#0c0c0e', vest: '#0c0c0e', scale: 1.04, seed: 331, wandColor: 0xd8d0c0,
  face: { slitPupil: true, sclera: '#efe6dc', lip: '#d8ccc8', mouthLine: 'rgba(90,60,60,0.8)', brow: 'rgba(0,0,0,0)', lipUp: 0.2, lipLo: 0.2, smile: -0.1, socketCol: 'rgba(120,90,110,0.35)' } });
const umbridge = A({ female: true, head: 'r', hairStyle: 'curly', hair: '#9a7a5a', acc: ['bow'], robe: '#e8a0b8', lining: '#f4c8d8', vest: '#f0b0c8', scale: 0.86, width: 1.25, smile: 0.7, lip: '#d06a8a', iris: '#6a4a3a', seed: 341, robeRough: 0.6 });
const tonks = A({ female: true, head: 'f', hairStyle: 'spiky', hair: '#e858a8', robe: '#2a2228', lining: '#4a3a40', vest: '#2a2228', iris: '#5a3a2a', smile: 0.5, seed: 351, robeRough: 0.45 });
const bellatrix = A({ female: true, head: 'f', hairStyle: 'bigcurly', hair: '#141214', robe: '#141016', lining: '#2a1a2a', vest: '#141016', eyeShadow: 'rgba(40,20,30,0.55)', iris: '#2a1a14', lip: '#7a2a3a', skin: '#ecdcd0', smile: 0.2, smirk: 1, seed: 361, bags: true });
const slughorn = A({ head: 'r', hairStyle: 'thin', hair: '#d8d0c0', beard: 'walrus', beardCol: '#d8d0c0', robe: '#4a3a2a', lining: '#7a5a2a', vest: '#6a4a2a', width: 1.35, iris: '#6a7a5a', smile: 0.5, seed: 371, robeRough: 0.6 });

export const ROSTER = [
  { year: 1, title: 'Der Stein der Weisen', chars: [['Harry', harry(1)], ['Ron', ron(1)], ['Hermine', hermine(1)], ['Neville', neville(1)], ['Draco', draco(1)], ['Dumbledore', dumbledore(1)], ['McGonagall', mcgonagall], ['Snape', snape], ['Hagrid', hagrid], ['Quirrell', quirrell]] },
  { year: 2, title: 'Die Kammer des Schreckens', chars: [['Harry', harry(2)], ['Ron', ron(2)], ['Hermine', hermine(2)], ['Ginny', ginny(2)], ['Draco', draco(2)], ['Lockhart', lockhart], ['Lucius Malfoy', lucius(2)], ['Dobby', dobby], ['Dumbledore', dumbledore(2)], ['Hagrid', hagrid]] },
  { year: 3, title: 'Der Gefangene von Askaban', chars: [['Harry', harry(3)], ['Ron', ron(3)], ['Hermine', hermine(3)], ['Lupin', lupin], ['Sirius', sirius(3)], ['Pettigrew', pettigrew], ['Trelawney', trelawney], ['Snape', snape], ['Draco', draco(3)]] },
  { year: 4, title: 'Der Feuerkelch', chars: [['Harry', harry(4)], ['Ron', ron(4)], ['Hermine', hermine(4)], ['Cedric', cedric], ['Cho', cho], ['Krum', krum], ['Fleur', fleur], ['Moody', moody], ['Voldemort', voldemort], ['Dumbledore', dumbledore(4)]] },
  { year: 5, title: 'Der Orden des Phönix', chars: [['Harry', harry(5)], ['Ron', ron(5)], ['Hermine', hermine(5)], ['Ginny', ginny(5)], ['Luna', luna(5)], ['Neville', neville(5)], ['Umbridge', umbridge], ['Sirius', sirius(5)], ['Tonks', tonks], ['Bellatrix', bellatrix]] },
  { year: 6, title: 'Der Halbblutprinz', chars: [['Harry', harry(6)], ['Ron', ron(6)], ['Hermine', hermine(6)], ['Ginny', ginny(6)], ['Draco', draco(6)], ['Slughorn', slughorn], ['Dumbledore', dumbledore(6)], ['Snape', snape], ['Bellatrix', bellatrix]] },
  { year: 7, title: 'Die Heiligtümer des Todes', chars: [['Harry', harry(7)], ['Ron', ron(7)], ['Hermine', hermine(7)], ['Neville', neville(7)], ['Voldemort', voldemort], ['Bellatrix', bellatrix], ['Snape', snape], ['McGonagall', mcgonagall], ['Lucius Malfoy', lucius(7)], ['Dobby', dobby]] },
];

// Prolog: Vertrauensschüler, der Filch am Bahnhof abholt, und ein Schüler mit Stinkbombe
export const PERCY = kid(5, { ...GRY, hair: '#c0602a', hairStyle: 'side', freckles: true, acc: ['glasses'], iris: '#4a7ab0', seed: 24, scale: 1.08, smile: 0.1 });
export const BOMBER = kid(2, { ...SLY, hair: '#4a3020', hairStyle: 'mop', iris: '#5a4030', seed: 612, smirk: 0.8 });
