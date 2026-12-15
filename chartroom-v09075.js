/* Sea Dominion v0.9075 — original chart-room illustration and visual assets.
   Artwork authored for this game; stylized, not historical photographs.
   This module is presentation-only: no changes to campaign, combat or save rules. */
(()=>{
const esc=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&apos;'}[c]));
const types=['BB','CV','CA','CL','DD','SS','AO','FF'];
const palette={BB:'#c6a977',CV:'#8faaa5',CA:'#b0b5ab',CL:'#a9bac0',DD:'#c6c1a8',SS:'#778b8c',AO:'#b19c80',FF:'#a9b5a0'};
const role=t=>/유전|석유/.test(t)?'oil':/조선|공업/.test(t)?'yard':/무역|상업/.test(t)?'trade':/군항|거점/.test(t)?'base':'outpost';
const names={base:'군항',yard:'조선소',trade:'무역항',oil:'유전항',outpost:'전초기지'};
const enabled=()=>!!window.sd26PixelArt&&document.body.classList.contains('sd26-retro');
const wrap=(w,h,classes,label,body)=>{
 const raw='<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'" viewBox="0 0 '+w+' '+h+'"><title>'+esc(label)+'</title>'+body+'</svg>';
 return '<svg class="'+classes+'" viewBox="0 0 '+w+' '+h+'" role="img" aria-label="'+esc(label)+'"><image href="data:image/svg+xml,'+encodeURIComponent(raw)+'" width="'+w+'" height="'+h+'"/></svg>';
};
const defs='<defs><linearGradient id="sky" x2="0" y2="1"><stop stop-color="#192f40"/><stop offset=".58" stop-color="#7b9698"/><stop offset="1" stop-color="#ead4a2"/></linearGradient><linearGradient id="water" x2="0" y2="1"><stop stop-color="#577b88"/><stop offset=".35" stop-color="#315966"/><stop offset="1" stop-color="#142e41"/></linearGradient><linearGradient id="steel" x2="0" y2="1"><stop stop-color="#d2d6c8"/><stop offset=".46" stop-color="#9aa9a4"/><stop offset="1" stop-color="#455d66"/></linearGradient><linearGradient id="hull" x2="0" y2="1"><stop stop-color="#80959a"/><stop offset=".5" stop-color="#405a67"/><stop offset="1" stop-color="#152c3c"/></linearGradient><pattern id="hatch" width="8" height="8" patternUnits="userSpaceOnUse"><path d="M-2 8L8 -2M6 10L10 6" stroke="#b9c8bb" stroke-width=".6" opacity=".24"/></pattern><radialGradient id="sun"><stop stop-color="#fff4c9"/><stop offset="1" stop-color="#d5ad73"/></radialGradient></defs>';

/* Pixel-painted atmosphere and original three-quarter ship models.
   All types are stylized silhouettes, not claims of exact historical construction. */
const seaCache=new Map();
function sea(w,h,y){
 const key=w+':'+h+':'+y;
 if(seaCache.has(key))return seaCache.get(key);
 const canvas=document.createElement('canvas');canvas.width=w;canvas.height=h;
 const g=canvas.getContext('2d'),im=g.createImageData(w,h);
 const mix=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t),clamp=(n,a=0,b=1)=>Math.max(a,Math.min(b,n));
 const twilight=w>400,skyTop=twilight?[29,43,61]:[46,69,86],skyLow=twilight?[222,174,120]:[183,193,169],seaTop=twilight?[104,123,125]:[106,145,151],seaLow=[24,49,67];
 let seed=74129+w*13+y;const random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
 for(let py=0;py<h;py++)for(let px=0;px<w;px++){
  let rgb,noise=(random()-.5)*9;
  if(py<y){
   const t=py/y,cloud=clamp((Math.sin(px*.023+Math.sin(py*.042)*2)+Math.sin(px*.061-py*.025)*.53+Math.sin(px*.008+py*.085)*.64-.75)*.55)*Math.sin(Math.PI*t);
   rgb=mix(skyTop,skyLow,Math.pow(t,1.24));rgb=mix(rgb,twilight?[224,192,145]:[213,217,195],cloud*.58);
   const d=Math.hypot((px-w*.78)/w,(py-y*.69)/y);if(twilight)rgb=mix(rgb,[248,206,139],clamp(1-d*2.5)*.23);
  }else{
   const t=(py-y)/Math.max(1,h-y),wave=Math.sin(px*(.13-.065*t)+py*.39+Math.sin(px*.016)*3)+Math.sin(px*.048-py*.65)*.65;
   rgb=mix(seaTop,seaLow,Math.pow(t,.72));const crest=clamp((wave-1.12)*.8)*(9+25*t);
   rgb=rgb.map((v,j)=>v+crest*(j===0?.83:1));
   if(twilight){const light=Math.max(0,1-Math.abs(px-w*.78)/(9+t*w*.16));rgb=mix(rgb,[207,174,116],light*clamp((wave+.8)*.16))}
  }
  const n=(py*w+px)*4,dither=((px+py)%2?2:-2);
  for(let j=0;j<3;j++)im.data[n+j]=Math.round(clamp(rgb[j]+noise+dither,0,255)/4)*4;im.data[n+3]=255;
 }
 g.putImageData(im,0,0);
 // Perspective wave crests and atmospheric silhouettes, kept at native pixel resolution.
 g.globalAlpha=.24;g.fillStyle='#d7d5b7';
 for(let n=0;n<(twilight?210:90);n++){const py=y+Math.floor(random()*(h-y)),t=(py-y)/Math.max(1,h-y),px=Math.floor(random()*w);g.fillRect(px,py,2+Math.floor(random()*(3+24*t)),1)}
 g.globalAlpha=1;
 const image='<image class="sd98PixelSea" href="'+canvas.toDataURL('image/png')+'" width="'+w+'" height="'+h+'" image-rendering="pixelated"/>';
 if(seaCache.size>=12)seaCache.delete(seaCache.keys().next().value);seaCache.set(key,image);return image;
}
const shipModels={
 BB:{length:260,beam:22,towers:3,main:[.18,.30,.79,.89],funnels:[.58,.68],deck:'#c2a87c',bridge:23},
 CV:{length:268,beam:28,towers:1,main:[],funnels:[.72],deck:'#7d8c83',bridge:15},
 CA:{length:247,beam:17,towers:2,main:[.19,.31,.80],funnels:[.59,.68],deck:'#b9ad8b',bridge:18},
 CL:{length:237,beam:15,towers:2,main:[.19,.81],funnels:[.57,.69],deck:'#b1aa91',bridge:16},
 DD:{length:220,beam:12,towers:1,main:[.19,.83],funnels:[.54,.66],deck:'#a8ad96',bridge:14},
 FF:{length:192,beam:11,towers:1,main:[.23,.82],funnels:[.62],deck:'#aeb39b',bridge:12},
 SS:{length:220,beam:13,towers:0,main:[],funnels:[],deck:'#718b88',bridge:11},
 AO:{length:247,beam:22,towers:1,main:[],funnels:[.78],deck:'#a99b7e',bridge:15}
};
function vessel(t,x,y,s){
 const m=shipModels[t]||shipModels.DD,L=m.length,B=m.beam;
 // Orthographic three-quarter perspective. The bow is right; the near side is visible.
 const origin=(290-L)/2,pt=(u,v,z=0)=>[+(origin+u+v*.38).toFixed(2),+(49-u*.075+v*.48-z).toFixed(2)];
 const poly=(p,c,stroke='#243c46',width=.65)=>'<polygon points="'+p.map(a=>a.join(',')).join(' ')+'" fill="'+c+'" stroke="'+stroke+'" stroke-width="'+width+'"/>';
 const line=(a,b,c,w=.8,opacity=1)=>'<path d="M'+a.join(' ')+'L'+b.join(' ')+'" stroke="'+c+'" stroke-width="'+w+'" opacity="'+opacity+'" fill="none"/>';
 const plane=(u,v,w,d,z,c,stroke='#354a50')=>poly([pt(u,v,z),pt(u+w,v,z),pt(u+w,v+d,z),pt(u,v+d,z)],c,stroke);
 const box=(u,v,w,d,z,h,top='#b6c0b4',front='#778d8d',side='#526c77')=>plane(u,v,w,d,z+h,top)+poly([pt(u,v+d,z+h),pt(u+w,v+d,z+h),pt(u+w,v+d,z),pt(u,v+d,z)],front)+poly([pt(u+w,v,z+h),pt(u+w,v+d,z+h),pt(u+w,v+d,z),pt(u+w,v,z)],side);
 const contour=[[0,0],[13,-B*.64],[L*.17,-B*.5],[L*.77,-B*.5],[L*.92,-B*.31],[L,0],[L*.92,B*.31],[L*.77,B*.5],[L*.17,B*.5],[13,B*.64]];
 const height=t==='SS'?5:9;
 let o='<g transform="translate('+x+' '+y+') scale('+s+')">';
 o+=poly(contour.map(([u,v])=>pt(u,v+4,-3)),'#173644','none');
 for(let j=0;j<4;j++)o+=line(pt(-9-j*5,B*.58+j*2,-2),pt(L*.85,B*.58+j*2,-2),'#c6d8cb',j===0?1.3:.55,.55-j*.09);
 o+=poly(contour.map(([u,v])=>pt(u,v,0)),'#203945');
 for(let j=5;j<contour.length-1;j++){const [u,v]=contour[j],[a,b]=contour[j+1];o+=poly([pt(u,v,height),pt(a,b,height),pt(a,b,0),pt(u,v,0)],j%2?'#526c76':'#607985','#2a444e');o+=line(pt(u,v,2),pt(a,b,2),'#ae8765',1)}
 o+=poly(contour.map(([u,v])=>pt(u,v,height)),m.deck,'#c4c7b0',1);
 if(t!=='SS')for(let n=18;n<L*.83;n+=5){o+=line(pt(n,-B*.38,height+.2),pt(n,B*.38,height+.2),'#4d5e5a',.36,.43);if(n%3===0)o+=line(pt(n,B*.49,4),pt(n+2,B*.49,4),'#213e4a',1.1)}
 if(t==='CV'){
  o+=plane(L*.10,-B*.42,L*.78,B*.84,height+.5,'#687c78','#a0b0a2');
  for(let n=L*.12;n<L*.86;n+=12)o+=line(pt(n,0,height+1),pt(n+6,0,height+1),'#e6d8ab',1.5);
  for(const n of [.23,.36,.49]){const u=L*n,z=height+1.1;o+=poly([pt(u-5,-6,z),pt(u+5,-6,z),pt(u+2,-2,z),pt(u+8,0,z),pt(u+2,2,z),pt(u+5,6,z),pt(u-5,6,z),pt(u-2,0,z)],'#c8cfb8','#374f58')}
 }else if(t==='AO'){
  for(const n of [.18,.33,.48]){const u=L*n;o+=box(u,-B*.32,24,B*.64,height,4,'#b0b5a0','#7e908a','#596f73');o+=line(pt(u+12,-B*.30,height+4),pt(u+12,B*.3,height+4),'#d7c5a0',.8)}
 }else if(t==='SS'){
  o+=plane(L*.11,-B*.27,L*.76,B*.54,height+.5,'#7d9692');
 }else{
  // Turrets, barrels, secondary fittings and staggered deckhouses.
  for(const n of m.main){const u=L*n,z=height+1,w=t==='BB'?17:t==='CA'?13:10,d=B*.68;o+=box(u-w/2,-d/2,w,d,z,4,'#c3cbb9','#82968f','#566e75');const count=t==='BB'?3:t==='CA'?2:1,dir=n<.5?-1:1;for(let j=0;j<count;j++){const v=(j-(count-1)/2)*2.6;o+=line(pt(u+dir*w*.34,v,z+3),pt(u+dir*(w+7),v,z+4),'#cdd3c3',1.5)}}
  for(const n of [.35,.73]){o+=box(L*n,-B*.37,8,B*.25,height,3,'#b1bba9','#6c8380','#4a626b');o+=box(L*n,B*.12,8,B*.25,height,3,'#b1bba9','#6c8380','#4a626b')}
 }
 const bu=L*(t==='CV'?.65:t==='AO'?.72:t==='SS'?.48:.41),bv=t==='CV'?-B*.46:-B*.27,bw=t==='SS'?23:30,bd=t==='CV'?B*.33:B*.54,bridge=m.bridge;
 o+=box(bu,bv,bw,bd,height,bridge*.48);
 o+=box(bu+4,bv+1,bw*.7,Math.max(3,bd-2),height+bridge*.48,bridge*.35,'#ccd0ba','#91a49b','#536c73');
 if(t!=='SS')for(let n=6;n<bw*.7;n+=4)o+=line(pt(bu+n,bv+bd-1,height+bridge*.68),pt(bu+n+2,bv+bd-1,height+bridge*.68),'#263f4b',1.8);
 const mast=bu+bw*.48,mv=bv+bd/2,mz=height+bridge;
 o+=line(pt(mast,mv,mz-3),pt(mast,mv,mz+12),'#d8d5bc',1.2)+line(pt(mast-7,mv,mz+8),pt(mast+7,mv,mz+8),'#c7cbb8',.8);
 if(t!=='SS'){o+=line(pt(mast,mv,mz+10),pt(bu+bw+17,mv,height+2),'#b9c7b8',.5);o+=line(pt(mast,mv,mz+10),pt(bu-20,mv,height+2),'#b9c7b8',.5)}
 for(const n of m.funnels){const u=L*n,h=t==='BB'?15:12;o+=box(u,-B*.18,7,B*.36,height,h,'#354c55','#81938e','#4c6570');o+=line(pt(u,-B*.18,height+h),pt(u+7,-B*.18,height+h),'#273d47',1.8)}
 if(t!=='SS')for(let n=16;n<L*.92;n+=12){o+=line(pt(n,B*.43,height),pt(n,B*.43,height+2.1),'#c8ceba',.65);o+=line(pt(n,B*.43,height+2.1),pt(Math.min(n+12,L*.92),B*.43,height+2.1),'#aebeb0',.5,.72)}
 return o+'</g>';
}
const memo=new Map(),cached=(k,fn)=>{if(memo.has(k))return memo.get(k);const s=fn();if(memo.size>=90)memo.delete(memo.keys().next().value);memo.set(k,s);return s};
const navyTones={us:'#aab8ba',jp:'#b4aa95',uk:'#a4b7ae',de:'#a0a9ae',it:'#b6b1a2',fr:'#a9b8c1',su:'#a4b19f',nl:'#a4aeb6',au:'#aab7af',ca:'#a4b8b6',pl:'#b3b9ad',no:'#a4b0b3',gr:'#b8b5a4',nz:'#a7b6ad',cn:'#b7aa91',fi:'#a0b1a6',ro:'#b5b1a0',br:'#b4bba9',th:'#b8ac92',se:'#a4b1ba',neutral:'#a6aaa4'};
function ship(q){
 const t=types.includes(q.abbr)?q.abbr:'DD',named=typeof q.name==='string'&&q.name.length>0;
 if(!named)return cached('s:'+t,()=>wrap(320,116,'ship-art sd26Ship sd47Ship sd67Ship sd79Ship sd82Ship sd98Perspective',t+' · 해군 함정 창작 삽화',defs+sea(320,116,55)+vessel(t,11,22,1.04)+'<path d="M0 1H320M0 115H320" stroke="#c2a77c"/>'));
 const key=[q.side,q.name,t,q.len,q.kind].join('|'),seed=[...key].reduce((a,c)=>(Math.imul(a,31)+c.codePointAt(0))>>>0,2166136261);
 const tone=navyTones[q.side]||navyTones.neutral,scale=.91+Math.min(5,Math.max(2,Number(q.len)||2))*.022,x=160-145*scale,y=15+(seed%3);
 const bg=defs.replace('#80959a',tone).replace('#7b9698',['#7b9698','#839b9a','#939d95','#82919b'][seed%4]);
 return cached('named:'+key,()=>wrap(320,116,'ship-art sd26Ship sd47Ship sd67Ship sd79Ship sd82Ship sd87NamedShip sd98Perspective',q.name+' · '+(q.kind||t)+' 창작 식별 삽화 (실제 함형 아님)',bg+sea(320,116,48+seed%7)+vessel(t,x,y,scale)+'<path d="M0 97H320V116H0Z" fill="#172e3d"/><path d="M0 97H320" stroke="#bca779"/><text x="8" y="109" font-family="sans-serif" font-size="9" fill="#e8d8af">'+esc(q.name.length>38?q.name.slice(0,35)+'…':q.name)+'</text><text x="312" y="109" text-anchor="end" font-family="sans-serif" font-size="9" fill="#d3dbd0">'+esc((q.side||'').toUpperCase()+' / '+t)+'</text>'));
}
function title(){
 return cached('title',()=>wrap(640,300,'sd28Scene sd67Title sd79Title sd82Title sd98Perspective','해양패권 · 대양의 함대, 창작 표지',defs+sea(640,300,149)+
 '<circle cx="492" cy="88" r="38" fill="url(#sun)" opacity=".93"/><path d="M0 88Q60 58 132 83T269 72L340 95Q228 76 165 98T0 101Z" fill="#d5c9a7" opacity=".3"/><path d="M331 112Q407 88 461 109T640 100V116Q550 120 481 119T331 112Z" fill="#f0dcb4" opacity=".38"/><path d="M470 150L507 150 537 283H448Z" fill="#edcd92" opacity=".10"/>'+
 vessel('CV',-12,119,.77)+vessel('CA',435,123,.70)+vessel('BB',72,128,1.85)+
 '<path d="M0 253Q160 235 311 269T640 255V300H0Z" fill="#152f43" opacity=".7"/><path d="M0 270Q150 246 306 278T640 270M0 287Q146 271 286 293T640 279" fill="none" stroke="#92b3b2" stroke-width="2" opacity=".6"/><path d="M0 0H640V300H0Z M7 7H633V293H7Z" fill="#b39b71" fill-rule="evenodd" opacity=".85"/><path d="M14 14H626V286H14Z" fill="none" stroke="#e5d1a1" stroke-width=".7"/>'));
}
function harbor(i){
 const c=CITIES[i],k=role(c[3]),region=theaterOf(i);
 const climate=/웨이크|미드웨이|타라와|마킨|콰잘레인|사이판|팔라우|트루크/.test(c[0])?'atoll':/스캐퍼|베르겐|트론헤임|나르비크/.test(c[0])?'fjord':/아덴|알렉산드리아|트리폴리|타란토|몰타|지브롤터|바스라/.test(c[0])?'dry':'temperate';
 const raw=typeof state!=='undefined'?(state?.economy06?.cities?.[i]?.damage??0):0;
 const damaged=Number.isFinite(raw)&&raw>=18;
 return cached('p78:'+i+':'+damaged,()=>{
 let seed=(Math.imul(i+1,2654435761))>>>0;
 const random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296};
 const scheme=climate==='dry'?['#b7a079','#887d59','#d1b485','#986e51']:climate==='atoll'?['#b5b99a','#6b8963','#d5cbaa','#686d51']:climate==='fjord'?['#647b73','#45605a','#b7c1a6','#566a71']:['#89966e','#526d56','#c1b68d','#86644d'];
 const [land,forest,stone,roof]=scheme;
 const pt=(x,y,z=0)=>[Math.round(26+x+y*.55),Math.round(55+y*.42-x*.19-z)];
 const poly=(pts,fill,stroke='none',width=.55)=>'<polygon points="'+pts.map(p=>p.join(',')).join(' ')+'" fill="'+fill+'" stroke="'+stroke+'" stroke-width="'+width+'"/>';
 const surface=(x,y,w,d,z,fill,stroke='none')=>poly([pt(x,y,z),pt(x+w,y,z),pt(x+w,y+d,z),pt(x,y+d,z)],fill,stroke);
 const edge=(x,y,w,d,h,top,front,side)=>surface(x,y,w,d,h,top,'#394c48')+poly([pt(x,y+d,h),pt(x+w,y+d,h),pt(x+w,y+d),pt(x,y+d)],front,'#394c48')+poly([pt(x+w,y,h),pt(x+w,y+d,h),pt(x+w,y+d),pt(x+w,y)],side,'#394c48');
 const line=(a,b,stroke,width=1)=>'<path d="M'+a.join(' ')+'L'+b.join(' ')+'" fill="none" stroke="'+stroke+'" stroke-width="'+width+'"/>';
 const building=(x,y,w,d,h,kind=0)=>{
  let s=edge(x,y,w,d,h,stone,'#858b76','#626f63');
  const z=h+6;
  s+=poly([pt(x-2,y-2,h),pt(x+w/2,y-2,z),pt(x+w/2,y+d+2,z),pt(x-2,y+d+2,h)],roof,'#554e43');
  s+=poly([pt(x+w/2,y-2,z),pt(x+w+2,y-2,h),pt(x+w+2,y+d+2,h),pt(x+w/2,y+d+2,z)],'#b49369','#554e43');
  for(let a=5;a<w-3;a+=8){s+=line(pt(x+a,y+d,h-4),pt(x+a,y+d,h-8),'#344b4c',2)}
  for(let b=5;b<d-3;b+=8){s+=line(pt(x+w,y+b,h-4),pt(x+w,y+b,h-8),'#364f4d',1.8)}
  if(kind===1)s+=edge(x+w*.58,y+3,5,5,h+13,'#a69c86','#747568','#525f54');
  return s
 };
 const tree=(x,y)=>{const [a,b]=pt(x,y);const h=5+Math.round(random()*5);return '<path d="M'+a+' '+b+'v-'+h+'" stroke="#514f3c" stroke-width="1.4"/><path d="M'+(a-4)+' '+(b-4)+'l4 -'+(h+5)+' 5 '+(h+5)+'Z" fill="'+forest+'" stroke="#425b4d" stroke-width=".5"/>'};
 const crane=(x,y)=>{const a=pt(x,y),b=pt(x,y,28),e=pt(x+34,y,28),f=pt(x+34,y,9);return line(a,b,'#d6b16b',2.1)+line(b,e,'#e4c887',2.2)+line(e,pt(x+4,y,16),'#c5a66e',1.3)+line(e,f,'#b6c1b4',.8)+line(pt(x-5,y),pt(x+5,y),'#4b5e5b',3)};
 const shipAt=(x,y,length,type)=>{
  const a=pt(x,y),b=pt(x+length,y),p=pt(x+length-7,y-5),q=pt(x+8,y-5),r=pt(x+8,y+5),s=pt(x+length-7,y+5);
  let z=poly([a,q,p,b,s,r],'#233b48','#18313b',1);
  z+=poly([pt(x+3,y,3),pt(x+9,y-4,3),pt(x+length-8,y-4,3),pt(x+length-2,y,3),pt(x+length-8,y+4,3),pt(x+9,y+4,3)],'#b2b9ac','#657777');
  if(type==='CV')z+=surface(x+9,y-3,length-18,6,4,'#776f54','#d1c5a5');
  else{z+=edge(x+length*.38,y-2,13,4,7,'#c7c9b6','#7d8c86','#566f75');z+=edge(x+length*.58,y-2,5,4,9,'#657779','#4f6267','#364c54');for(const u of [x+11,x+length-13]){z+=surface(u,y-2,5,4,4,'#c0c1a8');z+=line(pt(u+2,y,4),pt(u-5,y,4),'#d2d3c0',1.1)}}
  return z+line(pt(x-5,y+7),pt(x+length-4,y+7),'#9dbdb9',.7)
 };
 let out='<defs><linearGradient id="p78sea" x2="0" y2="1"><stop stop-color="#527e83"/><stop offset=".56" stop-color="#285966"/><stop offset="1" stop-color="#173b50"/></linearGradient><pattern id="p78stone" width="6" height="4" patternUnits="userSpaceOnUse"><path d="M0 0H6M3 0V4" stroke="#475d54" opacity=".26" stroke-width=".55"/></pattern></defs><rect width="480" height="180" fill="url(#p78sea)"/>';
 // Water is painted first; coastline and docks share a single isometric projection.
 for(let n=0;n<210;n++){const x=Math.floor(random()*480),y=Math.floor(random()*180),w=3+Math.floor(random()*13);out+='<path d="M'+x+' '+y+'h'+w+'" stroke="'+(n%4?'#9bb9b0':'#142f44')+'" stroke-width=".65" opacity=".24"/>'}
 out+=poly([pt(-110,-140),pt(490,-140),pt(490,89),pt(301,89),pt(301,111),pt(125,111),pt(125,85),pt(-110,85)],land,'#415c50',1);
 for(let n=0;n<180;n++){const x=random()*420-35,y=random()*110-55;if(y<52){const [a,b]=pt(x,y);out+='<rect x="'+a+'" y="'+b+'" width="'+(1+n%3)+'" height="1" fill="'+(n%2?forest:stone)+'" opacity=".4"/>'}}
 // Quay stones, connecting roads and warehouses have depth, rather than flat facade icons.
 out+=surface(-70,59,560,24,0,'#a29e83','#4e625b')+surface(-70,59,560,24,0,'url(#p78stone)');
 out+=surface(-65,38,540,9,0,'#b3a88a','#697566');
 for(const x of [55,165,277])out+=surface(x,-40,8,101,0,'#b3a88a');
 out+=edge(-65,85,190,26,2,stone,'#666e61','#505e58')+edge(125,111,176,9,2,stone,'#666e61','#505e58')+edge(301,89,185,26,2,stone,'#666e61','#505e58');
 for(const x of [18,140,267])out+=edge(x,105,25,59,2,'#a9a18a','#6e766a','#50645e');
 for(let n=0;n<32;n++){const x=-20+(n%8)*53+random()*12,y=-47+Math.floor(n/8)*21+random()*4;if(x>250&&y>5)continue;out+=building(x,y,17+Math.floor(random()*12),12+Math.floor(random()*8),9+Math.floor(random()*10),n%9===0?1:0)}
 for(let n=0;n<32;n++)out+=tree(-35+random()*425,-44+random()*13);
 if(k==='oil'){for(const x of [285,321,357]){const [a,b]=pt(x,25,13),[aa,bb]=pt(x,25);out+='<path d="M'+(a-11)+' '+b+'v13q11 7 22 0v-13Z" fill="#8d998c" stroke="#526963"/><ellipse cx="'+a+'" cy="'+b+'" rx="11" ry="4" fill="#c8cab0" stroke="#576f66"/>';out+=line(pt(x,28,3),pt(x,43,3),'#b4ad85',2)}}
 else if(k==='yard'){out+=crane(279,57)+crane(337,57)+edge(284,22,59,25,1,'#405d61','#64776d','#536a63')+shipAt(289,33,47,'CA')}
 else if(k==='trade'){for(let n=0;n<12;n++)out+=edge(260+(n%4)*14,19+Math.floor(n/4)*10,11,8,5,['#b58b60','#a5ab93','#7b8c82'][n%3],'#7e745f','#57695e');out+=crane(295,59)+crane(350,59)}
 else{out+=building(282,22,44,22,17,1)+building(346,21,22,17,12);out+=line(pt(335,42),pt(335,42,28),'#dfd3ab',1.5)+poly([pt(335,42,28),pt(355,42,25),pt(335,42,21)],'#a68150')}
 out+=shipAt(30,145,76,'DD')+shipAt(154,145,93,k==='oil'?'AO':k==='yard'?'CA':'CV')+shipAt(300,145,57,'DD');
 for(let n=0;n<24;n++){const x=8+n*18;out+=line(pt(x,108,1),pt(x,108,4),'#353f3c',1.5)}
 if(damaged){for(const x of [82,173,312]){const [a,b]=pt(x,48,2);out+='<ellipse cx="'+a+'" cy="'+b+'" rx="7" ry="3" fill="#4e493d"/><path d="M'+(a-6)+' '+(b-3)+'l6 3 5 -5" stroke="#b08a60" stroke-width="1.2" fill="none"/>'}}
 out+='<path d="M0 0H480V180H0Z M2 2H478V178H2Z" fill="#c1ae83" fill-rule="evenodd"/>';
 return wrap(480,180,'sd28Scene sd47Harbor sd74Harbor sd79Harbor sd82Harbor sd77HarborPlate sd78Isometric',c[0]+' · '+names[k]+' 창작 등각 항구 삽화'+(damaged?' · 전쟁 피해':''),out)
 });
}
// Engraved chart symbols. Existing hit targets remain unchanged.
const glyphs={
 base:'<path d="M0-6v12M-6 1v2Q-6 7 0 7t6-4V1M-4-2h8" stroke="currentColor" fill="none" stroke-width="1.8"/><circle cy="-7" r="1.7" fill="none" stroke="currentColor" stroke-width="1.3"/>',
 yard:'<path d="M-6 6V-6H6L0-2m6-4v9m-2 0h4M-9 6H9M-6-4l4 4-4 4" stroke="currentColor" fill="none" stroke-width="1.6"/>',
 trade:'<path d="M-8 5V-2L-3-6 2-2v7M2 5v-3l4-4 4 4v3M-9 6H10M-5 0h4m-4 3h4" stroke="currentColor" fill="none" stroke-width="1.6"/>',
 oil:'<path d="M-6 7L0-8 6 7M-4 2h8M-2-3h4M-6 7H6M0-8V7" stroke="currentColor" fill="none" stroke-width="1.5"/>',
 outpost:'<path d="M-6 7V-3L0-7 6-3V7M-8 7H8M-2 7V2h4v5" stroke="currentColor" fill="none" stroke-width="1.6"/>'
};
const tact={
 FF:'<path d="M-14 0L-9-5H9L15 0 9 5H-9Z"/><rect x="-3" y="-3.2" width="7" height="6.4" fill="#a9b5a0"/><circle cx="-8" r="2.7" fill="#d1d0b7"/><path d="M-8 0h-7M7-3v6" stroke="#d6d8c2" stroke-width="1.4"/>',
 BB:'<path d="M-17 0L-12-7 11-7 18 0 11 7H-12Z"/><path d="M-9-4H9V4H-9Z" fill="#7c9292"/><g fill="#d2c6a1" stroke="#314a54"><circle cx="-10" r="3.8"/><circle cx="-3" r="3.5"/><circle cx="9" r="4"/><path d="M-11-2h-8m8 4h-8m28-4h8m-8 4h8" fill="none" stroke="#d4d7c6" stroke-width="1.5"/></g>',
 CV:'<path d="M-18-6H12L18 0 12 6H-18Z"/><path d="M-15 0H13" stroke="#e5d4a2" stroke-width="1.5" stroke-dasharray="4 2"/><rect x="4" y="-6" width="8" height="3" fill="#d1d2b9" stroke="#374e54"/><path d="M-8-3V3m-3-3h6M1-3V3m-3-3h6" stroke="#cbd4c5"/>',
 CA:'<path d="M-17 0L-11-6H12L18 0 12 6H-11Z"/><rect x="-5" y="-3" width="10" height="6" fill="#738a8f"/><circle cx="-10" r="3" fill="#c9c3a5"/><circle cx="10" r="3" fill="#c9c3a5"/><path d="M-10 0h-9m29 0h9" stroke="#cbd2c4" stroke-width="1.7"/>',
 CL:'<path d="M-17 0L-12-4.5H12L18 0 12 4.5H-12Z"/><rect x="-5" y="-2.7" width="10" height="5.4" fill="#718991"/><path d="M-13-2h6v4h-6m20-4h6v4h-6" fill="#b5bda9"/><path d="M-12 0h-6m30 0h6" stroke="#d1d5c3" stroke-width="1.4"/>',
 DD:'<path d="M-16 0L-11-3.5H11L17 0 11 3.5H-11Z"/><path d="M-4-2.4H3V2.4H-4Z" fill="#d0d0b7"/><path d="M-10 0h-6m26 0h6M6-2v4" stroke="#d6d8c2" stroke-width="1.3"/>',
 SS:'<path d="M-17 0Q-12-4 0-4T17 0Q11 4 0 4T-17 0Z"/><rect x="-3" y="-2.2" width="7" height="4.4" rx="1" fill="#b1c0b7"/><path d="M1-2v-3" stroke="#d7d8c2" stroke-width="1.2"/>',
 AO:'<path d="M-17 0L-13-6H12L18 0 12 6H-13Z"/><rect x="-12" y="-4" width="6" height="8" fill="#a38f74"/><rect x="-4" y="-4" width="6" height="8" fill="#a38f74"/><rect x="5" y="-4" width="6" height="8" fill="#b9bcaa"/>'
};
function tactical(t){const key=types.includes(t)?t:'DD';return '<g fill="'+palette[key]+'" stroke="#152e3e" stroke-width=".8">'+tact[key]+'</g>'}
const chart=()=>{const a=$('atlas'),defs=a?.querySelector('defs');if(!a||!defs||!enabled()||!state||home09||battle||building9||section8!=='map')return;
 const [x,y,w,h]=atlasView,box=a.getBoundingClientRect(),scale=Math.min(box.width/w,box.height/h)||1,u=1/Math.max(.001,scale);
 const grad=defs.querySelector('#seaShade');if(grad){const stops=grad.querySelectorAll('stop');stops[0]?.setAttribute('stop-color','#3d7181');stops[1]?.setAttribute('stop-color','#142d47')}
 // Chart ink sits behind the geographic paths and never receives input.
 const seaPlate=a.querySelector('rect[fill="url(#seaShade)"]');
 if(seaPlate){
  const tile=w>150?15:w>65?10:5;
  const ink=svgEl('pattern',{id:'sd77ChartInk',width:tile,height:tile,patternUnits:'userSpaceOnUse',viewBox:'0 0 15 15'});
  ink.append(svgEl('path',{d:'M1 4q2.7-1.7 5.4 0M8 11q2.7-1.7 5.4 0',fill:'none',stroke:'#b2d4cd','stroke-width':Math.min(.7,u*.37*15/tile),opacity:.23}));
  defs.append(ink);
  seaPlate.after(svgEl('rect',{x,y,width:w,height:h,fill:'url(#sd77ChartInk)','pointer-events':'none','aria-hidden':'true'}));
 }
 // Reuse the existing coastline paths rather than inventing geographical terrain.
 const pat=svgEl('pattern',{id:'sd82ChartLand',width:5,height:5,patternUnits:'userSpaceOnUse'});
 pat.append(svgEl('rect',{width:5,height:5,fill:'#c1b68e'}),svgEl('path',{d:'M-1 3L3-1M1 6L6 1M4 8L8 4',stroke:'#63785d','stroke-width':.19,opacity:.32}),svgEl('path',{d:'M1 0V5M4 0V5',stroke:'#f5dfac','stroke-width':.10,opacity:.18}));defs.append(pat);
 for(const land of a.querySelectorAll('path[fill="url(#sd80Relief)"]')){land.setAttribute('fill','url(#sd82ChartLand)');land.setAttribute('stroke','#7c8779');land.setAttribute('stroke-width',Math.max(.07,u*.55))}
 const ports=[...a.querySelectorAll('.atlas-port[data-port]')].map(g=>({g,i:+g.dataset.port}));const selected=targetStatus8().i;
 for(const q of ports){
  const {g,i}=q,old=g.querySelector('.sd80PortSprite');if(!old||!CITIES[i])continue;
  const [pxx,pyy]=px(i),color=relationColor(i),kind=role(CITIES[i][3]),near=ports.reduce((n,p)=>{if(p===q)return n;const [xx,yy]=px(p.i);return Math.min(n,Math.hypot(pxx-xx,pyy-yy)*scale)},Infinity);
  const detail=(i===selected||near>=25&&w<=150),size=detail?Math.min(12,Math.max(8,near/2.4)):Math.min(5.8,Math.max(2.4,near*.28));
  old.replaceChildren();old.setAttribute('transform','translate('+pxx+' '+pyy+') scale('+(size*u/10)+')');old.setAttribute('data-sd82-role',kind);old.setAttribute('pointer-events','none');
  if(detail){const shape=svgEl('g',{color:'#f5e7c7'});shape.innerHTML='<rect x="-9.7" y="-9.7" width="19.4" height="19.4" rx="2" fill="#213d4a" stroke="'+color+'" stroke-width="2.1"/>'+glyphs[kind];old.append(shape)}
  else old.append(svgEl('path',{d:'M0-9 9 0 0 9 -9 0Z',fill:color,stroke:'#173344','stroke-width':1.8}));
  for(const t of g.querySelectorAll('text')){t.setAttribute('fill','#fff2d3');t.setAttribute('stroke','#203a47');t.setAttribute('paint-order','stroke');t.setAttribute('stroke-width',u*1.55)}
 }
};
const previous=drawAtlas;drawAtlas=function(...a){const result=previous(...a);chart();return result};
const grid=drawGrid;drawGrid=function(f,id,enemy){const result=grid(f,id,enemy);if(!enabled()||enemy)return result;for(const cell of $(id).querySelectorAll('.cell.ship')){
 const icon=cell.querySelector('.sd80TacticalSprite'),t=cell.dataset.sd80Class;if(!icon||!types.includes(t))continue;
 icon.setAttribute('viewBox','-20 -9 40 18');icon.setAttribute('data-sd82-hull',t);icon.innerHTML=tactical(t);
 }return result};
