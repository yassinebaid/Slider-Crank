// Generate separate Sculta solids for the inline slider-crank. Units: mm.
// Usage: node Models3D/generate.mjs [radius] [rodLength] [outputDirectory]
import { mkdir, writeFile } from 'node:fs/promises';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = dirname(fileURLToPath(import.meta.url));
const r = Number(process.argv[2] ?? 50), L = Number(process.argv[3] ?? 150);
if (!Number.isFinite(r) || !Number.isFinite(L) || r < 30 || L < 80 || L <= r)
  throw new Error('3D assembly requires r >= 30 mm, L >= 80 mm and L > r.');
const out = resolve(process.argv[4] ?? resolve(root, 'generated'));
await mkdir(out, { recursive: true });
const fmt = x => Number(x.toFixed(7));
const ring = (cx, cy, rad, n=32) => Array.from({length:n}, (_,i) => {
  const a = -2*Math.PI*i/n;
  return [fmt(cx+rad*Math.cos(a)), fmt(cy+rad*Math.sin(a))];
});
function capsule(length, radius) {
  const p=[];
  for(let i=0;i<=16;i++){const a=-Math.PI/2+Math.PI*i/16; p.push([fmt(length+radius*Math.cos(a)),fmt(radius*Math.sin(a))]);}
  for(let i=0;i<=16;i++){const a=Math.PI/2+Math.PI*i/16; p.push([fmt(radius*Math.cos(a)),fmt(radius*Math.sin(a))]);}
  return p;
}
const profile = (name, length, width, depth, bore, color) =>
  `${name} = extrude2d(${JSON.stringify(capsule(length,width))}, ${-depth/2}, ${depth/2}, holes=${JSON.stringify([ring(0,0,bore),ring(length,0,bore)])}) | mat("${name}", color=(${color}), metallic=0.65, roughness=0.3)`;
const parts = {
  crank: profile('crank',r,Math.min(12,r/4),10,4,'0.12,0.65,0.88'),
  rod: profile('rod',L,Math.min(10,L/10),8,4,'0.92,0.58,0.15'),
  slider: `slider = extrude2d([[-12,-12],[12,-12],[12,12],[-12,12]], -9, 9, holes=${JSON.stringify([ring(0,0,4)])}) | mat("slider", color=(0.22,0.78,0.52), metallic=0.5)`,
  pin: 'pin = cyl(4, 24, segs=48) | mat("pin", color=(0.75,0.80,0.86), metallic=0.8)',
  guide: `guide = box(${fmt(2*r+40)}, 5, 24) | mat("guide", color=(0.28,0.34,0.43), metallic=0.6)`,
  base: `base = box(${fmt(L+2*r+60)}, ${fmt(Math.max(65,r+30))}, 8) | mat("base", color=(0.22,0.26,0.33), metallic=0.5)`,
  bearing: 'bearing = pipe(12,4.2,10,segs=48) | mat("bearing",color=(0.70,0.78,0.75),metallic=0.8)',
  bolt: 'bolt = cyl(3,2.5,segs=6) | mat("bolt",color=(0.76,0.84,0.80),metallic=0.8)',
  crankRib: `crankRib = box(${fmt(r*0.42)},3,1) | mat("crankRib",color=(0.43,0.85,0.94),metallic=0.6)`,
  rodRib: `rodRib = box(${fmt(L*0.55)},4,1) | mat("rodRib",color=(1,0.77,0.35),metallic=0.6)`,
  sliderCap: 'sliderCap = pipe(7,4.2,1.2,segs=48) | mat("sliderCap",color=(0.70,0.83,0.76),metallic=0.7)'
};
for (const [name, code] of Object.entries(parts))
  await writeFile(resolve(out, `${name}.sculta`), `units("mm")\n${code}\n`);
await writeFile(resolve(out, 'dimensions.json'), JSON.stringify({r,L,unit:'mm'},null,2)+'\n');
