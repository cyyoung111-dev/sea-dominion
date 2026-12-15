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
function title(){return wrap('title',384,176,'sd28Scene sd67Title','해양패권 · 북대서양 새벽 함대 창작 도트 삽화',g=>{
 const w=384,h=176,horizon=86,rand=rng(62039),sky=['#152339','#23354b','#34495b','#536272','#777b80','#9b8c80','#c3a78b','#dfbe92'];
 for(let y=0;y<horizon;y++){let a=Math.min(7,Math.floor(y*8/horizon));fill(g,sky[a],0,y,w,1);for(let n=0;n<12;n++)if(rand(4)===0)fill(g,sky[Math.max(0,a-1)],rand(w),y,2+rand(12),1)}
 // stepped cirrus, soft sunrise, distant coastline.
 for(let j=0;j<15;j++){const x=rand(384),y=8+rand(57),len=22+rand(90);for(let k=0;k<4;k++)fill(g,k<2?'#586777':'#84908c',x+k*4,y+k,len-k*7,1)}
 for(let y=-14;y<=14;y++){const dx=Math.floor(Math.sqrt(196-y*y));fill(g,y<3?'#ecd3a5':'#dfb788',294-dx,65+y,dx*2+1,1)}
 let coast=[[0,85]];for(let x=0;x<=384;x+=6)coast.push([x,75+rand(9)]);coast.push([384,87],[0,87]);poly(g,'#46585f',coast);
 for(let y=horizon;y<h;y++){const p=(y-horizon)/(h-horizon),col=p<.2?'#57717a':p<.45?'#3b6475':p<.72?'#284c61':'#1a394c';fill(g,col,0,y,w,1);for(let k=0;k<22;k++){let x=rand(w),l=2+rand(5+Math.floor(p*20));fill(g,k%5===0?'#8a9f9b':k%3===0?'#18394d':'#4c7986',x,y,l,1)}}
 // Distant escorts are atmospheric silhouettes, not part of playable state.
 vessel(g,'DD',30,99,90,31);vessel(g,'CV',219,105,132,71);
 // Hero vessel: three-quarter perspective and foreshortened deck instead of a flat side silhouette.
 const P=(c,pts)=>poly(g,c,pts),R=(c,x,y,ww,hh)=>fill(g,c,x,y,ww,hh),L=(c,x,y,a,b,w=1)=>line(g,c,x,y,a,b,w);
 P('#102735',[[40,145],[83,114],[253,96],[340,116],[308,152],[118,169]]);
 P('#3c555c',[[45,143],[84,115],[253,98],[337,116],[301,145],[119,164]]);
 P('#708480',[[56,139],[88,115],[250,98],[324,114],[285,132],[113,153]]);
 P('#a89c7f',[[64,138],[91,116],[251,99],[317,114],[282,130],[114,150]]);
 L('#d4c4a0',64,138,251,99);L('#d0c3a2',251,99,317,114);L('#b7b59b',114,150,282,130);
 P('#293f49',[[47,146],[119,160],[302,140],[301,149],[118,168]]);L('#a1745d',122,161,294,143);
 for(let j=0;j<25;j++){const x=94+j*8,y=Math.round(155-(x-94)*.105);R('#263c46',x,y,3,2)}
 const block=(x,y,w,h)=>{P('#4a6165',[[x,y],[x+w,y-3],[x+w,y-h],[x,y-h+3]]);P('#9aa49a',[[x,y-h+3],[x+w,y-h],[x+w-8,y-h-5],[x-8,y-h-2]]);P('#667c7a',[[x-8,y-h-2],[x,y-h+3],[x,y],[x-8,y-4]]);L('#c1c7ae',x-8,y-h-2,x+w-8,y-h-5)};
 const turret=(x,y,w)=>{P('#435960',[[x-8,y],[x+w,y-4],[x+w-5,y+7],[x-10,y+9]]);P('#8c9b94',[[x-9,y],[x-3,y-9],[x+w-6,y-11],[x+w,y-4],[x+w-5,y+1],[x-9,y+4]]);L('#d2cbb0',x-3,y-8,x+w-7,y-10);for(let n=0;n<3;n++)L('#c3c6b1',x+3+n*3,y-4+n,x-20+n*3,y-12+n,2)};
 turret(100,133,24);turret(136,124,22);turret(264,119,22);
 block(176,123,60,15);block(180,109,43,14);block(184,97,29,13);block(188,85,18,9);
 R('#263d48',190,78,14,3);L('#bcc7ba',195,76,195,46);L('#a0a99d',181,66,211,66);L('#879a96',195,49,181,66);L('#879a96',195,49,211,66);
 block(231,109,13,24);R('#172b37',229,84,16,4);L('#bfc4aa',231,89,243,87);
 L('#d3c6a6',195,53,237,79);L('#a8aea0',195,60,265,107);
 for(let n=0;n<8;n++){R('#203741',184+n*5,104-(n%2),3,2)}
 for(let n=0;n<52;n++){const x=31+rand(304),y=149+rand(26);if((x<110&&y>146)||(x>=110&&y>170-(x-110)*.09))R(n%4?'#6f969e':'#c0c7b3',x,y,2+rand(12),1)}
 R('#b69d72',0,0,384,1);R('#745c47',0,175,384,1)
 })}
function ship(q){const t=q.abbr||'DD';return wrap('ship:'+t,192,64,'ship-art sd26Ship sd47Ship sd67Ship',t+' · 창작 도트 함정 삽화',g=>{sea(g,192,64,35,hash(t),false);vessel(g,t,22,46,148,hash(t+'art'))})}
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