window.sd26Ship=ship;window.sd47Harbor=harbor;window.sd67Art={...window.sd67Art,title,ship};
if(window.sd74Visual)window.sd74Visual.harbor=harbor;
const oldShip=shipArt;shipArt=t=>window.sd26PixelArt?ship({abbr:t}):oldShip(t);
const oldPort=portArt8;portArt8=i=>window.sd26PixelArt?'<div class="port-art8 sd28Port sd47Port">'+harbor(i)+'</div>':oldPort(i);
const hero=document.querySelector('.home-brand09 .sd67Title');if(hero)hero.outerHTML=title();
const css=document.createElement('style');css.id='sd82ChartRoom';css.textContent=
'body.sd26-retro{--bg:#152a37;--panel:#263e4a;--line:#9f9477;--gold:#f2d7a2;--muted:#d4dcd6;background:radial-gradient(ellipse at top,#354b55,#152a37 70%)}'+
'body.sd26-retro .panel,body.sd26-retro .card{border:1px solid #998c70;box-shadow:inset 0 1px #c6b78e40;background:linear-gradient(145deg,#314a54,#223945 75%)}'+
'body.sd26-retro .atlas-panel,body.sd26-retro .port-panel8{border:1px solid #b5a17c;background:#243d4b;padding:7px!important}'+
'body.sd26-retro .atlas-frame{border:1px solid #c9b68b;background:#23475b;box-shadow:0 0 0 3px #122c3b,inset 0 0 12px #0d2333}'+
'body.sd26-retro #sd37Council{background:linear-gradient(110deg,#344b55,#223b48);border:1px solid #bda77e!important;box-shadow:inset 0 1px #cfbf9350}'+
'body.sd26-retro #sd81CouncilHeader{border-bottom:1px solid #b3a17a65;padding:2px 0 5px}'+
'body.sd26-retro #sd37Choices button[data-sd37]{background:#213f50;border-color:#758e89;box-shadow:none;border-radius:3px}'+
'body.sd26-retro #sd37Choices button[data-sd37][aria-pressed="true"]{background:#705537!important;outline-color:#e7ca8c}'+
'body.sd26-retro #sd81Selected{background:#172f3f;border-color:#a59171}'+
'body.sd26-retro #sd81Execute:not(:disabled){background:#b69357;color:#172c38;border-color:#f4dca5;font-weight:800}'+
'body.sd26-retro #sd81Shortcuts button{background:#304953;border-color:#778983;box-shadow:none}'+
'body.sd26-retro .sd82Title,body.sd26-retro .sd82Ship,body.sd26-retro .sd82Harbor{image-rendering:auto}'+
'body.sd26-retro #battleView .grid .cell.ship{background:linear-gradient(145deg,#456b77,#233f51);border:1px solid #9aa996}'+
'body.sd26-retro #battleView .sd80TacticalSprite[data-sd82-hull]{width:98%;height:52%}'+
'body.sd26-retro #battleView .grid .cell.hit{background:radial-gradient(circle at center,#d19b6b,#7c4435 65%,#512f36)}'+
'body.sd26-retro #home09 .home-brand09{border:1px solid #c6ac78;box-shadow:0 0 0 3px #1b303e}'+
'body.sd26-retro #home09 .home-tile09{border:1px solid #a79978;background:#29454d!important;box-shadow:inset 0 1px #9bafa34a}'+
'body.sd26-retro #home09 .home-tile09.primary{background:#876a40!important}'+
'@media(max-width:999px){body.sd26-retro #sd37Choices button[data-sd37]{min-height:52px!important}}';
document.head.append(css);
// Tactical charts: original miniature engravings, driven only by existing public
// DOM classes. Preserve textContent, hit targets, scan numbers and enemy fog.
const marks={
 terrain16:'<path d="M3 27Q7 17 16 18L23 5 30 15 35 11 45 27Z" fill="#435947" stroke="#adc0a2" stroke-width="1.3"/><path d="M12 24L23 5l7 10-7-3-5 10M30 24l5-13 8 14" fill="#8b9678" stroke="#d5d0a2" stroke-width=".8"/><path d="M1 30Q8 27 15 30T30 30T47 30M6 34h11m15 0h10" fill="none" stroke="#b0c4b6" stroke-width="1.1"/>',
 mine16:'<g stroke="#b7c9c0" stroke-width="2"><path d="M24 4v7m0 14v7M9 18h7m16 0h7M13 7l5 5m12 12 5 5M35 7l-5 5M18 24l-5 5"/><circle cx="24" cy="18" r="9" fill="#263b43"/><circle cx="21" cy="15" r="2" fill="#d9ce9c" stroke="none"/></g>',
 spent16:'<path d="M14 26l7-7-8-6m20 13-6-7 7-6M12 29l6-1m17 1-5-1" fill="none" stroke="#b2beb5" stroke-width="2"/><circle cx="24" cy="18" r="12" fill="none" stroke="#b2beb5" stroke-dasharray="3 5"/>',
 hit:'<path d="M24 2l4 10 10-5-5 10 13 4-13 3 3 10-10-5-5 6-4-9-13 3 7-9-6-8 13 2Z" fill="#e9a061" stroke="#f5ce8f"/><path d="M24 10l3 7 7 3-8 4-4 6-3-8-7-3 8-2Z" fill="#f9e3b0"/>',
 sunk:'<path d="M4 22L12 13l14 2 4 5 11 3-7 5-19 1Z" fill="#6d7880" stroke="#b4b9aa"/><path d="M24 12l-6 5 7 3-5 8M4 32Q12 29 19 32T34 32T45 31" fill="none" stroke="#c6d0c1" stroke-width="1.5"/>',
 miss:'<ellipse cx="24" cy="24" rx="15" ry="6" stroke="#9ebcbf" fill="none"/><path d="M24 23L19 10l5 5 4-12 3 16 5-6-7 10" stroke="#c4d8ce" fill="none" stroke-width="1.3"/>',
 scan:'<g fill="none" stroke="#a8c9b2" stroke-width="1.1"><circle cx="24" cy="18" r="14"/><circle cx="24" cy="18" r="9"/><path d="M24 4v28M10 18h28M24 18l10-10"/></g>'
};
const surface={terrain16:'#344f4b',mine16:'#36545b',spent16:'#405862',hit:'#713d32',sunk:'#303e49',miss:'#355b70',scan:'#315b57'};
const tacticalCss=document.createElement('style');tacticalCss.id='sd82BattleEngravings';
const board='body.sd26-retro #battleView .grid button.cell';
tacticalCss.textContent=Object.keys(marks).map(k=>{
 const uri=encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 36">'+marks[k]+'</svg>');
 // terrain and spent also carry .miss; exclude them from the water-splash rule.
 const selector=board+'.'+k+(k==='miss'?':not(.terrain16):not(.spent16)':'');
 return selector+'{background-color:'+surface[k]+'!important;background-image:url("data:image/svg+xml,'+uri+'")!important;background-position:center!important;background-repeat:no-repeat!important;background-size:contain!important;color:#fff3d5!important;text-shadow:0 1px 2px #101d25,1px 0 #101d25,-1px 0 #101d25,0 -1px #101d25;font-weight:800}';
}).join('\n')+
board+':not(.ship):not(.terrain16):not(.mine16):not(.spent16):not(.hit):not(.sunk):not(.miss):not(.scan){background-image:linear-gradient(155deg,#ffffff08 0 30%,transparent 30% 70%,#ffffff06 70%)}'+
board+'.scan{box-shadow:inset 0 0 0 1px #88b4a2}'+
board+'.terrain16{cursor:not-allowed;opacity:1!important}';
document.head.append(tacticalCss);
// Some older renderBattle wrappers rebuild the own-cell markup after drawGrid.
 // Paint only the final, already-visible friendly ship cells; use the public
 // own-board cell index, not the rendered text, which may contain status badges.
