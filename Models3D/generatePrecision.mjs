// Procedural CAD parts for the side-facing slider-crank assembly, in mm.
import { mkdir, writeFile } from 'node:fs/promises';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
const root=dirname(fileURLToPath(import.meta.url));
const r=Number(process.argv[2]??50), L=Number(process.argv[3]??150);
if(!Number.isFinite(r)||!Number.isFinite(L)||r<30||L<80||L<=r)
  throw Error('Require r >= 30 mm, L >= 80 mm and L > r.');
const out=resolve(process.argv[4]??resolve(root,'precision'));
await mkdir(out,{recursive:true});
const f=x=>Number(x.toFixed(7));
const ring=(x,y,a)=>Array.from({length:48},(_,i)=>{
  const t=-2*Math.PI*i/48; return [f(x+a*Math.cos(t)),f(y+a*Math.sin(t))];
});
const capsule=(d,a)=>{
  const p=[];
  for(let i=0;i<=24;i++){const t=-Math.PI/2+Math.PI*i/24;p.push([f(d+a*Math.cos(t)),f(a*Math.sin(t))]);}
  for(let i=0;i<=24;i++){const t=Math.PI/2+Math.PI*i/24;p.push([f(a*Math.cos(t)),f(a*Math.sin(t))]);}
  return p;
};
const pedestal=[[-16,f(-r-25)],[16,f(-r-25)],[16,0]];
for(let i=1;i<=24;i++){const t=Math.PI*i/24;pedestal.push([f(16*Math.cos(t)),f(16*Math.sin(t))]);}
const metal=(name,rgb)=>` | mat("${name}",color=(${rgb}),metallic=0.8,roughness=0.26)`;
const parts={
  frame:`box(${f(L+2*r+90)},10,70)`,
  pedestal:`extrude2d(${JSON.stringify(pedestal)},-24,-6,holes=${JSON.stringify([ring(0,0,14.2)])})`,
  bearing:'pipe(14,4.2,16,segs=64)',
  crank:`extrude2d(${JSON.stringify(capsule(r,12))},-5,5,holes=${JSON.stringify([ring(0,0,4.2),ring(r,0,4.2)])})`,
  rodShaft:`cyl(4.5,${f(L-14)},segs=64,axis=x)`,
  rodEye:'pipe(9.5,4.2,8,segs=64)',
  slider:`extrude2d([[-16,-10],[16,-10],[16,10],[-16,10]],-7,7,holes=${JSON.stringify([ring(0,0,4.2)])})`,
  pin:'cyl(4,24,segs=64)',
  longPin:'cyl(4,30,segs=64)',
  guideSupport:`box(14,${f(r+3)},30)`,
  pedestalFoot:'box(48,4,54)',
  guideBed:`box(${f(2*r+42)},6,32)`,
  rail:`cyl(3,${f(2*r+40)},segs=64,axis=x)`,
  boltY:'cyl(3.4,2.5,segs=6,axis=y)',
  boltZ:'cyl(5.5,2,segs=6)',
  washer:'pipe(7,4.2,1.2,segs=48)'
};
const colors={frame:'0.24,0.34,0.36',pedestal:'0.30,0.42,0.44',bearing:'0.72,0.76,0.77',
  crank:'0.58,0.62,0.62',rodShaft:'0.78,0.81,0.81',rodEye:'0.62,0.66,0.66',
  slider:'0.55,0.60,0.60',pin:'0.79,0.82,0.82',longPin:'0.79,0.82,0.82',
  guideSupport:'0.27,0.38,0.40',pedestalFoot:'0.27,0.38,0.40',guideBed:'0.33,0.43,0.45',rail:'0.74,0.78,0.78',
  boltY:'0.67,0.71,0.71',boltZ:'0.67,0.71,0.71',washer:'0.68,0.72,0.72'};
for(const [name,shape] of Object.entries(parts))
  await writeFile(resolve(out,`${name}.sculta`),`units("mm")\n${name} = ${shape}${metal(name,colors[name])}\n`);
await writeFile(resolve(out,'dimensions.json'),JSON.stringify({r,L,unit:'mm'},null,2)+'\n');
