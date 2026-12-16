/* v0.9070 original illustrated art direction. No historical photograph or authenticated likeness is claimed. */
(()=>{
const cache=new Map(),limit=96;
const hash=s=>[...String(s)].reduce((a,c)=>(Math.imul(a,31)+c.codePointAt(0))>>>0,2166136261);
const rand=seed=>()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
const palettes={us:['#162c40','#34566a','#8c9ca4'],jp:['#35382c','#656749','#b4b18b'],uk:['#152a3b','#405668','#9caab0'],de:['#202834','#53606b','#afb5b4'],it:['#262e3d','#596d77','#a9b8b7'],fr:['#1d304e','#425f80','#91a5bb'],su:['#283327','#596b43','#a9b38e']};
const palette=k=>palettes[k]||['#243641','#526e72','#a6b5a5'];
function art(key,w,h,cls,label,draw){
 if(cache.has(key)){const v=cache.get(key);cache.delete(key);cache.set(key,v);return v}
 const c=document.createElement('canvas');c.width=w;c.height=h;const g=c.getContext('2d');g.imageSmoothingEnabled=false;draw(g);
 const out='<svg class="'+cls+' sd79Art" viewBox="0 0 '+w+' '+h+'" role="img" aria-label="'+html8(label)+'"><image width="'+w+'" height="'+h+'" href="'+c.toDataURL('image/png')+'" style="image-rendering:pixelated"/></svg>';
 if(cache.size>=limit)cache.delete(cache.keys().next().value);cache.set(key,out);return out
}
function grad(g,x,y,a,b,stops){const q=g.createLinearGradient(x,y,a,b);stops.forEach(([at,c])=>q.addColorStop(at,c));return q}
function radial(g,x,y,r,stops){const q=g.createRadialGradient(x,y,0,x,y,r);stops.forEach(([at,c])=>q.addColorStop(at,c));return q}
function rect(g,c,x,y,w,h){g.fillStyle=c;g.fillRect(Math.round(x),Math.round(y),Math.max(1,Math.round(w)),Math.max(1,Math.round(h)))}
function path(g,c,fn){g.beginPath();fn(g);g.closePath();g.fillStyle=c;g.fill()}
function poly(g,c,a){path(g,c,p=>a.forEach(([x,y],i)=>i?p.lineTo(x,y):p.moveTo(x,y)))}
function ellipse(g,c,x,y,rx,ry){path(g,c,p=>p.ellipse(x,y,rx,ry,0,0,Math.PI*2))}
function stroke(g,c,w,fn){g.beginPath();fn(g);g.lineWidth=w;g.strokeStyle=c;g.stroke()}
function line(g,c,x,y,a,b,w=1){stroke(g,c,w,p=>{p.moveTo(x,y);p.lineTo(a,b)})}
function texture(g,w,h,r,count=500,alpha=.12){
 g.save();g.globalAlpha=alpha;for(let i=0;i<count;i++)rect(g,r()<.5?'#e6dcc3':'#111c25',r()*w,r()*h,1+r()*2,1);g.restore()
}
function portrait(p){
 const key=p.en||p.name,seed=hash(key),r=rand(seed),u=palette(p.side),wide=61+(seed%11-5),eye=66+((seed>>>4)%7-3),nose=82+((seed>>>8)%6-2),jaw=111+((seed>>>13)%8-4),gray=seed%3===0,glasses=seed%7===0,moustache=seed%6===0;
 const skin=p.side==='jp'?['#67463c','#ae8060','#d3a77d','#f1d0a5']:['#684741','#b17f68','#d7ad8d','#f4d7b2'];
 return art('portrait:'+p.side+':'+key,144,172,'sd26Portrait portrait8 sd47Portrait sd79Portrait',p.name+' · 창작 인물 삽화 (실제 사진 아님)',g=>{
 rect(g,radial(g,46,41,165,[[0,'#afb09b'],[.48,'#536d71'],[1,'#102532']]),0,0,144,172);
 stroke(g,'#cab48865',1.1,v=>v.ellipse(72,57,54,53,0,0,Math.PI*2));texture(g,144,172,r,520,.075);
 // Tailored uniform, shaded neck, faceted lapels and restrained insignia.
 path(g,grad(g,16,104,130,172,[[0,u[2]],[.32,u[1]],[1,u[0]]]),v=>{v.moveTo(-10,174);v.quadraticCurveTo(0,138,22,130);v.lineTo(48,116);v.lineTo(96,116);v.lineTo(126,132);v.quadraticCurveTo(146,143,154,174)});
 path(g,grad(g,49,101,95,137,[[0,skin[0]],[.5,skin[2]],[1,skin[1]]]),v=>{v.moveTo(50,99);v.lineTo(94,99);v.lineTo(96,128);v.lineTo(72,150);v.lineTo(48,128)});
 poly(g,'#e3ded0',[[45,123],[72,143],[99,123],[87,172],[58,172]]);
 poly(g,u[0],[[66,141],[78,141],[81,172],[63,172]]);
 poly(g,grad(g,27,122,62,172,[[0,u[2]],[.55,u[1]],[1,u[0]]]),[[23,130],[45,120],[62,147],[58,172],[31,150],[37,142]]);
 poly(g,grad(g,117,122,82,172,[[0,u[2]],[.55,u[1]],[1,u[0]]]),[[121,130],[99,120],[82,147],[86,172],[113,150],[107,142]]);
 for(const x of [10,107]){poly(g,'#ba9b63',[[x,137],[x+24,127],[x+28,132],[x+4,143]]);for(let n=0;n<3;n++)line(g,'#f2d49a',x+6+n*6,135-n*2,x+8+n*6,139-n*2,2)}
 for(let i=0;i<5;i++)rect(g,['#b15e49','#d1ac60','#78989d','#a08b70','#c9c3a3'][i],91+i*5,155,4,3);
 for(const y of [150,165])ellipse(g,'#bf9d65',72,y,2.5,2.5);
 // Individual facial silhouette, soft shaded volumes and fine features.
 ellipse(g,skin[0],72-wide*.49,eye+12,7,13);ellipse(g,skin[1],72+wide*.49,eye+12,7,13);
 path(g,grad(g,34,52,109,118,[[0,skin[3]],[.25,skin[2]],[.72,skin[1]],[1,skin[0]]]),v=>{v.moveTo(72-wide*.49,54);v.bezierCurveTo(72-wide*.58,80,72-wide*.45,99,49,jaw-2);v.quadraticCurveTo(72,jaw+16,95,jaw-2);v.bezierCurveTo(72+wide*.45,99,72+wide*.58,77,72+wide*.49,54);v.quadraticCurveTo(72,29,72-wide*.49,54)});
 path(g,radial(g,52,75,55,[[0,skin[3]],[.62,skin[2]],[1,'#bd917400']]),v=>{v.moveTo(42,51);v.quadraticCurveTo(67,41,76,65);v.lineTo(64,98);v.quadraticCurveTo(54,116,44,95);v.quadraticCurveTo(34,73,42,51)});
 path(g,skin[1],v=>{v.moveTo(86,eye-9);v.quadraticCurveTo(108,eye+3,103,94);v.quadraticCurveTo(96,jaw+4,78,jaw+5);v.lineTo(88,98);v.lineTo(94,86);v.lineTo(85,eye+4)});
 for(const x of [52,89]){
  ellipse(g,skin[1],x,eye+2,13,6);
  path(g,'#d9cbb5',v=>{v.moveTo(x-8,eye+1);v.quadraticCurveTo(x,eye-4,x+8,eye+1);v.quadraticCurveTo(x,eye+5,x-8,eye+1)});
  ellipse(g,'#303333',x+(seed%3-1),eye+1,3.2,3.4);rect(g,'#f4eee0',x-1,eye-1,1,1);
  stroke(g,gray?'#776d65':'#55443b',2.2,v=>{v.moveTo(x-10,eye-7);v.quadraticCurveTo(x,eye-11,x+10,eye-7)});
  stroke(g,skin[0]+'90',.8,v=>{v.moveTo(x-7,eye+7);v.quadraticCurveTo(x,eye+10,x+8,eye+6)});
 }
 path(g,skin[1],v=>{v.moveTo(72,eye-2);v.lineTo(77,nose-3);v.quadraticCurveTo(87,nose+8,73,nose+10);v.lineTo(63,nose+5);v.lineTo(68,nose)});
 poly(g,skin[3],[[70,eye+3],[73,eye+9],[72,nose+3],[65,nose+5],[72,nose+7]]);
 ellipse(g,skin[0],67,nose+8,2,1);ellipse(g,skin[0],77,nose+8,2,1);
 const mouth=nose+17;
 if(moustache)path(g,gray?'#897e72':'#53423a',v=>{v.moveTo(59,mouth-6);v.quadraticCurveTo(72,mouth-11,85,mouth-6);v.lineTo(87,mouth-1);v.quadraticCurveTo(72,mouth-4,57,mouth-1)});
 stroke(g,'#6b443d',1.7,v=>{v.moveTo(59,mouth);v.quadraticCurveTo(72,mouth+2,85,mouth-1)});
 line(g,skin[3],65,mouth+4,79,mouth+4,1.5);
 if(glasses){for(const x of [52,89])stroke(g,'#302f30',1.6,v=>v.roundRect(x-12,eye-8,24,16,4));line(g,'#302f30',64,eye-2,77,eye-2,1.5)}
 for(let k=0;k<4;k++){line(g,skin[1]+'80',45+k*4,55-k,59+k*3,54-k,.7);line(g,skin[0]+'60',99,eye+8+k*2,102,eye+10+k*2,.7)}
 // Fabric crown and visor; no invented historical rank or real insignia.
 const hat=gray&&p.side==='us'?'#c9c6b3':u[1];
 path(g,grad(g,30,12,110,56,[[0,u[2]],[.46,hat],[1,u[0]]]),v=>{v.moveTo(20,46);v.bezierCurveTo(12,26,36,13,72,13);v.bezierCurveTo(109,13,131,26,124,46);v.quadraticCurveTo(72,60,20,46)});
 path(g,u[0],v=>{v.moveTo(21,39);v.quadraticCurveTo(72,48,123,39);v.lineTo(121,52);v.quadraticCurveTo(72,59,23,52)});
 stroke(g,'#c5a768',2,v=>{v.moveTo(24,47);v.quadraticCurveTo(72,52,120,47)});
 path(g,grad(g,72,48,72,64,[[0,'#4c5355'],[.4,'#161f28'],[1,'#080f18']]),v=>{v.moveTo(20,51);v.quadraticCurveTo(72,58,124,51);v.quadraticCurveTo(110,69,72,61);v.quadraticCurveTo(35,68,20,51)});
 ellipse(g,'#b79c63',72,34,6,7);line(g,'#f0d7a0',72,29,72,39,2);line(g,'#e0c58e',67,35,77,35,1.5);
 texture(g,144,172,r,760,.075);
 rect(g,'#c4aa75',0,0,144,2);rect(g,'#65553c',0,170,144,2);rect(g,'#c4aa75',0,0,2,172);rect(g,'#65553c',142,0,2,172);
 })
}
function sea(g,w,h,horizon,seed,dusk=false){
 const r=rand(seed),sky=dusk?['#1a293d','#b07e60','#efd4a3']:['#233c51','#8da5a5','#c4cbb7'];
 rect(g,grad(g,0,0,0,horizon,[[0,sky[0]],[.65,sky[1]],[1,sky[2]]]),0,0,w,horizon);
 for(let j=0;j<18;j++){const x=r()*w,y=r()*horizon*.8,a=18+r()*w*.23;g.save();g.globalAlpha=.10+r()*.18;ellipse(g,sky[2],x,y,a,2+r()*5);g.restore()}
 rect(g,grad(g,0,horizon,0,h,[[0,'#839d9c'],[.2,'#527b87'],[.6,'#315968'],[1,'#172e42']]),0,horizon,w,h-horizon);
 for(let y=horizon;y<h;y+=2){const t=(y-horizon)/(h-horizon);for(let j=0;j<16;j++){g.globalAlpha=.13+r()*.22;rect(g,r()>.6?'#b7c7b7':'#102d42',r()*w,y,3+r()*(5+24*t),1)}}
 g.globalAlpha=1;
}
function hull(g,type,x,y,w,seed){
 const r=rand(seed),z=w/200;g.save();g.translate(x,y);g.scale(z,z);
 const R=(c,a,b,ww,hh)=>rect(g,c,a,b,ww,hh),P=(c,a)=>poly(g,c,a),L=(c,a,b,d,e,ww=1)=>line(g,c,a,b,d,e,ww);
 const metal=grad(g,10,-35,180,16,[[0,'#e2e0c9'],[.42,'#8fa1a0'],[1,'#344f5a']]);
 const steel=grad(g,0,-6,0,15,[[0,'#96aaa6'],[.35,'#526c73'],[1,'#1b323e']]);
 const deck=grad(g,0,-14,0,0,[[0,'#c1b294'],[1,'#7d7c69']]);
 const cv=type==='CV',sub=type==='SS',aux=type==='AO',big=['BB','SB'].includes(type),heavy=big||type==='CA';
 P('#10232e',[[0,1],[18,-9],[166,-12],[200,0],[180,18],[27,18]]);
 P(steel,[[3,0],[18,-10],[166,-13],[198,0],[177,13],[28,15]]);
 P(deck,[[7,-2],[22,-14],[166,-15],[194,-1],[173,5],[29,8]]);
 L('#e3d7b7',8,-2,169,-14,1);L('#d2c8ae',30,8,176,4,1);L('#996b53',28,15,178,13,1.4);
 for(let a=26;a<173;a+=7){L('#253b45',a,10,a+3,10);if(r()>.4)L('#d8d9c5',a,4,a+1,4)}
 const block=(a,b,ww,hh)=>{P(metal,[[a,b],[a+ww,b-2],[a+ww,b+hh],[a,b+hh+2]]);P('#bdc6b6',[[a-5,b-4],[a+ww-5,b-6],[a+ww,b-2],[a,b]]);P('#526a70',[[a-5,b-4],[a,b],[a,b+hh+2],[a-5,b+hh-2]])};
 const gun=(a,b,n,dir)=>{ellipse(g,'#344c53',a,b+5,9,4);P(metal,[[a-9,b+4],[a-6,b-4],[a+6,b-5],[a+10,b+3],[a+7,b+6],[a-7,b+7]]);for(let k=0;k<n;k++)L('#cbd4c5',a+dir*4,b-1+k*2,a+dir*19,b-7+k*2,1.8)};
 const mast=(a,b)=>{L('#d7d9c5',a,b,a,-8,1.3);L('#bac9bf',a-10,b+9,a+10,b+9);L('#597277',a-9,b+10,a,b+1);L('#597277',a+9,b+10,a,b+1)};
 const funnel=(a,b)=>{P(metal,[[a-6,-11],[a-5,b],[a+6,b],[a+9,-11]]);R('#21343e',a-6,b,13,3);L('#cfb77e',a-5,b+6,a+7,b+6)};
 if(cv){
  P('#b9c4b5',[[6,-10],[22,-22],[173,-22],[196,-12],[174,-6],[23,-3]]);
  P('#657c7a',[[13,-11],[26,-20],[171,-20],[190,-12],[171,-8],[25,-5]]);
  for(let a=23;a<169;a+=10)L('#e1d9b3',a,-13,a+5,-13);
  block(126,-39,25,16);block(130,-45,16,6);mast(138,-59);funnel(158,-40);
  for(const a of [32,58,81]){L('#c3c9b2',a-6,-17,a+6,-17);L('#c3c9b2',a,-22,a,-12,2)}
 }else if(sub){
  P(steel,[[8,-5],[28,-20],[154,-20],[191,-4],[164,3],[34,3]]);L('#d2d1bd',32,-19,150,-19);block(88,-33,28,13);mast(100,-48);
 }else if(aux){
  for(const a of [26,54,82]){block(a,-20,23,11);L('#4b5c60',a+3,-17,a+19,-17,2)}
  block(131,-34,31,23);block(137,-41,20,8);funnel(164,-38);mast(47,-45);mast(102,-49);L('#afbab0',47,-39,102,-43);
 }else{
  block(66,-24,72,15);block(71,-34,44,12);block(79,big?-47:-39,25,13);block(83,big?-54:-45,17,7);
  for(let a=82;a<99;a+=4)R('#233b45',a,big?-49:-41,2,3);
  mast(90,big?-70:-59);funnel(123,big?-45:-36);if(heavy)funnel(142,-36);
  gun(29,-15,big?3:heavy?2:1,-1);if(heavy)gun(51,-21,big?3:2,-1);gun(177,-14,big?3:heavy?2:1,1);if(big)gun(155,-21,3,1);
  for(const a of [62,115,148]){ellipse(g,'#d3d4bc',a,-10,5,2);L('#839c98',a,-10,a+8,-16)}
  L('#a3b4b0',90,big?-65:-54,143,-36)
 }
 for(let i=0;i<50;i++)R(i%5?'#769b9e':'#d2d8be',7+r()*186,18+r()*6,2+r()*8,1);
 g.restore()
}
function ship(q){const t=q.abbr||'DD';return art('ship:'+t,320,116,'ship-art sd26Ship sd47Ship sd67Ship sd79Ship',t+' · 창작 함종 삽화',g=>{sea(g,320,116,57,hash(t));hull(g,t,45,87,230,hash(t+'deck'));})}
function title(){return art('title',640,300,'sd28Scene sd67Title sd79Title','해양패권 · 대양 함대 창작 일러스트',g=>{
 sea(g,640,300,147,82027,true);
 ellipse(g,'#efd7ac',492,120,29,29);ellipse(g,'#f1dfb9',492,119,22,22);
 const r=rand(82027);for(let i=0;i<50;i++)rect(g,'#ddc5a275',470+r()*58,150+i*1.8,3+r()*15,1);
 hull(g,'CV',26,169,188,101);hull(g,'DD',467,185,138,102);hull(g,'BB',89,222,450,103);
 for(let n=0;n<40;n++)rect(g,'#bfccc188',r()*640,261+r()*39,3+r()*15,1);
 rect(g,'#bba171',0,0,640,2);rect(g,'#78654b',0,298,640,2)
 })}
function harbor(i){const port=CITIES[i],region=theaterOf(i),type=String(port[3]).includes('군항')?'군항':port[3],seed=hash(port[0]),r=rand(seed);
 return art('harbor:'+i,480,180,'sd28Scene sd47Harbor sd74Harbor sd79Harbor',port[0]+' · 창작 항구 풍경',g=>{
 sea(g,480,180,91,seed,region===2);for(let layer=0;layer<3;layer++){const a=[[0,96]];for(let x=0;x<=480;x+=8)a.push([x,35+layer*14+Math.sin(x/55+region)*9+r()*13]);a.push([480,106],[0,106]);poly(g,['#667d7d','#52696a','#3b5356'][layer],a)}
 poly(g,'#62675b',[[0,91],[300,91],[346,108],[480,108],[480,125],[0,125]]);
 line(g,'#cebe93',0,94,298,94,2);line(g,'#a4a59a',0,119,480,119,3);
 const house=(x,y,w,h)=>{poly(g,'#b3ab8e',[[x,y-h],[x+w,y-h],[x+w,y],[x,y]]);poly(g,'#6e7a75',[[x+w,y-h],[x+w+8,y-h-6],[x+w+8,y-5],[x+w,y]]);poly(g,region===2?'#a36f53':'#53686a',[[x-3,y-h],[x+w*.45,y-h-9],[x+w+4,y-h],[x+w+8,y-h-5],[x+w*.45+5,y-h-13]]);for(let a=x+4;a<x+w-3;a+=8)for(let b=y-h+6;b<y-4;b+=8){rect(g,'#405960',a,b,3,4);rect(g,'#e1c992',a,b+3,3,1)}};
 for(let j=0;j<11;j++)house(j*26+3,97,18+Math.floor(r()*10),13+Math.floor(r()*28));
 const crane=(x,y)=>{rect(g,'#424e50',x-7,y-5,14,6);line(g,'#c5ab73',x,y,x,y-58,2);line(g,'#c5ab73',x,y-58,x+43,y-58,2);line(g,'#a99468',x,y-58,x+28,y-40,2);line(g,'#2d4146',x+43,y-58,x+43,y-13);rect(g,'#a7a18b',x+40,y-13,7,3);for(let a=y-48;a<y-7;a+=8)line(g,'#aab1a0',x,a,x+7,a+6)};
 if(type==='조선소'||type==='군항'){for(const x of [272,348,411])crane(x,119);house(305,116,32,21);house(375,116,24,17)}
 else if(type==='무역항'){crane(286,119);crane(415,119);for(let j=0;j<13;j++){const x=278+j*14,y=115-Math.floor(r()*3)*6;rect(g,j%3===0?'#946d53':'#a4a18a',x,y-6,13,6);rect(g,'#d0be94',x,y-6,13,1)}}
 else if(type==='유전'){for(const x of [310,365,420]){ellipse(g,'#c2c6b1',x,83,19,6);rect(g,'#939e92',x-19,83,38,32);ellipse(g,'#b6beb0',x,83,19,6);line(g,'#687c79',x-15,85,x-15,112,2)}}
 else{house(300,116,40,26);house(354,116,32,20);rect(g,'#d4c7a6',420,65,8,51);rect(g,'#394e55',416,60,16,7);rect(g,'#e6ce91',419,62,10,3)}
 hull(g,'DD',18,136,155,seed+1);hull(g,type==='유전'?'AO':'CL',253,156,202,seed+2);texture(g,480,180,r,1200,.08);
 })
}
window.sd26Portrait=portrait;window.sd26Ship=ship;window.sd47Harbor=harbor;
window.sd67Art={title,ship};window.sd74Visual={harbor,cacheSize:()=>cache.size};window.sd79Visual={title,ship,portrait,harbor,cacheSize:()=>cache.size,limit};
const oldShip=shipArt;shipArt=t=>window.sd26PixelArt?ship({abbr:t}):oldShip(t);
const oldPort=portArt8;portArt8=i=>window.sd26PixelArt?'<div class="port-art8 sd28Port sd47Port">'+harbor(i)+'</div>':oldPort(i);
const brand=document.querySelector('.home-brand09'),hero=brand?.querySelector('.sd67Title');if(hero)hero.outerHTML=title();
const style=document.createElement('style');style.id='sd79VisualTheme';style.textContent=`
body.sd26-retro{--bg:#101b25;--panel:#202e39;--line:#746f60;--gold:#e4c88e;--muted:#c0c8c7;background:#101b25}
body.sd26-retro .panel{background:linear-gradient(115deg,#2c3c46,#1c2b35 80%);border:1px solid #8e8065;box-shadow:inset 0 1px #b4b3a324,0 3px 10px #0004}
body.sd26-retro h2,body.sd26-retro h3{color:#efd5a4;letter-spacing:.04em}
body.sd26-retro .home-brand09{background:linear-gradient(120deg,#1b2938,#42515a)!important}
body.sd26-retro #home09 .home-brand09 .sd79Title{max-width:none;max-height:none;border:2px solid #c1a474;aspect-ratio:640/300}
body.sd26-retro #home09 .home-tile09{background:linear-gradient(135deg,#465660,#253744)!important;border-color:#9b947e}
body.sd26-retro #home09 .home-tile09.primary{background:linear-gradient(135deg,#7f7150,#354b53)!important}
body.sd26-retro #home09 .home-tile09 strong{color:#f4dfb5}
body.sd26-retro .sd79Ship{max-height:116px;width:100%;height:auto;aspect-ratio:320/116}
body.sd26-retro .sd79Harbor{max-height:180px;aspect-ratio:480/180}
body.sd26-retro .person-card .monogram:has(.sd79Portrait){width:92px;height:110px}
body.sd26-retro .person-card .sd79Portrait{max-height:110px;width:100%;height:100%}
body.sd26-retro .person-card{background:linear-gradient(110deg,#31414a,#1e2e39);border-color:#8b816b}
body.sd26-retro .ability-track{background:#101f2d;height:7px}
body.sd26-retro .ability-track i{background:linear-gradient(90deg,#7b9586,#d2c492)}
body.sd26-retro #atlas{background:#1a4051}
body.sd26-retro #battleView .grid{background:#132b3c;gap:2px}
body.sd26-retro #battleView .cell:not(.coord){background-image:linear-gradient(145deg,#bbdbd412,transparent 45%),repeating-linear-gradient(0deg,transparent 0px,transparent 6px,#aac6bd16 7px,transparent 8px)}
body.sd26-retro #battleView .cell.ship{background-image:linear-gradient(135deg,#e0dfbf5c,#627f8580 42%,#233b4b 90%);border-color:#d4c7a0;box-shadow:inset 2px 2px #bdc6b62a,inset -2px -2px #142c3a}
body.sd26-retro #battleView .cell.hit{background-image:radial-gradient(ellipse at center,#dfaa73,#824c40 60%,#512f36);color:#fff4d0}
body.sd26-retro #battleView .cell.sunk{background-image:repeating-linear-gradient(45deg,#3d3037 0,#3d3037 4px,#613f43 5px,#613f43 8px)}
body.sd26-retro #battleView .cell.scan{background-image:radial-gradient(ellipse at center,#b9d6b82f,transparent 70%)}
body.sd26-retro #battleView .board{border-color:#c0ac80}
@media(max-width:760px){body.sd26-retro .person-card .monogram:has(.sd79Portrait){width:68px;height:81px}body.sd26-retro .sd79Ship{max-height:82px}body.sd26-retro .sd79Harbor{max-height:125px}}
`;document.head.append(style);
const previous=drawAtlas;drawAtlas=function(...args){
 const result=previous(...args);if(!window.sd26PixelArt||!state||home09||battle||building9||section8!=='map')return result;
 const a=$('atlas'),defs=a.querySelector('defs');if(!defs)return result;const [x,y,w,h]=atlasView,unit=w/360;
 const pattern=svgEl('pattern',{id:'sd79Land',width:3,height:3,patternUnits:'userSpaceOnUse'});pattern.append(svgEl('rect',{width:3,height:3,fill:'#898a70'}),svgEl('path',{d:'M0 2L2 0M1 3L3 1',stroke:'#a9a78a','stroke-width':.18,opacity:.45}));defs.append(pattern);
 for(const n of a.querySelectorAll('path[fill="#777961"],path[fill="#40544e"]')){n.setAttribute('fill','url(#sd79Land)');n.setAttribute('stroke','#c1bda0')}
 const compass=svgEl('g',{'pointer-events':'none',class:'sd79Compass',transform:'translate('+(x+w-13*unit)+' '+(y+12*unit)+') scale('+unit+')'});
 compass.append(svgEl('circle',{r:7,fill:'#1a3543','fill-opacity':.86,stroke:'#c5b58f','stroke-width':.4}),svgEl('path',{d:'M0 -6L1.8 -1.8L6 0L1.8 1.8L0 6L-1.8 1.8L-6 0L-1.8 -1.8Z',fill:'#d3c39c'}),svgEl('path',{d:'M0 -6L1.8 -1.8L0 0Z',fill:'#a68053'}),svgEl('text',{x:0,y:-8,'text-anchor':'middle','font-size':3,fill:'#f1ddae'},'N'));
 a.append(compass);return result
};
const update=updateHome09;updateHome09=function(){update();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9070 · 그래픽판'};updateHome09();
})();