function finalFriendlyArt(){
 if(!enabled()||!battle||battle.done)return;
 const f=battle.own;
 $('ownGrid').querySelectorAll('button.cell').forEach((cell,i)=>{
  if(!cell.classList.contains('ship')||cell.classList.contains('terrain16'))return;
  const loc=f.cells[i],s=loc&&f.ships[loc[0]],t=s&&SHIPS[s.k]?.abbr;
  if(!types.includes(t))return;
  let icon=cell.querySelector('.sd80TacticalSprite');
  if(!icon){icon=document.createElementNS('http://www.w3.org/2000/svg','svg');icon.setAttribute('class','sd80TacticalSprite');icon.setAttribute('aria-hidden','true');cell.prepend(icon)}
  for(const old of cell.querySelectorAll('svg.ship-art,svg.deck02,.sd80TacticalSprite'))if(old!==icon)old.remove();
  icon.setAttribute('viewBox','-20 -9 40 18');icon.setAttribute('data-sd82-hull',t);icon.innerHTML=tactical(t);
 });
}
const finalBattle=renderBattle;renderBattle=function(...a){const r=finalBattle(...a);finalFriendlyArt();return r};
window.sd82Art={title,ship,harbor,role,tactical,cacheSize:()=>memo.size,limit:90};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v'+SD_RELEASE+' · 해도판'};updateHome09();
})();
/* Historical photos supplement artwork in friendly fleet/shipyard/port views.
   Never attach a photograph to an unidentified enemy or another ship. */
