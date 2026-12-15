/* v0.9064: original raster harbor scenes and unified retro command presentation. */
(()=>{
const cache=new Map(),palettes=[
 ['#283b52','#587481','#b7ad92','#566d61','#324b4a','#355c70','#19394d'],
 ['#273547','#536d7c','#b0b0a5','#64716e','#344952','#395c72','#203849'],
 ['#3c4656','#8c8d86','#d3bb92','#9d9277','#645e50','#426d79','#23434f'],
 ['#294754','#718d87','#c3c49f','#597c63','#31564f','#326a72','#1a414c'],
 ['#303b51','#687983','#b9b8a8','#667a78','#3a5058','#3c6479','#213c50']
];
function random(seed){return n=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed%n}}
function hash(s){return [...String(s)].reduce((a,c)=>(Math.imul(a,31)+c.codePointAt(0))>>>0,19)}
function harbor(i){
 if(cache.has(i))return cache.get(i);
 const port=CITIES[i],region=theaterOf(i),kind=port[3],p=palettes[region]||palettes[0],rnd=random(hash(port[0])),c=document.createElement('canvas');c.width=320;c.height=104;
 const g=c.getContext('2d');g.imageSmoothingEnabled=false;
 const R=(color,x,y,w,h)=>{g.fillStyle=color;g.fillRect(Math.round(x),Math.round(y),Math.max(1,Math.round(w)),Math.max(1,Math.round(h)))};
 const P=(color,a)=>{g.fillStyle=color;g.beginPath();a.forEach(([x,y],j)=>j?g.lineTo(x,y):g.moveTo(x,y));g.closePath();g.fill()};
 const L=(color,x,y,a,b)=>{const dx=Math.abs(a-x),dy=-Math.abs(b-y),sx=x<a?1:-1,sy=y<b?1:-1;let e=dx+dy;for(;;){R(color,x,y,1,1);if(x===a&&y===b)break;const q=2*e;if(q>=dy){e+=dy;x+=sx}if(q<=dx){e+=dx;y+=sy}}};
 for(let y=0;y<53;y++)R(y<14?p[0]:y<30?p[1]:p[2],0,y,320,1);
 for(let j=0;j<12;j++){const x=rnd(320),y=7+rnd(30),w=14+rnd(45);for(let k=0;k<5;k++)R(k<2?p[1]:p[2],x+k*3,y+k,w-k*5,1)}
 for(let layer=0;layer<2;layer++){const pts=[[0,62]];let h=27+layer*15;for(let x=0;x<=320;x+=8){h=Math.max(23+layer*12,Math.min(42+layer*12,h+rnd(9)-4));pts.push([x,h])}pts.push([320,66],[0,66]);P(p[3+layer],pts)}
 for(let y=61;y<104;y++){R(y<76?p[5]:y<88?p[6]:'#193341',0,y,320,1);for(let j=0;j<12;j++)R(j%3?p[5]:'#8eaaa5',rnd(320),y,3+rnd(5+Math.floor((y-60)/3)),1)}
 P('#39494c',[[0,53],[213,53],[236,62],[320,62],[320,72],[0,72]]);
 R('#a7a899',0,55,209,2);R('#7c857b',0,62,320,3);R('#243940',0,70,320,2);
 const building=(x,y,w,h,roof)=>{R('#434d4c',x,y-h,w,h);R('#b4ae95',x+1,y-h+1,w-4,h-3);R('#777e72',x+w-4,y-h+1,3,h-2);P(roof,[[x-2,y-h],[x+Math.floor(w/2),y-h-5],[x+w+2,y-h]]);R('#d1c9a6',x+3,y-h+2,w-8,1);for(let a=x+4;a<x+w-4;a+=6)for(let b=y-h+5;b<y-3;b+=6){R('#47585a',a,b,2,3);R('#d8bd82',a,b+2,2,1)}};
 for(let j=0;j<7;j++){const x=j*22+3;building(x,55,16+rnd(6),9+rnd(17),region===2?'#887761':'#3c5258')}
 const crane=(x,y)=>{R('#4b514c',x-4,y-5,8,6);L('#c6b485',x,y,x,y-36);L('#d4c497',x,y-36,x+28,y-36);L('#a49d7f',x,y-36,x+17,y-22);L('#7c806f',x+28,y-36,x+28,y-8);R('#c4b58d',x+25,y-8,6,2);for(let a=y-31;a<y-5;a+=5)L('#8b927e',x,a,x+4,a+4)};
 if(kind==='조선소'||kind==='군항'){for(const x of [154,210,269])crane(x,62);building(166,62,32,16,'#52636a');building(228,62,31,12,'#52636a')}
 else if(kind==='무역항'){crane(172,62);crane(260,62);for(let j=0;j<10;j++){const x=160+j*13,y=61-rnd(3)*4;R(j%2?'#966f51':'#8d9283',x,y-5,12,5);R('#d0b68f',x,y-5,12,1)}}
 else if(kind==='유전'){for(const x of [171,217,267]){P('#9b9e8b',[[x-9,62],[x-6,39],[x+7,39],[x+10,62]]);R('#c5c2a7',x-5,40,11,2);R('#535f5a',x-7,61,16,2)}}
 else{building(175,62,30,20,'#52636a');building(218,62,26,13,'#52636a');R('#c3c1ae',277,34,6,28);R('#263d45',274,31,12,5);R('#e4c48c',276,33,8,2)}
 const ship=(x,y,w)=>{P('#172d38',[[x,y],[x+7,y-5],[x+w-8,y-5],[x+w,y],[x+w-9,y+6],[x+8,y+6]]);P('#829391',[[x+5,y-2],[x+12,y-6],[x+w-12,y-6],[x+w-3,y-2],[x+w-11,y+1],[x+10,y+2]]);R('#bfbfa9',x+12,y-6,w-24,1);R('#50676c',x+Math.floor(w*.42),y-14,18,9);R('#aeb9ab',x+Math.floor(w*.42)+2,y-16,14,3);L('#bdc4b2',x+Math.floor(w*.51),y-23,x+Math.floor(w*.51),y-8);R('#c1c9b6',x+5,y+7,w-10,1);R('#6d9ca0',x+12,y+10,w-24,1)};
 ship(20+rnd(30),83,85);ship(179+rnd(20),92,110);
 R('#c0ac7b',0,0,320,1);R('#75654b',0,103,320,1);
 const out='<svg class="sd28Scene sd47Harbor sd74Harbor" viewBox="0 0 320 104" role="img" aria-label="'+html8(port[0]+' 창작 도트 항구 삽화')+'" shape-rendering="crispEdges"><image width="320" height="104" href="'+c.toDataURL('image/png')+'" style="image-rendering:pixelated"/></svg>';if(cache.size>=48)cache.delete(cache.keys().next().value);cache.set(i,out);return out
}
window.sd47Harbor=harbor;window.sd74Visual={harbor,cacheSize:()=>cache.size};
const oldPort=portArt8;portArt8=i=>window.sd26PixelArt?'<div class="port-art8 sd28Port sd47Port">'+harbor(i)+'</div>':oldPort(i);
const css=document.createElement('style');css.textContent=`
body.sd26-retro .sd74Harbor{display:block;width:100%;height:auto;max-height:150px;image-rendering:pixelated}
body.sd26-retro #nav8{border-color:#9c8966;background:#192e39}
body.sd26-retro #nav8 button.nav-current{background:#3b575d;border-color:#c3aa76;color:#f0d7a4}
body.sd26-retro #sd29Report,body.sd26-retro #sd37Council,body.sd26-retro .sd73Depth{border-color:#8d876b;box-shadow:inset 0 1px #445a5e;background:#1a3440}
body.sd26-retro .person-card{background:#1c3540;border-color:#687b77}
body.sd26-retro .person-card .person-top b{color:#e1c895}
body.sd26-retro .person-card .monogram:has(.sd47Portrait){border:1px solid #b49d70}
#sd73OfferNotice{display:block;width:100%;min-height:44px;margin:6px 0;white-space:normal;text-align:left}
#sd29Report #sd73Civic{margin:6px 0}
@media(max-width:760px){body.sd26-retro .sd74Harbor{max-height:120px}#sd73OfferNotice{font-size:12px}}
`;document.head.append(css);
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9064'};updateHome09();
})();
