/* v0.9047: original, higher-resolution retro illustration layer. Not authenticated historical likenesses. */
(()=>{
const h=s=>[...String(s)].reduce((a,c)=>(Math.imul(a,31)+c.codePointAt(0))>>>0,17);
const r=(x,y,w,h,c)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" fill="'+c+'"/>';
const p=(xy,c)=>'<polygon points="'+xy+'" fill="'+c+'"/>';
const l=(x1,y1,x2,y2,c,w=1)=>'<path d="M'+x1+' '+y1+'L'+x2+' '+y2+'" stroke="'+c+'" stroke-width="'+w+'" fill="none"/>';
const svg=(cls,w,hh,art,label)=>'<svg class="'+cls+'" viewBox="0 0 '+w+' '+hh+'" shape-rendering="crispEdges" role="img" aria-label="'+html8(label)+'">'+art+'</svg>';
const uniforms={us:['#172f42','#34566b','#638296'],jp:['#35392e','#5d6046','#92916a'],uk:['#172b38','#304858','#5d7885'],de:['#242c36','#414e5b','#78868b'],su:['#303b29','#596746','#859467'],it:['#30373a','#58666d','#89979a'],fr:['#24354c','#425978','#71839a']};
const skin=[['#553a32','#86604b','#b28a69','#d0aa83','#e6c6a0'],['#54362b','#845e42','#b59063','#d5ad7b','#ead0a0'],['#594039','#916d59','#bb9479','#d9b69a','#eed2b3']];
// Individually selected face proportions for the initial US/Japan roster; illustrative, not verified likeness.
const faces={'Chester Nimitz':[1,-1,1,0,1],'Raymond Spruance':[-2,2,0,1,0],'William Halsey':[3,0,1,0,0],'Marc Mitscher':[-2,1,0,0,1],'Willis Lee':[2,1,0,1,0],'Ernest King':[0,-1,2,0,0],'Isoroku Yamamoto':[0,-1,1,0,0],'Jisaburō Ozawa':[-2,2,1,0,0],'Takeo Kurita':[1,1,0,1,0],'Chūichi Nagumo':[3,-1,0,0,0],'Mineichi Koga':[0,2,1,0,0]};
const cache=new Map();
function portrait(q){
 const key=q.en||q.name;if(cache.has(key))return cache.get(key);
 const seed=h(key),u=uniforms[q.side]||['#26353a','#4b6669','#7d9290'],s=skin[q.side==='jp'?1:seed%skin.length],f=faces[key]||[seed%7-3,(seed>>>4)%5-2,(seed>>>7)%3,(seed>>>10)%4===0?1:0,(seed>>>13)%4===0?1:0];
 const [jaw,eye,nose,glasses,gray]=f,le=25-jaw,re=71+jaw,ey=52+eye,ink='#2c2928',gold='#c2a367',silver='#a9a89a';
 let a=r(0,0,96,112,'#142630')+r(2,2,92,108,'#29444b')+r(5,5,86,102,'#3a5356');
 for(let y=6;y<107;y+=2)for(let x=6;x<90;x+=2){const d=(x-30)*(x-30)+(y-24)*(y-24);if(d<1150&&(x+y+seed)%5===0)a+=r(x,y,1,1,'#53696a');else if(d>3800&&(x+y)%4===0)a+=r(x,y,1,1,'#273e45')}
 a+=p('0,112 0,100 10,89 29,81 38,77 58,77 67,81 86,89 96,100 96,112',u[0])+p('3,109 9,94 28,85 37,83 44,96 39,112',u[1])+p('93,112 86,94 68,85 59,82 53,96 59,112',u[1]);
 a+=p('35,75 61,75 60,87 48,96 36,86',s[1])+p('40,77 58,77 57,87 48,92 41,85',s[3])+p('35,85 48,94 61,85 55,108 41,108','#d5d3bb')+p('45,93 51,93 54,112 42,112',u[0]);
 a+=p('28,84 38,89 44,112 27,102 31,97 19,92',u[2])+p('68,84 58,89 52,112 70,102 66,97 78,92',u[2]);
 a+=p('7,95 25,85 30,88 13,99',gold)+p('89,95 71,85 66,88 83,99',gold);
 for(let i=0;i<3;i++){a+=r(12+i*4,94-i*2,2,4,'#ead8a2')+r(82-i*4,94-i*2,2,4,'#ead8a2')}
 a+=r(61,101,16,3,'#ac9a64')+r(63,102,3,3,'#af5043')+r(68,102,3,3,'#527b83')+r(73,102,3,3,'#d4bc7b');
 a+=p((le-4)+',42 24,29 39,22 57,22 72,30 '+(re+3)+',43 '+(re+1)+',63 66,76 57,83 39,83 29,75 '+(le-1)+',64',s[0]);
 a+=p(le+',42 28,33 40,27 58,27 69,35 '+re+',44 '+(re-2)+',63 64,74 55,79 41,79 31,72 '+(le+2)+',62',s[2]);
 a+=p('29,37 42,30 58,31 65,40 60,47 42,47 32,51 29,63 36,72 43,77 40,79 31,73 26,60',s[3]);
 a+=p('60,37 69,43 69,61 63,71 54,78 47,78 51,71 61,66 63,57',s[1]);
 a+=p('31,51 40,48 45,51 43,54 33,55',s[1])+p('53,51 58,48 65,49 66,53 54,54',s[1]);
 a+=p('31,'+(ey-3)+' 37,'+(ey-5)+' 43,'+(ey-3)+' 43,'+(ey-1)+' 34,'+(ey-1),gray?silver:ink)+p('53,'+(ey-3)+' 59,'+(ey-5)+' 66,'+(ey-2)+' 65,'+ey+' 54,'+(ey-1),gray?silver:ink);
 a+=r(34,ey,8,2,s[4])+r(55,ey,8,2,s[4])+r(38,ey,3,2,ink)+r(56,ey,3,2,ink)+r(39,ey,1,1,'#e0d6c4')+r(56,ey,1,1,'#e0d6c4');
 a+=p('47,48 51,49 '+(51+nose)+',59 55,64 49,66 43,64 46,60',s[1])+p('47,50 49,53 48,61 44,63 49,64 51,62',s[4])+r(45,64,3,1,s[0])+r(51,64,3,1,s[0]);
 a+=p('39,70 44,68 49,69 54,68 59,70 53,72 44,72',s[0])+r(43,73,11,2,s[3])+l(36,59,39,64,s[1])+l(59,63,62,57,s[1])+l(34,45,44,44,s[2])+l(36,42,45,41,s[3]);
 if(glasses){for(const x of [30,53]){a+=r(x,ey-2,14,1,ink)+r(x,ey+5,14,1,ink)+r(x,ey-1,1,6,ink)+r(x+13,ey-1,1,6,ink)}a+=r(44,ey,9,1,ink)}
 if(gray)a+=p('24,38 30,35 30,46 27,54 24,50',silver)+p('72,38 66,36 67,47 70,54 73,49',silver);
 // Peaked cap, fabric panels, visor, badge and restrained trim.
 a+=p('17,32 16,25 22,17 35,11 60,11 74,17 80,25 79,34 66,39 30,39',u[0])+p('19,25 27,17 39,13 59,13 70,18 77,25 63,26 33,26',u[1])+p('25,20 37,15 58,15 68,20 60,21 34,21',u[2])+p('19,28 77,28 76,34 20,34',u[0])+r(22,32,52,2,gold)+p('19,34 77,34 72,39 59,41 35,41 24,39',ink)+r(28,35,40,1,'#65757a');
 a+=p('48,17 53,21 51,26 45,26 43,21',gold)+r(47,19,2,6,'#e8d3a0')+r(45,23,6,1,'#e8d3a0');
 a+=r(0,0,96,1,'#b59d6b')+r(0,111,96,1,'#7c694c')+r(0,0,1,112,'#b59d6b')+r(95,0,1,112,'#7c694c');
 const result=svg('sd26Portrait portrait8 sd47Portrait',96,112,a,q.name+' · 창작 레트로 초상 (실제 사진 아님)');cache.set(key,result);return result;
}
window.sd26Portrait=portrait;
const shipCache=new Map();
function ship(q){
 const t=q.abbr||'DD',key=t;if(shipCache.has(key))return shipCache.get(key);
 let a=r(0,0,192,64,'#233d4b')+r(0,25,192,16,'#385b68')+r(0,41,192,23,'#285364');
 for(let y=43;y<64;y+=3)for(let x=(y*7)%19;x<190;x+=19)a+=r(x,y,4+(x%9),1,y%2?'#547e85':'#345f70');
 const dark='#35464e',mid='#71898d',light='#b8c6bd',edge='#e1dfc5',shadow='#536a72';
 let left=t==='SS'?21:t==='DD'?14:8,right=t==='SS'?170:184;
 a+=p(left+',43 '+(left+8)+',40 '+(right-7)+',40 '+right+',43 '+(right-13)+',49 '+(left+13)+',49',dark)+p((left+2)+',39 '+(right-8)+',39 '+right+',40 '+(right-12)+',46 '+(left+9)+',46',mid)+r(left+7,39,right-left-15,1,edge)+r(left+15,44,right-left-29,1,shadow);
 const mast=(x,y)=>{a+=l(x,y,x,39,edge)+l(x-7,y+9,x+7,y+9,light)+l(x-5,y+10,x,y+1,shadow)+l(x+5,y+10,x,y+1,shadow)+r(x-1,y-1,3,2,edge)};
 const gun=(x,y,n,dir)=>{a+=r(x-5,y+4,12,3,dark)+p((x-5)+','+(y+4)+' '+(x-3)+','+y+' '+(x+5)+','+y+' '+(x+8)+','+(y+4),light);for(let i=0;i<n;i++)a+=l(x+dir*3,y+1+i,x+dir*15,y-2+i,edge)};
 if(t==='CV'){a+=p('9,34 21,30 178,30 184,33 177,38 12,38',light)+r(19,32,156,4,shadow);for(let x=24;x<172;x+=12)a+=r(x,34,7,1,edge);a+=r(115,24,25,6,mid)+r(118,20,17,4,light)+r(120,21,14,1,dark)+r(132,15,4,5,shadow);mast(126,8);for(const x of [35,52,69]){a+=r(x,30,12,1,edge)+r(x+5,27,2,6,light)}}
 else if(t==='SS'){a+=p('20,39 28,34 56,33 142,33 164,36 171,39 160,42 32,42',shadow)+r(80,27,28,7,mid)+r(85,24,15,3,light)+l(95,24,95,13,edge)+l(95,13,102,13,edge)+r(32,35,120,1,light)}
 else if(t==='AO'){a+=r(23,34,97,5,shadow)+r(29,31,22,3,mid)+r(58,31,24,3,mid)+r(90,31,22,3,mid)+r(133,25,25,14,mid)+r(136,22,19,4,light)+r(139,23,13,1,dark);mast(45,13);mast(113,13);a+=l(45,22,113,22,edge)}
 else{const heavy=['BB','SB','CA'].includes(t),big=['BB','SB'].includes(t);a+=r(65,31,66,8,shadow)+r(73,26,40,5,mid)+r(76,22,18,4,light)+r(78,23,14,1,dark)+r(81,17,9,5,mid);mast(86,7);for(const x of big?[108,123]:[111]){a+=p((x-4)+',31 '+(x-3)+',17 '+(x+4)+',17 '+(x+6)+',31',shadow)+r(x-3,17,7,2,dark)+r(x-2,20,2,9,light)}gun(31,32,big?3:heavy?2:1,-1);if(heavy)gun(49,27,big?3:2,-1);gun(153,32,big?3:heavy?2:1,1);if(big)gun(137,27,3,1);for(const x of [56,65,127,143])a+=r(x,35,3,2,edge);for(let x=30;x<165;x+=8)a+=r(x,42,2,1,dark)}
 a+=r(23,50,74,1,'#7fa3a3')+r(112,52,62,1,'#749aa0')+r(41,54,37,1,'#507b85');
 const result=svg('ship-art sd26Ship sd47Ship',192,64,a,t+' 함종 창작 도트 삽화');shipCache.set(key,result);return result;
}
window.sd26Ship=ship;
const oldShip=shipArt;shipArt=t=>window.sd26PixelArt?ship({abbr:t}):oldShip(t);
const css=document.createElement('style');css.textContent='body.sd26-retro .sd47Portrait{image-rendering:pixelated;max-height:112px;width:100%;height:auto}body.sd26-retro .sd47Ship{image-rendering:pixelated;max-height:74px}body.sd26-retro .person-card .monogram:has(.sd47Portrait){width:76px;height:89px;flex:none}body.sd26-retro .person-card .monogram .sd47Portrait{display:block;width:100%;height:100%}@media(max-width:760px){body.sd26-retro .person-card .monogram:has(.sd47Portrait){width:62px;height:73px}}';document.head.append(css);
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9047'};updateHome09();
})();