(()=>{
const make=([key,file,credit,license])=>({key,file,credit,license,source:'https://commons.wikimedia.org/wiki/File:'+encodeURIComponent(file.replaceAll(' ','_')),image:'https://commons.wikimedia.org/wiki/Special:FilePath/'+encodeURIComponent(file.replaceAll(' ','_'))+'?width=480'});
const catalog=new Map([["usWichita","USS Wichita CA-45.jpg","U.S. Navy / NHHC 80-G-21010, 22 Apr 1942","PD-USGov-Military-Navy"],["usNew Orleans","USS New Orleans (CA-32) underway in Puget Sound on 30 July 1943 (NH 94847).jpg","U.S. Navy / NHHC NH 94847, 30 Jul 1943","PD-USGov-Military-Navy"],["usYorktown (CV-10)","USS Yorktown (CV-10) underway, circa in mid-1943 (80-G-K-14379).jpg","U.S. Navy / NHHC 80-G-K-14379, 1943; Commons colour adjusted","PD-USGov-Military-Navy"],["auCanberra","HMAS Canberra (D33) leaving Wellington, New Zealand, on 22 July 1942 (80-G-13454-A).jpg","U.S. Navy / NHHC 80-G-13454-A, 22 Jul 1942","PD-USGov-Military-Navy"],["ukSuffolk","HMS Suffolk (55).jpg","Royal Navy official photographer / IWM FL 3942, under tow, 30 Jun 1942","PD-UKGov"],["jpTakao","IJN cruiser Takao on trial run in 1939.jpg","Unknown photographer / Kure Maritime Museum, 14 Jul 1939","PD-Japan-oldphoto; PD-1996"],["jpAtago","Atago trials 1939.jpg","Japanese Navy, 25 Aug 1939; Lacroix & Wells collection","PD-Japan-oldphoto"],["jpHaruna","Haruna 1935.jpg","Shizuo Fukui / Kure Maritime Museum, 1935; Commons brightness adjustment","PD-Japan-oldphoto"],["usMissouri","USS Missouri (BB-63) underway in August 1944.jpg","U.S. Navy, 80-G-453331, 1944","PD-USGov-Military-Navy"],["usSouth Dakota","USS South Dakota in Puget Sound NARA BS 70906.jpg","U.S. Navy / NARA BS 70906, 1944","PD-USGov-Military-Navy"],["usWahoo","USS Wahoo (SS-238) off the Mare Island Naval Shipyard, California (USA), on 14 July 1943 (19-N-48937).jpg","U.S. Navy / NARA 19-N-48937","PD-USGov-Military-Navy"],["usIndiana","USS Indiana (BB-58) - 80-G-222923.jpg","U.S. Navy / NHHC 80-G-222923","PD-USGov-Military-Navy"],["usMontpelier","USS Montpelier (CL-57) underway on 11 June 1944 (NH 98085).jpg","U.S. Navy / NHHC NH 98085","PD-USGov-Military-Navy"],["usHelena","USS Helena (CL-50) firing during the Munda-Vila Bombardment, 13 May 1943 (NH 76496).jpg","U.S. Navy / NHHC NH 76496","PD-USGov-Military-Navy"],["usHonolulu","USS Honolulu (CL-48) underway at sea on 9 February 1939 (NH 53562).jpg","U.S. Navy / NHHC NH 53562","PD-USGov-Military-Navy"],["usMinneapolis","USS Minneapolis (CA-36) underway on 9 November 1943 (80-G-276720).jpg","U.S. Navy / NARA 80-G-276720","PD-USGov-Military-Navy"],["usSan Francisco","USS San Francisco (CA-38) underway in 1944-45.jpg","U.S. Navy, 1944–1945","PD-USGov-Military-Navy"],["jpNagato","Japanese battleship Nagato.jpg","Imperial Japanese Navy / Maru Special No. 29","PD-Japan-oldphoto; PD-1996"],["jpZuikaku","Zuikaku November 1941.jpg","Kure Maritime Museum / Japanese Naval Warship photographs","PD-Japan-oldphoto"],["ukKing George V","HMS King George V viewed from HMS Victorious between 2 and 9 March 1942.jpg","C. H. Parnall, Royal Navy / IWM A 7873","PD-UKGov; PD-scan"],["ukVictorious","HMS Victorious at sea A5977.jpg","Royal Navy official photographer / IWM A 5977","PD-UKGov; PD-scan"],["ukIllustrious","HMS Illustrious (87) at the Norfolk Naval Shipyard in November 1941.jpg","U.S. Navy, Norfolk Naval Shipyard, 1941","Public domain (Commons)"],["usSaratoga","USS Saratoga (CV-3) underway, circa in 1942 (80-G-K-459).jpg","U.S. Navy / NHHC 80-G-K-459 / NARA 178141238","PD-USGov-Military-Navy"],["usNorth Carolina","USS North Carolina (BB-55) in heavy seas, December 1944.jpg","U.S. Navy / NHHC 80-G-301356","PD-USGov-Military-Navy"],["usWashington","80-G-358634 (24936151675).jpg","U.S. Navy / National Museum of the U.S. Navy / NARA 80-G-358634","PD-USGov-Military-Navy"],["usEssex","USS Essex (CV-9) underway in the Atlantic Ocean, 10 May 1943 (80-G-68099).jpg","U.S. Navy / NARA 175540036","PD-USGov-Military-Navy"],["auAustralia","HMAS Australia (D84) at sea on 31 August 1942.jpg","U.S. Navy / NHHC 80-G-12107","PD-USGov-Military-Navy"],["suKirov","Kirov1940-1941.jpg","Unknown author / Russian and Soviet Navy photo archive, 1940–1941","PD-Russia; PD-1996"],["nlDe Ruyter","Hr. Ms. De Ruyter (1936).jpg","Royal Netherlands Navy / Koninklijke Marine","Free use with source attribution"],["auSydney","HMAS Sydney (AWM 301473).jpg","Australian War Memorial 301473, 1940","PD-Australia (source country)"],["plPiorun","ORP Piorun2.jpg","Polish government-in-exile Ministry of Information War Photo Service, 1941","PD-Polish; PD-1996"],["nzAchilles","HMS Achilles (70).jpg","Royal Navy official photographer / IWM HU 205, 1939","PD-UKGov"],["jpMusashi","Musashi battleship in 1942.jpg","Unknown photographer, August 1942 / WW2DB","PD-Japan-oldphoto; PD-1996"],["jpShōkaku","Japanese aircraft carrier shokaku 1941.jpg","Yamato Museum collection, 23 Aug 1941","PD-Japan-oldphoto; PD-1996"],["ukWarspite","HMS Warspite, Indian Ocean 1942.jpg","D. C. Oulds, Royal Navy / IWM A 11787","PD-UKGov"],["itVittorio Veneto","VittorioVeneto.jpg","Regia Marina, 11 Sep 1943","PD-Italy; PD-1996"],["frRichelieu","French battleship Richelieu underway in the Atlantic Ocean on 26 August 1943 (80-G-78789).jpg","U.S. Navy / NARA NAID 175540048","PD-USGov-Military-Navy"],["usEnterprise","USS Enterprise, 1944.jpg","U.S. Navy, 1944","PD-USGov-Military-Navy"],["usIowa","USS Iowa (BB-61) at a Pacific anchorage c1944.jpg","U.S. Navy, 1944","PD-USGov-Military-Navy"],["usFletcher","USS Fletcher (DD-445) off New York, 1942.jpg","U.S. Navy, 1942","PD-USGov-Military-Navy"],["usIndianapolis","USS Indianapolis (CA-35) off San Francisco on 1 May 1944 (NH 83607).jpg","U.S. Navy / NHHC NH 83607","PD-USGov-Military-Navy"],["usCleveland","USS Cleveland (CL-55) at anchor on 28 March 1944 (NH 98058).jpg","U.S. Navy / NHHC NH 98058","PD-USGov-Military-Navy"],["usCimarron","USS Cimarron (AO-22) off the Norfolk Naval Shipyard on 6 February 1942 (19-N-30121).jpg","U.S. Navy / NARA 19-N-30121","PD-USGov-Military-Navy"],["usGato","19-N-49790 - The Gato (SS-212).jpg","U.S. Navy / NARA 19-N-49790","PD-USGov-Military-Navy"],["jpYamato","Yamato battleship.jpg","Historical photograph, 30 Oct 1941; Warship profile 30","PD-Japan-oldphoto"],["ukBelfast","HMS Belfast during the Second World War A25665.jpg","Royal Navy official photographer / IWM A25665","PD-UKGov"],["deBismarck","German Battleship Bismarck in the Grimstadfjord.jpg","UK Government reconnaissance photograph, 1941","Public domain"]].filter(x=>x[0]!=="auSydney").map(make).map(x=>[x.key,x]));
const ports=new Map([["진주만","Pearl Harbor aerial view c1940.jpg","U.S. Navy, circa 1940","PD-USGov-Military-Navy"]].map(make).map(x=>[x.key,x]));
let show=true;try{show=localStorage.getItem('sd85.navalPhotos')!=='off'}catch{}
function figure(v,caption){
 const f=document.createElement('figure');f.className='sd85Archive';f.dataset.sd85Key=v.key;
 const frame=document.createElement('div');frame.className='sd85PhotoFrame';
 const img=document.createElement('img');img.alt=caption+' 역사 기록 사진';img.loading='lazy';img.decoding='async';img.referrerPolicy='no-referrer';
 img.onload=()=>{frame.dataset.ready='yes'};img.onerror=()=>{img.remove();frame.textContent='기록 사진을 불러오지 못했습니다';frame.dataset.ready='no'};img.src=v.image;frame.append(img);
 const cap=document.createElement('figcaption'),link=document.createElement('a');link.href=v.source;link.target='_blank';link.rel='noopener noreferrer';link.textContent='기록 사진 출처';link.title=v.credit+' · '+v.license;
 cap.append(document.createTextNode(caption+' · '),link);const credit=document.createElement('small');credit.className='sd88Credit';credit.textContent=v.credit+' · '+v.license;cap.append(credit);f.append(frame,cap);return f
}
function decorate(){
 if(!state||home09||building9||battle)return;
 for(const [section,hostId,selector] of [['fleet','fleetView','[data-transfer]'],['yard','yardView','[data-build]']]){
 if(tab!==section||section8==='map')continue;const host=$(hostId);if(!host)continue;
 if(!host.querySelector('.sd85Toggle')){const l=document.createElement('label');l.className='sd85Toggle';const t=document.createElement('input');t.type='checkbox';t.checked=show;t.onchange=()=>{show=t.checked;try{localStorage.setItem('sd85.navalPhotos',show?'on':'off')}catch{}render()};l.append(t,document.createTextNode(' 실제 함정 기록 사진 표시'));host.prepend(l)}
 for(const row of host.querySelectorAll('tbody tr')){const control=row.querySelector(selector);if(!control||!row.cells[0])continue;
 const key=section==='yard'?control.dataset.build:state.ships.find(s=>s.id===+control.dataset.transfer)?.k,v=catalog.get(key);if(!v||!show||row.querySelector('.sd85Archive'))continue;
 const q=SHIPS[key];if(q)row.cells[0].append(figure(v,q.name));
 }
 }
}
function port(){
 if(!state||home09||building9||battle||section8!=='map')return;
 const host=$('cityDetail'),c=CITIES[selectedCity],v=c&&ports.get(c[0]);if(!host||!v||!show||host.querySelector('.sd85Archive'))return;
 host.append(figure(v,c[0]+' · 1940년경'));
}
const h=renderHQ;renderHQ=function(...a){const r=h(...a);decorate();return r};
const m=renderMission8;renderMission8=function(...a){const r=m(...a);port();return r};
const s=sectionSwitch8;sectionSwitch8=function(...a){const r=s(...a);decorate();port();return r};
const style=document.createElement('style');style.id='sd85ArchiveStyle';style.textContent=`
.sd85Archive{margin:5px 0;max-width:320px;min-width:0;padding:3px;background:#182f3a;border:1px solid #a99a77}
.sd85PhotoFrame{min-height:28px;background:#203a46;color:#cdd4c8;text-align:center;font-size:11px}.sd85PhotoFrame img{width:100%;aspect-ratio:16/9;object-fit:contain;display:block;image-rendering:auto}
.sd85Archive figcaption{color:#e7d5ad;padding:3px;font-size:10px;line-height:1.35;overflow-wrap:anywhere}.sd85Archive a{color:#ead4a4;text-decoration:underline}
.sd85Toggle{display:flex;gap:6px;align-items:center;min-height:44px;color:var(--gold);font-size:12px}
#cityDetail .sd85Archive{max-width:none}.sd85Toggle input{min-height:0}
@media(max-width:620px){.sd85Archive{max-width:130px}#cityDetail .sd85Archive{max-width:100%}}
`;document.head.append(style);
window.sd85Archive={ships:()=>[...catalog.values()],ports:()=>[...ports.values()],enabled:()=>show};
})();


