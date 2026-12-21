import { spawnSync } from 'node:child_process';
import { readFile, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
const here=dirname(fileURLToPath(import.meta.url));
const cli=resolve(here,'../Tools/ScultaRuntime/node_modules/sculta-3d/bin/sculta.mjs');
const r=Number(process.argv[2]??50), L=Number(process.argv[3]??150);
const out=resolve(process.argv[4]??resolve(here,'precision'));
function run(args) {
  const p=spawnSync(process.execPath,args,{encoding:'utf8',maxBuffer:16*1024*1024});
  if(p.error||p.status!==0) throw Error(p.error?.message||p.stderr||p.stdout||'Sculta failed');
}
run([resolve(here,'generatePrecision.mjs'),String(r),String(L),out]);
const names=['frame','pedestal','bearing','crank','rodShaft','rodEye','slider','pin','longPin',
  'guideSupport','pedestalFoot','guideBed','rail','boltY','boltZ','washer'];
for(const name of names)
  run([cli,'eval','--unit','mm','--out',resolve(out,name+'.stl'),resolve(out,name+'.sculta')]);
const placements=[
  ['frame','frame',[L/2,-r-30,0]],['pedestal','pedestal',[0,0,0]],
  ['bearing','bearing',[0,0,-14]],['crank','crank',[0,0,0]],
  ['shaft','rodShaft',[r+L/2,0,10]],['eyeA','rodEye',[r,0,10]],
  ['eyeB','rodEye',[r+L,0,10]],['slider','slider',[r+L,0,22]],
  ['pinO','pin',[0,0,-6]],['pinA','pin',[r,0,4]],['pinB','longPin',[r+L,0,15]],
  ['foot','pedestalFoot',[0,-r-23,-15]],
  ['support1','guideSupport',[L-r-9,-r/2-23.5,17]],
  ['support2','guideSupport',[L+r+9,-r/2-23.5,17]],['bed','guideBed',[L,-19,17]],
  ['rail1','rail',[L,-13,17]],['rail2','rail',[L,-13,27]],
  ['washerO','washer',[0,0,5.6]],['capO','boltZ',[0,0,7.2]],
  ['washerA','washer',[r,0,14.6]],['capA','boltZ',[r,0,16.2]],
  ['washerB','washer',[r+L,0,29.6]],['capB','boltZ',[r+L,0,31.2]]
];
let i=0;
for(const x of [-22,22]) for(const z of [-25,-5])
  placements.push(['bolt'+(++i),'boltY',[x,-r-19.75,z]]);
for(const x of [L-r-15,L+r+15]) for(const z of [4,30])
  placements.push(['bolt'+(++i),'boltY',[x,-14.75,z]]);
let scene='units("mm")\n';
for(const [instance,name,xyz] of placements) {
  const src=(await readFile(resolve(out,name+'.sculta'),'utf8')).split('\n')
    .find(s=>s.startsWith(name+' ='));
  scene+=src.replace(name+' =',instance+' =')+' | move('+xyz.join(',')+')\n';
}
await writeFile(resolve(out,'assembly.sculta'),scene);
run([cli,'eval','--unit','mm','--scene','--out',resolve(out,'assembly.glb'),
  '--render',resolve(out,'preview.png'),resolve(out,'assembly.sculta')]);
console.log('Precision assembly built in '+out);
