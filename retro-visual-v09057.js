/* v0.9057: self-contained raster pixel paintings. Original fictional game artwork, not archival photographs. */
(()=>{
const hash=s=>[...String(s)].reduce((a,c)=>(Math.imul(a,31)+c.codePointAt(0))>>>0,2166136261);
const cache=new Map();
function canvas(w,h){const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d');g.imageSmoothingEnabled=false;return {c,g}}
function fill(g,c,x,y,w,h){g.fillStyle=c;g.fillRect(Math.round(x),Math.round(y),Math.max(1,Math.round(w)),Math.max(1,Math.round(h)))}
function poly(g,c,points){g.fillStyle=c;g.beginPath();points.forEach(([x,y],i)=>i?g.lineTo(Math.round(x),Math.round(y)):g.moveTo(Math.round(x),Math.round(y)));g.closePath();g.fill()}
function line(g,c,x,y,a,b,w=1){let dx=Math.abs(a-x),sx=x<a?1:-1,dy=-Math.abs(b-y),sy=y<b?1:-1,e=dx+dy;for(;;){fill(g,c,x,y,w,w);if(x===a&&y===b)break;const q=2*e;if(q>=dy){e+=dy;x+=sx}if(q<=dx){e+=dx;y+=sy}}}
function rng(seed){return n=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed%n}}
const skyDawn=['#1b293e','#293c50','#415469','#626e77','#8a827d','#b59b86','#d9b18a','#ecd0a0'];
const skyDay=['#253c4f','#355268','#526e7d','#6f8990','#9baaa2','#b5b8a7'];
function sea(g,w,h,horizon,seed,dawn){
 const rand=rng(seed),sky=dawn?skyDawn:skyDay;
 for(let y=0;y<horizon;y++){const at=Math.min(sky.length-1,Math.floor(y*sky.length/horizon));fill(g,sky[at],0,y,w,1)}
 // stepped clouds; layered silhouettes, textured edges rather than simple rectangles.
 for(let n=0;n<16;n++){const x=rand(w),y=5+rand(Math.max(1,horizon-14)),length=15+rand(56),height=2+rand(5);const shade=dawn?(y>horizon*.54?'#c0a08a':'#52616f'):'#83969a';
  for(let k=0;k<height;k++){const off=Math.abs(k-Math.floor(height/2))*3+rand(5);fill(g,shade,x+off,y+k,Math.max(1,length-off*2),1)}}
 const water=['#526d76','#416373','#31576a','#29485b','#203d50','#183242'];
 for(let y=horizon;y<h;y++){let i=Math.min(water.length-1,Math.floor((y-horizon)*water.length/(h-horizon)));fill(g,water[i],0,y,w,1)}
 for(let y=horizon+2;y<h;y++){let depth=(y-horizon)/(h-horizon),n=3+Math.floor(depth*9);for(let k=0;k<n;k++){let x=rand(w),len=2+rand(6+Math.round(depth*18));fill(g,k%3===0?'#638891':k%3===1?'#406879':'#142e40',x,y,len,1);if(depth>.65&&k%4===0)fill(g,'#91a5a0',x+2,y-1,Math.max(1,len/3),1)}}
}
const tones={shade:'#243640',low:'#43545b',mid:'#71817e',light:'#a6ada0',edge:'#d8cfb2',warm:'#c1ae88',ink:'#162c36'};
function vessel(g,type,x,y,w,seed){
 // 160-unit hull coordinates, native pixel rendering and distinctive silhouettes.
 const sc=w/160;const u=v=>Math.round(v*sc),X=v=>Math.round(x+v*sc),Y=v=>Math.round(y+v*sc);
 const R=(c,a,b,ww,hh)=>fill(g,c,X(a),Y(b),u(ww),u(hh)),P=(c,pts)=>poly(g,c,pts.map(([a,b])=>[X(a),Y(b)])),L=(c,a,b,d,e,ww=1)=>line(g,c,X(a),Y(b),X(d),Y(e),Math.max(1,u(ww)));
 const T=tones,rand=rng(seed),large=type==='BB'||type==='SB',carrier=type==='CV',sub=type==='SS',aux=type==='AO',cruiser=['CA','CL'].includes(type);
 // Hull seen from slightly above, with deck edge, bow flare and shadowed lower belt.
 P(T.ink,[[0,1],[12,-5],[146,-5],[160,0],[148,12],[17,12],[8,8]]);
 P(T.low,[[4,0],[15,-6],[145,-6],[158,0],[145,7],[16,8]]);
 P(T.mid,[[9,-1],[22,-8],[140,-8],[153,-2],[140,1],[19,3]]);
 P(T.warm,[[18,-7],[139,-7],[150,-2],[141,0],[21,1],[11,-1]]);
 L(T.edge,12,-2,145,-2);L('#8c5947',19,9,142,8);L('#101f2b',20,12,141,12);
 for(let a=20;a<140;a+=5){R(T.shade,a,3,2,1);if(rand(3)===0)R(T.edge,a,0,1,1)}
 const block=(a,b,ww,hh)=>{R(T.low,a,b,ww,hh);R(T.mid,a,b,ww-2,hh-1);R(T.light,a,b,ww,2);R(T.shade,a+ww-3,b+2,2,hh-2)};
 const gun=(a,b,dir,n)=>{P(T.shade,[[a-7,b+5],[a-5,b-1],[a+5,b-1],[a+8,b+5]]);P(T.light,[[a-6,b+3],[a-4,b-2],[a+4,b-2],[a+7,b+3]]);R(T.mid,a-6,b+3,13,2);for(let i=0;i<n;i++)L(T.edge,a+dir*3,b+i-1,a+dir*16,b+i-3);R(T.ink,a-5,b+5,12,1)};
 const mast=(a,b)=>{L(T.edge,a,b,a,-9);L(T.light,a-7,b+8,a+7,b+8);L(T.low,a-5,b+8,a,b+1);L(T.low,a+5,b+8,a,b+1);R(T.edge,a-1,b-2,3,2)};
 const funnel=(a,b)=>{P(T.low,[[a-5,-8],[a-4,b],[a+4,b],[a+6,-8]]);R(T.mid,a-3,b+3,3,-b-12);R(T.ink,a-4,b,9,3);R(T.edge,a-3,b+3,7,1)};
 if(carrier){
  P(T.light,[[4,-9],[18,-15],[146,-15],[158,-11],[146,-7],[13,-7]]);P('#687777',[[14,-11],[143,-14],[151,-11],[139,-9],[17,-9]]);
  for(let a=20;a<141;a+=13)R(T.edge,a,-11,7,1);
  block(104,-28,22,15);block(107,-33,15,6);R(T.ink,110,-30,10,2);mast(116,-45);
  for(const a of [27,47,67]){R(T.ink,a,-15,14,2);R(T.light,a+6,-18,2,8);R(T.edge,a+2,-15,10,1)}
 }else if(sub){
  P(T.low,[[10,-3],[25,-13],[52,-15],[125,-15],[148,-10],[156,-3],[140,2],[24,2]]);P(T.mid,[[18,-7],[34,-13],[126,-13],[145,-8],[138,-5],[32,-5]]);L(T.light,30,-13,129,-13);block(68,-23,26,9);block(74,-27,14,5);L(T.edge,82,-27,82,-39);L(T.edge,82,-39,90,-39);
 }else if(aux){
  for(let a=22;a<100;a+=24){block(a,-12,19,7);R(T.ink,a+3,-11,12,2)}block(112,-24,25,17);block(115,-29,18,5);R(T.ink,117,-26,14,2);funnel(134,-30);mast(43,-32);mast(99,-37);L(T.light,43,-28,99,-33);L(T.low,43,-22,77,-8);
 }else{
  block(54,-15,56,9);block(58,-22,35,9);block(61,large?-32:-27,20,10);block(64,large?-37:-31,14,6);R(T.ink,65,large?-34:-28,11,2);
  mast(71,large?-48:-39);funnel(96,large?-30:-24);if(large||type==='CA')funnel(111,-24);if(type==='DD')R(T.ink,115,-12,12,3);
  gun(23,-12,-1,large?3:cruiser?2:1);if(large||type==='CA')gun(42,-17,-1,large?3:2);gun(136,-12,1,large?3:cruiser?2:1);if(large)gun(119,-17,1,3);
  for(const a of [49,82,112]){R(T.light,a,-10,4,2);L(T.edge,a+2,-10,a+7,-12)}
  L(T.low,71,large?-45:-36,108,-25)
 }
 for(let a=5;a<153;a+=3)if(rand(3)===0)R('#9bb5b1',a,13,3,1);
 L('#c0c8b5',9,14,142,14);L('#628995',17,17,110,17);
}
function wrap(key,w,h,cls,label,draw){if(cache.has(key))return cache.get(key);const {c,g}=canvas(w,h);draw(g);const url=c.toDataURL('image/png');const result='<svg class="'+cls+'" viewBox="0 0 '+w+' '+h+'" shape-rendering="crispEdges" role="img" aria-label="'+html8(label)+'"><image width="'+w+'" height="'+h+'" href="'+url+'" style="image-rendering:pixelated"/></svg>';cache.set(key,result);return result}
function title(){return wrap('title',384,176,'sd28Scene sd67Title','해양패권 · 새벽 함대 창작 도트 삽화',g=>{
 sea(g,384,176,88,42039,true);poly(g,'#e5c299',[[37,68],[40,63],[49,60],[62,60],[72,65],[75,69],[75,87],[37,87]]);
 poly(g,'#56636b',[[0,89],[0,82],[19,78],[29,82],[45,80],[66,84],[84,79],[110,84],[138,87],[138,92],[0,92]]);
 poly(g,'#485b66',[[235,89],[256,81],[270,79],[288,84],[307,77],[328,83],[354,76],[371,81],[384,79],[384,93],[235,93]]);
 vessel(g,'DD',256,103,81,5);vessel(g,'CV',-9,116,124,8);vessel(g,'BB',108,133,250,19);
 for(let k=0;k<70;k++){const x=(k*31)%384,y=153+(k*17)%22;fill(g,k%4?'#365e70':'#7c9a9b',x,y,4+k%12,1)}
 fill(g,'#b69d72',0,0,384,1);fill(g,'#745c47',0,175,384,1)
 })}
function ship(q){const t=q.abbr||'DD';return wrap('ship:'+t,192,64,'ship-art sd26Ship sd47Ship sd67Ship',t+' · 창작 도트 함정 삽화',g=>{sea(g,192,64,35,hash(t),false);vessel(g,t,10,44,174,hash(t+'art'))})}
window.sd26Ship=ship;
const oldShip=shipArt;shipArt=t=>window.sd26PixelArt?ship({abbr:t}):oldShip(t);
const brand=document.querySelector('.home-brand09');if(brand){const old=brand.querySelector('.sd28Scene');if(old)old.outerHTML=title();else brand.insertAdjacentHTML('beforeend',title())}
const css=document.createElement('style');css.textContent=`
#home09 .sd67Title{display:block;max-width:720px;width:100%;max-height:none;height:auto;margin:12px auto 6px;border:2px solid #b69d72;box-shadow:0 0 0 3px #172d39}
body.sd26-retro #home09 .home-brand09{background:#162b3a;border:1px solid #8a795b;padding:14px}
body.sd26-retro #home09 .home-brand09 h1{color:#ead2a1;text-shadow:2px 2px #111e2b;letter-spacing:.16em;font-weight:900}
body.sd26-retro #home09 .home-tile09{background:linear-gradient(#284758,#19303f);border:1px solid #7e806c;box-shadow:inset 1px 1px #516974,inset -2px -2px #112733}
body.sd26-retro #home09 .home-tile09.primary{border-color:#d0b47f;background:linear-gradient(#536b68,#2d4a51)}
body.sd26-retro .sd67Ship{display:block;width:100%;height:auto;max-height:92px;image-rendering:pixelated}
@media(max-width:760px){#home09 .sd67Title{max-height:none}body.sd26-retro #home09 .home-brand09{padding:9px}body.sd26-retro .sd67Ship{max-height:72px}}
body:not(.sd26-retro) #home09 .sd67Title{display:none!important}
`;document.head.append(css);
window.sd67Art={title,ship};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9057'};updateHome09();
})();