/* Illustrated headquarters: original presentation-only artwork and readable
   live summaries. Existing action elements and game rules remain authoritative. */
(()=>{
const scenes={
 eco:{title:'내정·교역 본부',sub:'산업 · 물자 · 해상 교역',art:'<path d="M0 86H640V150H0Z" fill="#315767"/><path d="M0 86L86 49 146 68 228 37 302 61 385 39 465 73 640 49V94H0Z" fill="#617b76"/><path d="M0 93H640V113H0Z" fill="#9b967c"/><g stroke="#293e46" stroke-width="2"><path d="M22 93V54H100V93M113 93V48H185V93M198 93V62H250V93" fill="#b3b6a4"/><path d="M17 54l44-19 44 19M108 48l41-21 41 21M193 62l31-17 31 17" fill="#586b69"/><path d="M38 69h47m44-5h39m-130 15h47m44-5h39" stroke="#415b5d" stroke-width="6"/><path d="M272 93V28h70l-46 25m46-25v45m-60 20h-20m90 0V18h82l-58 29m58-29v57" fill="none" stroke="#d0b77c" stroke-width="4"/><path d="M263 118h252l-31 20H294Z" fill="#283e48"/><path d="M290 118V95h29v23m20 0V99h32v19m12 0V92h36v26m29 0V80h32v38" fill="#a2aea6"/></g><path d="M0 124h202m-173 12h185m280-5h145" stroke="#b8c7bd" opacity=".55"/>'},
 dip:{title:'외교 회담실',sub:'국가 관계 · 협정 · 교섭',art:'<path d="M0 0H640V108H0Z" fill="#30454a"/><path d="M60 0H580V105H60Z" fill="#718580"/><path d="M66 6H574V99H66Z" fill="#b0ad94"/><path d="M78 70l25-39 52-11 29 18 38-7 23 18-33 19-20 22-48-8-19-22-29 17Zm203-46 37-9 21 16 44-10 41 9 15 20-35 7-28 23-26-13-16-24-40 9Zm131 53 34-20 49 8 33 22-40 8-18-12-34 4Z" fill="#6d8277" stroke="#6a786a" stroke-width="1.4"/><path d="M0 0h49v115H0m591-115h49v115h-49" fill="#40534e"/><path d="M10 6h27v98H10m593-98h27v98h-27" fill="#a4936b"/><path d="M74 150L132 93H508L567 150Z" fill="#6c5845" stroke="#d1bd94" stroke-width="2"/><path d="M180 114l81-9 24 24-88 10Zm176-9 80 9-16 25-88-10Z" fill="#e2d6b7" stroke="#998b70"/><path d="M200 119l52-6m-48 12 54-6m99-6 56 6m-59 0 55 7" stroke="#7d806d"/><path d="M303 110h34v21h-34Z" fill="#314c50"/><path d="M320 110V82m0 0-20 8m20-8 20 8" stroke="#d1b77b" stroke-width="3"/>'},
 intel:{title:'해군 정보국',sub:'정찰 보고 · 정보 분석 · 작전',art:'<path d="M0 0H640V150H0Z" fill="#263e45"/><path d="M24 14H345V104H24Z" fill="#abb09a" stroke="#c8bb90" stroke-width="3"/><path d="M34 67l61-34 48 8 43-20 69 19 47-6 30 43-65 9-35-20-39 25-54-13-43 15Z" fill="#647b73"/><g fill="none" stroke="#a16c50" stroke-width="1.4" stroke-dasharray="5 3"><path d="M94 64L180 43 250 78 304 47"/></g><g fill="#cfaa76"><circle cx="94" cy="64" r="4"/><circle cx="180" cy="43" r="4"/><circle cx="250" cy="78" r="4"/><circle cx="304" cy="47" r="4"/></g><rect x="388" y="19" width="212" height="91" rx="4" fill="#182f34" stroke="#a99d78" stroke-width="3"/><g fill="none" stroke="#719c87"><circle cx="494" cy="64" r="38"/><circle cx="494" cy="64" r="24"/><circle cx="494" cy="64" r="11"/><path d="M456 64h76m-38-38v76m0-38 28-26"/></g><path d="M0 150L45 116H593L640 150Z" fill="#685b49" stroke="#b6a27b"/><path d="M104 128l81-10 30 23-88 7Z" fill="#d8ceb0"/><path d="M123 131l58-7m-52 12 57-7" stroke="#7f826e"/><path d="M269 119h72v22h-72Z" fill="#283c42" stroke="#b5ad88"/><g fill="#b6b095"><circle cx="282" cy="130" r="3"/><circle cx="295" cy="130" r="3"/><circle cx="311" cy="130" r="3"/><circle cx="327" cy="130" r="3"/></g>'}
};
const scene=k=>{const o=scenes[k];return '<svg class="sd28Scene sd86Illustration" viewBox="0 0 640 150" aria-hidden="true" xmlns="http://www.w3.org/2000/svg"><rect width="640" height="150" fill="#77918e"/>'+o.art+'<path d="M3 3H637V147H3Z" fill="none" stroke="#c9b78b" stroke-width="2"/></svg>'};
const labels={ally:'동맹',war:'교전',peace:'평화',truce:'휴전'};
const hostFor=k=>$(k==='eco'?'eco06':k==='intel'?'intelDialog03':'dipView');
const active=k=>!!state&&!home09&&!building9&&!battle&&section8===k;
function text(tag,cls,value){const e=document.createElement(tag);e.className=cls;e.textContent=value;return e}
function banner(k){
 if(!active(k)||!window.sd26PixelArt)return;
 const host=hostFor(k),o=scenes[k];if(!host)return;
 let box=host.querySelector(':scope > .sd86Banner');
 if(!box){box=document.createElement('div');box.className='sd86Banner';box.dataset.sd86Scene=k;const label=document.createElement('div');label.className='sd86BannerLabel';label.append(text('strong','',o.title),text('small','',o.sub));box.innerHTML=scene(k);box.append(label);host.prepend(box)}
}
function economy(){
 if(!active('eco'))return;banner('eco');
 const host=$('sd34City'),select=$('sd34Port');if(!host||!select)return;
 const i=+select.value,c=state.cities[i];if(!c||!CITIES[i])return;
 let v=host.querySelector('.sd86PortBrief');if(!v){v=document.createElement('div');v.className='sd86PortBrief';select.after(v)}
 const key=[i,c.commerce,c.industry,c.port].join(':');if(v.dataset.key===key)return;v.dataset.key=key;v.innerHTML=sd47Harbor(i);
 const levels=document.createElement('div');levels.className='sd86Levels';
 for(const [k,n] of [['commerce','상업'],['industry','공업'],['port','군항']]){const cell=document.createElement('div'),value=Number(c[k])||0;cell.append(text('span','',n),text('b','',String(value)+' / 5'));const bar=document.createElement('div');bar.className='sd86Track';const fill=document.createElement('i');fill.style.width=Math.max(0,Math.min(100,value*20))+'%';bar.append(fill);cell.append(bar);levels.append(cell)}v.append(levels);
}
function diplomacy(){
 if(!active('dip'))return;banner('dip');
 const host=$('dipView'),aff=$('sd27Affinity');if(!host||!aff)return;
 const counts={ally:0,war:0,peace:0,truce:0};
 for(const card of aff.querySelectorAll('[data-affinity-nation]')){const k=card.dataset.affinityNation,r=relation(state.side,k);if(!(r in counts))continue;counts[r]++;card.dataset.sd86Relation=r;let tag=card.querySelector('.sd86Relation');if(!tag){tag=text('small','sd86Relation',labels[r]);card.querySelector('.row')?.after(tag)}tag.textContent=labels[r]}
 let overview=host.querySelector('#sd86DipSummary');if(!overview){overview=document.createElement('div');overview.id='sd86DipSummary';aff.before(overview)}overview.replaceChildren();
 for(const r of Object.keys(counts)){const cell=document.createElement('div');cell.dataset.sd86Relation=r;cell.append(text('small','',labels[r]),text('b','',counts[r]+'개국'));overview.append(cell)}
}
function intelligence(){
 if(!active('intel'))return;banner('intel');
 const budget=$('intelBudget03'),report=$('intelReport03');if(budget)budget.classList.add('sd86IntelBudget');if(report)report.classList.add('sd86IntelReport');
 const history=$('intelHistory03');if(history)history.classList.add('sd86Log');
}
function legend(){
 if(!active('map')||!window.sd26PixelArt)return;const atlas=$('atlas'),frame=atlas?.closest('.atlas-frame');if(!frame)return;
 let l=document.getElementById('sd86AtlasLegend');if(l)return;l=document.createElement('div');l.id='sd86AtlasLegend';l.setAttribute('aria-label','지도 관계 범례');
 for(const [label,color] of [['자국','#64d5ff'],['동맹','#6bd4a5'],['교전','#ff7770'],['평화·휴전','#e1ba73'],['미확보','#abb9bc']]){const s=text('span','',label),dot=document.createElement('i');dot.style.background=color;s.prepend(dot);l.append(s)}frame.before(l)
}
function paint(){economy();diplomacy();intelligence();legend()}
const oldEco=drawEco06;drawEco06=function(...a){const r=oldEco(...a);economy();return r};
const oldIntel=drawIntel03;drawIntel03=function(...a){const r=oldIntel(...a);intelligence();return r};
const oldHQ=renderHQ;renderHQ=function(...a){const r=oldHQ(...a);diplomacy();return r};
const oldSwitch=sectionSwitch8;sectionSwitch8=function(...a){const r=oldSwitch(...a);paint();return r};
const oldApply=applySection8;applySection8=function(...a){const r=oldApply(...a);paint();return r};
const oldRender=render;render=function(...a){const r=oldRender(...a);paint();return r};
const css=document.createElement('style');css.id='sd86HeadquartersStyle';css.textContent=`
.sd86Banner{display:grid;grid-template-columns:minmax(0,1fr) minmax(116px,34%);align-items:stretch;min-width:0;gap:0;background:#213b49;border:1px solid #baa77e;margin:3px 0 10px}
.sd86Banner .sd86Illustration{max-height:none;display:block;width:100%;height:auto;min-height:60px;image-rendering:auto;border:0}
.sd86BannerLabel{display:flex;flex-direction:column;justify-content:center;padding:8px 10px;gap:4px;border-left:1px solid #a49372;min-width:0}
.sd86BannerLabel strong{font-size:17px;line-height:1.25;color:#f2d8a4;overflow-wrap:anywhere}.sd86BannerLabel small{font-size:11px;color:#d0d7cb;line-height:1.4}
body.sd26-retro #eco06:has(.sd86Banner)>.sd28SectionArt,body.sd26-retro #intelDialog03:has(.sd86Banner)>.sd28SectionArt{display:none}
body.sd26-retro #eco06 .ecoTotals06,body.sd26-retro #sd34Trade .sd34Forecast{gap:5px}
body.sd26-retro #eco06 .ecoTotals06>div,body.sd26-retro #sd34Trade .sd34Forecast>div{background:#1a3443;border:1px solid #81928a;padding:6px;min-width:0}
body.sd26-retro #eco06 .ecoTabs06 button,body.sd26-retro #sd34City .sd34Grid button,body.sd26-retro #sd28IntelActions button,body.sd26-retro #intelDialog03 [data-op03],body.sd26-retro #sd27Affinity button,body.sd26-retro #dipView [data-dip]{min-height:44px;white-space:normal}
.sd86PortBrief{display:grid;grid-template-columns:minmax(0,1.2fr) minmax(0,1fr);gap:7px;align-items:center;margin:7px 0}.sd86PortBrief .sd82Harbor{max-height:none;image-rendering:auto}
.sd86Levels{display:grid;gap:5px}.sd86Levels>div{display:grid;grid-template-columns:1fr auto;gap:2px;font-size:11px;color:#e6dec8}.sd86Track{grid-column:1/-1;background:#182f3c;height:6px;border:1px solid #7f8e81}.sd86Track i{display:block;height:100%;background:#d4bb83}
#sd86DipSummary{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:4px;margin:6px 0}#sd86DipSummary>div{display:flex;flex-direction:column;gap:2px;padding:6px;background:#203a48;border:1px solid #869287;border-top:3px solid var(--sd86Rel,#d5bd84);font-variant-numeric:tabular-nums}
[data-sd86-relation=ally]{--sd86Rel:#6bd4a5}[data-sd86-relation=war]{--sd86Rel:#ff8b81}[data-sd86-relation=peace]{--sd86Rel:#e1ba73}[data-sd86-relation=truce]{--sd86Rel:#a8c6d7}
#sd27Affinity [data-sd86-relation]{border-top:3px solid var(--sd86Rel)}.sd86Relation{display:block;color:var(--sd86Rel);font-size:11px;font-weight:700}
.sd86IntelBudget,.sd86IntelReport{padding:8px;border:1px solid #82978a;background:#1a3542;line-height:1.5;overflow-wrap:anywhere}.sd86IntelBudget{color:#ead19d;font-weight:700}.sd86Log p{padding:5px 7px;border-left:2px solid #ad9974;background:#243e4a;margin:3px 0}
#sd86AtlasLegend{display:flex;flex-wrap:wrap;gap:5px 12px;align-items:center;font-size:11px;color:#eadfc6;margin:3px 0 6px}#sd86AtlasLegend span{display:flex;align-items:center;gap:4px;white-space:nowrap}#sd86AtlasLegend i{width:8px;height:8px;display:inline-block;transform:rotate(45deg);border:1px solid #203a47}
body:not(.sd26-retro) .sd86Banner,body:not(.sd26-retro) #sd86AtlasLegend{display:none}
@media(max-width:620px){.sd86Banner{grid-template-columns:minmax(0,1fr) minmax(104px,42%)}.sd86BannerLabel{padding:4px 6px}.sd86BannerLabel strong{font-size:13px}.sd86BannerLabel small{font-size:10px}.sd86PortBrief{grid-template-columns:1fr}.sd86Levels{grid-template-columns:repeat(3,minmax(0,1fr))}#sd86DipSummary>div{padding:4px}#sd86DipSummary small{font-size:10px}#sd86DipSummary b{font-size:13px}}
`;document.head.append(css);
window.sd86Headquarters={scene,paint};
})();


