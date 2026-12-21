// Build Sculta source solids and STL meshes. No global installation is needed.
import { spawnSync } from 'node:child_process';
import { readFile, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
const here = dirname(fileURLToPath(import.meta.url));
const cli = resolve(here,'../Tools/ScultaRuntime/node_modules/sculta-3d/bin/sculta.mjs');
const r=Number(process.argv[2] ?? 50), L=Number(process.argv[3] ?? 150);
const out=resolve(process.argv[4] ?? resolve(here,'generated'));
function run(args) {
  const p=spawnSync(process.execPath,args,{encoding:'utf8',maxBuffer:16*1024*1024});
  if(p.error || p.status!==0) throw new Error(p.error?.message || p.stderr || p.stdout || `Exit ${p.status}`);
  process.stdout.write(p.stdout);
}
run([resolve(here,'generate.mjs'),String(r),String(L),out]);
const names=['crank','rod','slider','pin','guide','base','bearing','bolt','crankRib','rodRib','sliderCap'];
for(const name of names) run([cli,'eval','--unit','mm','--out',resolve(out,`${name}.stl`),resolve(out,`${name}.sculta`)]);
// Assembly preview at theta=0. Individual STL files retain their local origins.
const placements={crank:[0,0,-5],rod:[r,0,5],slider:[r+L,0,5],pin:[0,0,-8],guide:[L,15,-8],base:[(L+r)/2,0,-24],
  bearing:[0,0,-15],bolt:[L-r*0.72,-15,5.25],crankRib:[r/2,0,0.5],rodRib:[r+L/2,0,9.5],sliderCap:[r+L,0,14.6]};
let scene='units("mm")\n';
for(const name of names) {
  const src=(await readFile(resolve(out,`${name}.sculta`),'utf8')).split('\n').find(s=>s.startsWith(`${name} =`));
  scene+=`${src} | move(${placements[name].join(',')})\n`;
}
scene+='pinA = cyl(4,24,segs=48,at=('+r+',0,0)) | mat("pinA",color=(0.75,0.80,0.86),metallic=0.8)\n';
scene+='pinB = cyl(4,24,segs=48,at=('+(r+L)+',0,5)) | mat("pinB",color=(0.75,0.80,0.86),metallic=0.8)\n';
scene+='guide2 = box('+(2*r+40)+',5,24,at=('+L+',-15,-8)) | mat("guide2",color=(0.28,0.34,0.43),metallic=0.6)\n';
let i=0;
for(const x of [L-r*0.72,L+r*0.72]) for(const y of [-15,15]) {
  if(i++) scene+=`bolt${i} = cyl(3,2.5,segs=6,at=(${x},${y},5.25)) | mat("fastener",color=(0.76,0.84,0.80),metallic=0.8)\n`;
}
await writeFile(resolve(out,'assembly.sculta'),scene);
run([cli,'eval','--unit','mm','--scene','--out',resolve(out,'assembly.glb'),'--render',resolve(out,'preview.png'),resolve(out,'assembly.sculta')]);