/* Full fleet reference gallery: every base hull and dynamically registered
   design is supported, with bounded visible items and honest photo fallback. */
(()=>{
const kinds={BB:'전함',CV:'항공모함',CA:'중순양함',CL:'경순양함',DD:'구축함',SS:'잠수함',AO:'보급함',FF:'호위함'};
const previous=shipProfile8;
shipProfile8=function(q){return q&&window.sd26PixelArt&&!battle?sd82Art.ship(q):previous(q)};
const rows=()=>{const photos=new Map(sd85Archive.ships().map(v=>[v.key,v]));return Object.entries(SHIPS).map(([key,q])=>({key,q,photo:photos.get(key)||null,derived:!!(q.foreign05||q.serial06)}))};
const stateByHost={};
function make(tag,cls,value){const e=document.createElement(tag);if(cls)e.className=cls;if(value!==undefined)e.textContent=value;return e}
function card(item){
 const {key,q,photo,derived}=item,c=make('article','sd87Card');c.dataset.sd87Ship=key;
 const media=make('div','sd87Media');media.innerHTML=sd82Art.ship(q);const label=make('small','sd87Label',derived?'게임 내 개량·증산형 창작 삽화':photo?'기록 사진 연결 · 창작 삽화 표시':'함종 기반 창작 삽화');
 if(photo&&sd85Archive.enabled()&&!derived){const im=make('img','sd87Photo');im.alt=q.name+' 기록 사진';im.loading='lazy';im.decoding='async';im.referrerPolicy='no-referrer';im.onload=()=>{media.dataset.ready='yes';label.textContent='실제 기록 사진'};im.onerror=()=>{im.remove();delete media.dataset.ready;label.textContent='사진 로드 실패 · 창작 삽화'};media.append(im);im.src=photo.image}
 const info=make('div','sd87Info');info.append(make('strong','',q.name),make('small','',(SIDES[q.side]||q.side)+' · '+(q.kind||kinds[q.abbr]||q.abbr)),label);
 if(photo&&!derived){const link=make('a','','기록 사진 출처');link.href=photo.source;link.target='_blank';link.rel='noopener noreferrer';link.title=photo.credit+' · '+photo.license;info.append(link,make('small','sd88Credit',photo.credit+' · '+photo.license))}
 c.append(media,info);return c
}
function mount(){
 if(!state||home09||building9||battle||!window.sd26PixelArt||!['fleet','yard','design'].includes(section8))return;
 const id=section8==='design'?'design05body':section8==='yard'?'yardView':'fleetView',host=$(id);if(!host)return;
 const all=rows(),key=[state.side,all.length,sd85Archive.enabled()].join(':');
 let box=host.querySelector(':scope > .sd87Directory');if(box?.dataset.key===key)return;box?.remove();
 const pref=stateByHost[id]??={open:false,side:'own',kind:'all',search:'',page:0,media:'all'};
 box=make('details','sd87Directory');box.dataset.key=key;box.open=pref.open;
 const summary=make('summary','','전체 함정 도감 · '+all.length+'종');box.append(summary);
 const count=make('p','sd87Count'),bar=make('div','sd87Filters'),grid=make('div','sd87Grid'),pager=make('div','sd87Pager');
 const nation=make('select'),type=make('select'),query=make('input'),mediaFilter=make('select');mediaFilter.setAttribute('aria-label','함정 도감 그래픽 종류');mediaFilter.add(new Option('전체 그래픽','all'));mediaFilter.add(new Option('기록 사진 연결','photo'));mediaFilter.add(new Option('창작 삽화만','art'));mediaFilter.value=pref.media;
 nation.setAttribute('aria-label','함정 도감 국가');nation.add(new Option('자국','own'));nation.add(new Option('전체 국가','all'));
 for(const k of [...new Set(all.map(x=>x.q.side))])nation.add(new Option(SIDES[k]||k,k));nation.value=pref.side;
 type.setAttribute('aria-label','함정 도감 함종');type.add(new Option('전체 함종','all'));for(const [k,n] of Object.entries(kinds))type.add(new Option(n,k));type.value=pref.kind;
 query.type='search';query.placeholder='함정 이름 검색';query.setAttribute('aria-label','함정 도감 검색');query.value=pref.search;
 const prev=make('button','','이전'),next=make('button','','다음'),position=make('small');prev.type=next.type='button';
 const paint=()=>{const side=pref.side==='own'?state.side:pref.side,q=pref.search.toLowerCase().trim(),list=all.filter(x=>(side==='all'||side===x.q.side)&&(pref.kind==='all'||pref.kind===x.q.abbr)&&(pref.media==='all'||(pref.media==='photo'?!!x.photo&&!x.derived:!x.photo||x.derived))&&(!q||(x.q.name+' '+x.key).toLowerCase().includes(q)));
 const pages=Math.max(1,Math.ceil(list.length/18));pref.page=Math.min(Math.max(0,pref.page),pages-1);
 count.textContent='전체 '+all.length+'종 · 검색 '+list.length+'종 · 기록 사진 연결 '+list.filter(x=>x.photo&&!x.derived).length+'종 (로드 여부 별도)';
 grid.replaceChildren(...list.slice(pref.page*18,pref.page*18+18).map(card));if(!list.length)grid.append(make('p','','일치하는 함정 없음'));
 prev.disabled=pref.page===0;next.disabled=pref.page>=pages-1;position.textContent=(pref.page+1)+' / '+pages;
 };
 const reset=()=>{pref.page=0;paint()};nation.onchange=()=>{pref.side=nation.value;reset()};type.onchange=()=>{pref.kind=type.value;reset()};mediaFilter.onchange=()=>{pref.media=mediaFilter.value;reset()};query.oninput=()=>{pref.search=query.value;reset()};prev.onclick=()=>{pref.page--;paint()};next.onclick=()=>{pref.page++;paint()};
 box.ontoggle=()=>{pref.open=box.open;if(box.open&&!grid.children.length)paint()};
 bar.append(nation,type,mediaFilter,query);pager.append(prev,position,next);
 box.append(make('p','sd87Note','모든 국가의 공개 함정 명부입니다. 실제 적 함대 편성이나 배치 위치는 표시하지 않습니다. 기록 사진 미확보 함정은 정확한 실측 도면이 아닌 함종 기반 창작 삽화를 사용합니다.'),bar,count,grid,pager);host.prepend(box);
 if(box.open)paint();
}
const h=renderHQ;renderHQ=function(...a){const r=h(...a);mount();return r};
const s=sectionSwitch8;sectionSwitch8=function(...a){const r=s(...a);mount();return r};
const d=drawDesign05;drawDesign05=function(...a){const r=d(...a);mount();return r};
const apply=applySection8;applySection8=function(...a){const r=apply(...a);mount();return r};
const st=document.createElement('style');st.id='sd87FleetStyle';st.textContent=`
.sd87Directory{border:1px solid #aa9875;background:#213b49;padding:7px;margin:5px 0 10px;min-width:0;color:#f0e5ca}.sd87Directory summary{min-height:44px;display:flex;align-items:center;font-weight:800;color:#f1d59d;cursor:pointer}.sd87Directory summary::before{content:'▸';margin-right:6px}.sd87Directory[open] summary::before{content:'▾'}
.sd87Note,.sd87Count{font-size:11px;line-height:1.45;color:#d4dbd0;margin:4px 0}.sd87Filters{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:4px;margin:5px 0}.sd87Filters>*{min-width:0;width:100%;min-height:44px}
.sd87Grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,210px),1fr));gap:5px}.sd87Card{min-width:0;border:1px solid #8a927d;background:#243e4a;padding:5px}.sd87Media{position:relative;aspect-ratio:16/9;background:#1a3443;overflow:hidden}.sd87Media .sd87NamedShip{width:100%;height:100%;max-height:none;display:block}.sd87Photo{position:absolute;inset:0;width:100%;height:100%;object-fit:contain;background:#142a36;visibility:hidden}.sd87Media[data-ready=yes] .sd87Photo{visibility:visible}
.sd87Info{display:grid;gap:2px;padding:3px;color:#eee5cd;overflow-wrap:anywhere}.sd87Info strong{font-size:13px;color:#f2d9a6}.sd87Info small,.sd87Info a{font-size:10px;color:#d5dccc}.sd87Info a{text-decoration:underline;color:#e6ca94}.sd88Credit{display:block;font-size:10px;line-height:1.4;color:#c6d2cb;overflow-wrap:anywhere}.sd87Pager{display:flex;align-items:center;justify-content:space-between;margin-top:5px}.sd87Pager button{min-height:44px;min-width:62px}
@media(max-width:620px){.sd87Filters{grid-template-columns:1fr 1fr} .sd87Filters input{grid-column:auto}.sd87Grid{grid-template-columns:repeat(2,minmax(0,1fr))}.sd87Info strong{font-size:12px}}
`;document.head.append(st);
window.sd87Fleet={rows,mount};
})();


/* Player-first command flow. Reuse existing navigation and order handlers.
   No campaign economy, action costs, fog, validation or save-schema changes. */
(()=>{
const menu=[['mapTab8','지도','1'],['fleetTab','함대','2'],['navEco06','내정','3'],['intelNav03','정보','4']];
const nav=$('nav8'),more=nav.querySelector('.more08'),summary=more?.querySelector('summary');
const shortcuts={'1':'mapTab8','2':'fleetTab','3':'navEco06','4':'intelNav03'};
const valid=()=>!!state&&!home09&&!building9&&!battle&&!ended();
function idleFleets(){return state.fleets.filter(f=>f.used!==state.turn&&shipsIn(f).length>0)}
function text(tag,cls,value){const e=document.createElement(tag);e.className=cls;e.textContent=value;return e}
function label(e,value){if(!e)return;const nodes=[...e.childNodes].filter(n=>n.nodeType===Node.TEXT_NODE);if(nodes.length){nodes[0].nodeValue=value;nodes.slice(1).forEach(n=>n.remove())}else e.append(document.createTextNode(value))}
for(const [id,n,k] of menu){const b=$(id);label(b,n);b.setAttribute('aria-keyshortcuts',k)}
if(summary){summary.setAttribute('aria-keyshortcuts','5');label(summary,'관리 ▾')}
const group=more?.querySelector('.more-list08');
if(group){
 for(const [title,ids] of [['함대·조선',['yardTab','navDesign05']],['국가 운영',['peopleTab','techTab','dipTab','navOps07']]]){
  const h=text('div','sd89MenuGroup',title);group.append(h);for(const id of ids){const b=$(id);if(b)group.append(b)}
 }
}
const help=text('small','sd89Keyboard','PC 단축키: 1 지도 · 2 함대 · 3 내정 · 4 정보 · 5 관리');
help.id='sd89Keyboard';nav.after(help);
const turn=$('endTurn');const turnBadge=text('span','sd89TurnIdle','');turnBadge.id='sd89TurnIdle';turnBadge.setAttribute('aria-hidden','true');turn.append(turnBadge);
const resolve=text('button','sd89Resolve','');resolve.id='sd89Resolve';resolve.type='button';resolve.hidden=true;$('sd81Selected').after(resolve);
function remedy(reason){
 if(/외교|선전포고|휴전/.test(reason))return ['외교 관계 확인','dipTab'];
 if(/보급|함정 편성|함대를 창설|전장 출정 한도/.test(reason))return ['함대 준비 확인','fleetTab'];
 if(/자금|연료/.test(reason))return ['내정·교역 확인','navEco06'];
 if(/이번 턴 행동 완료/.test(reason))return ['다음 미행동 함대','nextFleet04'];
 return null;
}
let lastFleetKey='';
function fleetOverview(){
 if(section8!=='fleet'||!valid())return;const host=$('fleetView'),fleets=state.fleets;if(!host)return;
 const data=fleets.map(f=>{const ships=shipsIn(f);return {id:f.id,port:f.city,count:ships.length,hull:ships[0]&&SHIPS[ships[0].k]?.abbr,supply:f.supply??0,acted:f.used===state.turn,selected:f.id===state.active}});
 const key=JSON.stringify(data),old=host.querySelector(':scope > .sd89FleetOverview');if(old?.dataset.key===key)return;old?.remove();
 const box=text('section','sd89FleetOverview','');box.dataset.key=key;box.append(text('h3','','함대 현황 · 바로 선택'));
 const note=text('p','sd89FleetNote','함대 '+fleets.length+'개 · 미행동 '+idleFleets().length+'개 · 함정 및 보급 상태 확인');box.append(note);
 const grid=text('div','sd89FleetGrid','');
 for(const f of data){
  const card=text('button','sd89FleetCard','');card.type='button';card.dataset.sd89Fleet=f.id;card.setAttribute('aria-pressed',String(f.selected));
  const plate=text('span','sd77FleetPlate','');plate.setAttribute('aria-hidden','true');
  if(f.hull)plate.innerHTML='<svg viewBox="-20 -10 40 20" focusable="false">'+sd82Art.tactical(f.hull)+'</svg>';
  else plate.textContent='—';
  const heading=text('b','', '제'+f.id+'함대 · '+name(f.port));
  const stores=text('small','sd77FleetStores',f.count+'척 · 보급 '+f.supply+'/3');
  const pips=text('span','sd77FleetPips','');pips.setAttribute('aria-hidden','true');
  for(let j=0;j<3;j++)pips.append(text('i',j<f.supply?'ready':'',''));
  stores.append(pips);
  card.append(plate,heading,stores,text('small','sd89FleetStatus',f.acted?'행동 완료':!f.count?'함정 없음':f.supply===0?'보급 없음 · 이동 조건 확인':'미행동'));
  card.onclick=()=>{if(!valid())return;const current=state.fleets.find(x=>x.id===f.id);if(!current)return;const select=$('fleetSelect8');if(!select||![...select.options].some(o=>o.value===String(f.id)))return;select.value=String(f.id);select.dispatchEvent(new Event('change',{bubbles:true}));if(section8==='fleet')fleetOverview()};
  grid.append(card);
 }
 box.append(grid);host.prepend(box);
}
function paint(){
 const ok=valid();help.hidden=!ok;
 const n=ok?idleFleets().length:0;turnBadge.hidden=!ok;turnBadge.textContent=n?'미행동 '+n:'모두 확인';turn.dataset.sd89Idle=String(n);
 if(ok)turn.setAttribute('aria-label','턴 종료 · 미행동 함대 '+n+'개');else turn.removeAttribute('aria-label');
 if(summary){const selected=group?.querySelector('button.nav-current');summary.classList.toggle('sd89Current',!!selected);summary.setAttribute('aria-label',selected?'관리 메뉴 · '+selected.textContent.trim():'관리 메뉴')}
 if(ok&&section8==='map'){
  const r=remedy(targetStatus8().err||'');const b=r&&$(r[1]);resolve.hidden=!r||!b||b.disabled;
  if(r&&!resolve.hidden){resolve.textContent=r[0]+' →';resolve.onclick=()=>{if(!valid()||section8!=='map')return;const next=remedy(targetStatus8().err||'');if(next&&$(next[1])&&!$(next[1]).disabled)$(next[1]).click()}}
 }else resolve.hidden=true;
 if(ok)fleetOverview();
}
document.addEventListener('keydown',e=>{
 if(e.defaultPrevented||e.repeat||e.ctrlKey||e.altKey||e.metaKey||e.shiftKey||!valid()||document.querySelector('dialog:modal')||e.target.closest?.('input,textarea,select,[contenteditable]:not([contenteditable=false])'))return;
 if(e.key==='Escape'&&more?.open){more.open=false;e.preventDefault();summary?.focus();return}
 if(e.key==='5'&&more){e.preventDefault();more.open=!more.open;summary?.focus();return}
 const id=shortcuts[e.key],b=id&&$(id);if(b&&!b.disabled){e.preventDefault();if(more)more.open=false;b.click()}
});
const hq=renderHQ;renderHQ=function(...a){const r=hq(...a);fleetOverview();return r};
const oldRender=render;render=function(...a){const r=oldRender(...a);paint();return r};
const oldSwitch=sectionSwitch8;sectionSwitch8=function(...a){const r=oldSwitch(...a);paint();return r};
const oldApply=applySection8;applySection8=function(...a){const r=oldApply(...a);paint();return r};
const style=document.createElement('style');style.id='sd89PlayerFlow';style.textContent=`
.sd89Keyboard{font-size:11px;color:var(--muted);margin:0 0 4px;display:block}.sd89Keyboard[hidden],#sd89Resolve[hidden],.sd89TurnIdle[hidden]{display:none!important}
.sd89MenuGroup{font-size:11px;color:#eed5a1;border-bottom:1px solid #a99570;padding:5px 3px;font-weight:700}
#nav8 .more08 summary.sd89Current{background:#665338;color:#fff0cb;border-color:#e3c58a}
#endTurn .sd89TurnIdle{display:block;font-size:10px;line-height:1.15;color:inherit;white-space:nowrap;font-weight:600}
#sd89Resolve{min-height:44px;width:100%;text-align:left;border:1px solid #a99775;color:#f1d6a1;background:#233f4b;font-size:12px;margin:4px 0}
.sd89FleetOverview{border:1px solid #b4a27c;background:#233e4b;margin:5px 0 8px;padding:7px;min-width:0}.sd89FleetOverview h3{margin:0;font-size:15px;color:#f0d6a1}.sd89FleetNote{font-size:12px;color:var(--muted);margin:4px 0 6px}
.sd89FleetGrid{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,170px),1fr));gap:5px}
.sd89FleetCard{min-width:0;min-height:66px;display:grid;gap:2px;text-align:left;white-space:normal;overflow-wrap:anywhere;padding:6px;background:#203947;border:1px solid #8c9b90;color:#e8e2d1}
.sd89FleetCard[aria-pressed=true]{border:2px solid #e2c283;background:#65553d;color:#fff0cc}
.sd77FleetPlate{display:grid;place-items:center;min-width:0;height:25px;background:linear-gradient(160deg,#1a3850,#315963);border-bottom:1px solid #adc0aa66;color:#ebd6a5}
.sd77FleetPlate svg{display:block;width:min(100%,68px);height:23px}
.sd77FleetPips{margin-inline-start:5px;display:inline-flex;gap:2px;vertical-align:middle}
.sd77FleetPips i{width:6px;height:6px;border-radius:1px;background:#485b64;border:1px solid #9faf9a}
.sd77FleetPips i.ready{background:#e3bd79;border-color:#ffdca0}
.sd89FleetCard b{font-size:13px}.sd89FleetCard small{font-size:11px;color:inherit}.sd89FleetStatus{font-weight:600}
@media(max-width:760px),(max-height:500px) and (orientation:landscape){.sd89Keyboard{display:none}#endTurn .sd89TurnIdle{font-size:9px}#nav8 #endTurn{gap:1px}#nav8 #endTurn .sd28Icon{height:12px}#sd89Resolve{font-size:11px}.sd89FleetGrid{grid-template-columns:repeat(2,minmax(0,1fr))}.sd89FleetCard b{font-size:12px}}
`;document.head.append(style);
window.sd89UX={idleFleets,remedy,paint};paint();
})();


/* Tactical command readability: show only friendly/public information.
   Existing target selection, attack confirmation and AP accounting are authoritative. */
(()=>{
const el=(tag,cls,value)=>{const x=document.createElement(tag);if(cls)x.className=cls;if(value!==undefined)x.textContent=value;return x};
const status=el('section','sd90CombatStatus');status.id='sd90CombatStatus';status.hidden=true;
const ship=el('div','sd90ShipBrief'),thumb=el('div','sd90ShipArt'),info=el('div','sd90ShipInfo'),heading=el('b',''),ammo=el('small',''),hpLabel=el('small',''),hpTrack=el('div','sd90HpTrack'),hpFill=el('i','');hpTrack.append(hpFill);info.append(heading,hpLabel,hpTrack,ammo);ship.append(thumb,info);
const ap=el('div','sd90AP'),apLabel=el('strong',''),apPips=el('div','sd90Pips');ap.append(apLabel,apPips);
// Keep the selected-ship summary outside the collapsible command console.
status.append(ship,ap);$('combatSummary02').after(status);
const hint=el('small','sd90AimHint');hint.id='sd90AimHint';$('aimText8').after(hint);
const marks=[['terrain16','섬·암초'],['mine16','아군 기뢰'],['hit','손상'],['sunk','격침'],['miss','빗나감'],['scan','탐지']];
const legend=el('div','sd90Legend');legend.id='sd90Legend';legend.setAttribute('aria-label','전투 지도 기호');
for(const [k,n] of marks){const item=el('span',''),symbol=el('i','sd90Mark '+k);symbol.setAttribute('aria-hidden','true');symbol.textContent={terrain16:'▧',mine16:'◈',hit:'!',sunk:'■',miss:'×',scan:'2'}[k];item.append(symbol,document.createTextNode(n));legend.append(item)}
$('battleLog').before(legend);
let last='';
function paint(){
 const b=battle,ok=!!b&&!b.done&&!b.deploy01;status.hidden=!ok;hint.hidden=!ok;legend.hidden=!b||!!b.done;if(!ok)return;
 const s=selectedShip(),q=s&&SHIPS[s.k],health=s?total(s.hp):0,max=s?shipMax(s):0,cap=apMax();
 const key=[s?.id,q?.name,health,max,s?.ammo,s?.special,b.ap,cap].join('|');
 if(last!==key||!thumb.children.length){last=key;thumb.innerHTML=q?sd82Art.ship(q):'';heading.textContent=q?.name||'함정 선택 필요';hpLabel.textContent='내구 '+health+'/'+max;hpFill.style.width=(max?Math.min(100,100*health/max):0)+'%';ammo.textContent=s?'탄약 '+(s.ammo??0)+' · 특수 '+(s.special??0):'아군 함정을 선택하세요';apLabel.textContent='행동력 '+b.ap+'/'+cap;apPips.replaceChildren(...Array.from({length:Math.max(cap,b.ap,0)},(_,i)=>el('i',i<b.ap?'ready':'')))}
 const action=$('fire8'),w=WEAPONS[mode];
 $('aimGuide8').classList.toggle('sd77AimReady',aim8!==null&&!action.disabled);if(w&&mode!=='supply'&&!action.disabled)action.textContent=(mode==='sonar'?'탐지':'공격')+' · '+w.ap+' AP';
 hint.textContent=mode==='supply'?'보급 대상은 함정 명령에서 선택':!available(mode)?'다른 무기 또는 함정을 선택하세요':aim8===null?'적 해역 선택 → 실행':'선택한 좌표에서 실행 버튼을 누르면 명령 수행';
 for(const e of $('shipOrders').querySelectorAll('[data-order]')){const z=b.own.ships.find(x=>x.id===+e.dataset.order);if(!z)continue;e.classList.toggle('sd90Damaged',total(z.hp)<shipMax(z));e.classList.toggle('sd90NoAmmo',!(z.ammo>0)&&!(z.special>0));}
}
const oldAim=drawAim8;drawAim8=function(...a){const r=oldAim(...a);paint();return r};
const oldBattle=renderBattle;renderBattle=function(...a){const r=oldBattle(...a);paint();return r};
const css=document.createElement('style');css.id='sd90TacticalUX';css.textContent=`
#battleView .board{box-shadow:inset 0 0 0 1px #adc3b962,inset 0 5px #1b3b4c;background:linear-gradient(155deg,#476269,#294658 52%,#1e3a4b)}
#battleView .board:has(#ownGrid){border-inline-start:3px solid #96bfa4}
#battleView .board:has(#enemyGrid){border-inline-start:3px solid #ce8e70}
#battleView .grid .cell:not(.coord,.ship,.terrain16,.hit,.sunk,.miss,.mine16,.scan){box-shadow:inset 0 1px #91b5b126,inset 1px 0 #a8c4bc26}
#aimGuide8.sd77AimReady{border-inline-start:3px solid #ebcd8d;background:#334a4b}
.sd90CombatStatus{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:center;gap:7px;padding:6px;background:#223e4b;border:1px solid #b7a17a;margin:3px 0 6px;min-width:0}.sd90CombatStatus[hidden],.sd90AimHint[hidden],.sd90Legend[hidden]{display:none!important}
body.sd17-mobile #battleView.sd10-engage .sd90CombatStatus{margin:3px 0;padding:4px;gap:5px}.sd90ShipBrief{display:flex;align-items:center;gap:5px;min-width:0}.sd90ShipArt{flex:0 0 88px;min-width:0}.sd90ShipArt svg{width:100%;height:auto;display:block}.sd90ShipInfo{min-width:0;display:grid;gap:2px;flex:1}.sd90ShipInfo b{font-size:12px;color:#f4d9a2;overflow-wrap:anywhere}.sd90ShipInfo small{font-size:11px;color:#e1dfcb}.sd90HpTrack{height:5px;background:#52636a;overflow:hidden}.sd90HpTrack i{display:block;background:#86b8a0;height:100%}.sd90AP{font-size:11px;text-align:right;color:#f0d29a}.sd90Pips{display:flex;gap:3px;justify-content:flex-end;margin-top:3px;flex-wrap:wrap;max-width:80px}.sd90Pips i{width:8px;height:8px;background:#53646c;border:1px solid #839690}.sd90Pips i.ready{background:#d6b578;border-color:#f2d9a0}
.sd90AimHint{font-size:11px;color:#e1d5b6;grid-column:1/-1}.sd90Legend{display:flex;flex-wrap:wrap;gap:4px 9px;font-size:11px;color:#e2ddc8;margin:5px 0}.sd90Legend span{display:flex;align-items:center;gap:3px}.sd90Mark{font-style:normal;min-width:16px;text-align:center;border:1px solid #9aa697;background:#355665;color:#fff0c9}.sd90Mark.terrain16{background:#536b52}.sd90Mark.hit{background:#884f37}.sd90Mark.sunk{background:#4a4c53}.sd90Mark.scan{background:#396a5d}
#battleView #shipOrders [data-order].sd90Damaged{border-bottom:3px solid #be8a5c}#battleView #shipOrders [data-order].sd90NoAmmo{opacity:.76}
@media(max-width:760px),(max-height:500px) and (orientation:landscape){.sd90AimHint{display:none}}
@media(max-width:760px){.sd90ShipArt{flex-basis:58px}.sd90CombatStatus{padding:4px}.sd90ShipInfo b{font-size:11px}#battleView.sd10-engage #aimGuide8 #aimText8{font-size:12px;line-height:1.35}#battleView.sd10-engage #aimGuide8 #fire8{font-weight:800}}
@media(max-height:500px) and (orientation:landscape){.sd90ShipArt{display:none}.sd90CombatStatus{padding:3px;gap:4px}.sd90ShipInfo{grid-template-columns:minmax(0,1fr) auto;align-items:center;column-gap:8px}.sd90ShipInfo b{grid-column:1/-1}.sd90ShipInfo small{font-size:10px}.sd90HpTrack{min-width:40px}.sd90ShipInfo small:last-child{grid-column:1/-1}}
`;document.head.append(css);
window.sd90Tactical={paint};paint();
})();
