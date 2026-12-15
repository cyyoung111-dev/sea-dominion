/* v0.9028: local, procedural pixel-art layer; retains the existing geographic and game data. */
(()=>{
const R=(x,y,w,h,c)=>'<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" fill="'+c+'"/>';
const palette={s:'#163343',w:'#3a7586',l:'#8ec5c6',g:'#ccae72',d:'#526970',a:'#d1d8c6',r:'#b66d61',n:'#263c49'};
const sprites={
 map:['..gggg..........','..gllg..ggggg...','..gllgggglllg...','..gllgggglllg...','..gllg..glllg...','..gllg..glllg...','..gllg..glllg...','..gggg..ggggg...'],
 fleet:['.......a........','.......a........','.....aaaaa......','.....aaddd......','..aaaaaadaaaa...','.aaaaaaaaaaaaaa.','..dddddddddddd..','...wwwwwwwwww...'],
 yard:['...ggggggggg....','...g.......g....','...g.......g....','...g......ggg...','...g........d...','...g..aaaaaad...','gggggggggggggggg','dddddddddddddddd'],
 people:['......gggg......','....gggggggg....','....dddddddd....','.....aaaaaa.....','.....anaana.....','......aaaa......','...ddddaddddd...','..dddggagggddd..'],
 tech:['......aaa.......','......a.a.......','......a.a.......','.....a...a......','....a.....a.....','...allllllla....','...allllllla....','....aaaaaaa.....'],
 dip:['..gggg...gggg...','..gddg...gddg...','...ggg...ggg....','.....gaag.......','....gaaaag......','...gaaggaag.....','..ggg....ggg....','................'],
 eco:['....ggggggg.....','...gaaaaaaag....','...gaggggagg....','...gaaaaaaag....','...ggggggggg....','...gdddddddg....','...ggggggggg....','................'],
 intel:['................','.....gggggg.....','...ggaaaaaggg...','..gaaddddaaggg..','..gaaddddaaggg..','...ggaaaaaggg...','.....gggggg.....','................'],
 ops:['....gggggggg....','....gaaaaaag....','....gaggggag....','....gaaaaaag....','....gaggggag....','....gaaaaaag....','....gaggggag....','....gggggggg....'],
 turn:['..g.....g.......','..gg....gg......','..ggg...ggg.....','..gggg..gggg....','..gggg..gggg....','..ggg...ggg.....','..gg....gg......','..g.....g.......'],
 more:['................','................','..gg..gg..gg....','..gg..gg..gg....','..gg..gg..gg....','................','................','................'],
 fuel:['.....aaa........','....agggga......','....agggga......','....agggga......','....agggga......','....agggga......','.....aaaa.......','................']
};
function sprite(k,cls='sd28Icon'){const rows=sprites[k]||sprites.ops;let art='';for(let y=0;y<rows.length;y++)for(let x=0;x<rows[y].length;x++){const c=palette[rows[y][x]];if(c)art+=R(x,y,1,1,c)}return '<svg class="'+cls+'" viewBox="0 0 16 8" shape-rendering="crispEdges" aria-hidden="true" focusable="false">'+art+'</svg>'}
window.sd28Icon=sprite;
const nav={mapTab8:'map',fleetTab:'fleet',yardTab:'yard',peopleTab:'people',techTab:'tech',dipTab:'dip',navEco06:'eco',intelNav03:'intel',navDesign05:'yard',navOps07:'ops',endTurn:'turn'};
function adorn(el,k){if(!el)return;el.querySelector(':scope > .sd27Icon')?.remove();if(el.querySelector(':scope > .sd28Icon'))return;el.insertAdjacentHTML('afterbegin',sprite(k))}
function navArt(){for(const [id,k] of Object.entries(nav))adorn($(id),k);adorn($('nav8').querySelector('.more08>summary'),'more');for(const b of document.querySelectorAll('[data-tab07]'))adorn(b,({missions:'fleet',nation:'eco',crew:'people',dipl:'dip',record:'ops'})[b.dataset.tab07]);for(const b of document.querySelectorAll('[data-eco-tab]'))adorn(b,({trade:'eco',cities:'yard',research:'tech'})[b.dataset.ecoTab])}
function scene(kind='map'){let g=R(0,0,96,24,'#233e4b')+R(0,13,96,11,'#264f60')+R(72,3,7,7,'#d7c494');for(let x=0;x<96;x+=8){let h=3+(x*13%7);g+=R(x,13-h,8,h,'#405b55')}g+=R(0,13,96,2,'#798e7b');for(let x=3;x<96;x+=14)g+=R(x,20+x%3,8,1,'#527c87');
 if(kind==='yard'||kind==='eco'){g+=R(8,7,16,6,'#81908a')+R(9,5,14,2,'#bdad87')+R(30,3,2,11,'#c3b079')+R(30,3,19,2,'#c3b079')+R(47,5,1,5,'#c3b079')+R(56,8,19,5,'#81908a');for(let x=58;x<74;x+=5)g+=R(x,9,2,2,'#d0bd89')}
 else if(kind==='intel'){g+=R(42,2,2,12,'#c0cbc0')+R(35,5,16,2,'#c0cbc0')+R(38,7,10,2,'#809b9c')+R(40,10,6,3,'#81908a')}
 else if(kind==='dip'||kind==='people'){for(let x of [23,53])g+=R(x,5,2,9,'#c2c7bd')+R(x+2,5,13,7,x===23?'#8ea9a4':'#a97766')+R(x+2,8,13,1,'#d7bd85')}
 else {g+=R(17,15,61,3,'#c2ccbf')+R(21,18,53,2,'#607d84')+R(31,12,12,3,'#a3b5b1')+R(44,10,13,5,'#acbdb6')+R(50,6,2,4,'#c2ccbf')+R(61,12,10,3,'#a3b5b1')}
 return '<svg class="sd28Scene" viewBox="0 0 96 24" shape-rendering="crispEdges" aria-hidden="true">'+g+'</svg>'}
const port=portArt8;portArt8=function(i){if(!window.sd26PixelArt)return port(i);const t=CITIES[i][3],k=/공업|조선|군항|무역|상업/.test(t)?'yard':'map';return '<div class="port-art8 sd28Port" role="img" aria-label="'+html8(t)+' 도트 항구">'+scene(k)+'</div>'};
const deck=deck02;deck02=function(q,vertical=false){if(!window.sd26PixelArt)return deck(q,vertical);const w=q.len*12,t=q.abbr;let g=R(3,3,w-6,6,'#9badac')+R(1,5,w-2,2,'#9badac')+R(5,8,w-10,1,'#4f6b75');if(t==='CV'){g+=R(5,4,w-10,4,'#768b8c');for(let x=6;x<w-5;x+=5)g+=R(x,5,2,1,'#e3cf9c')}else{g+=R(Math.floor(w/2)-2,2,4,8,'#d4d7c4');if(t!=='SS')for(let x of [7,w-9])g+=R(x,4,4,4,'#50656c')+R(x+1,5,5,1,'#d4d7c4')}return '<svg class="deck02 '+(vertical?'vertical02':'')+' sd28Deck" viewBox="0 0 '+w+' 12" shape-rendering="crispEdges" role="img" aria-label="'+html8(q.name)+' 도트 평면 삽화">'+g+'</svg>'};
const css=document.createElement('style');css.textContent=`
.sd28Icon{width:25px;height:17px;flex:none;vertical-align:middle;margin-right:3px;image-rendering:pixelated}.sd28Scene{width:100%;display:block;max-height:105px;image-rendering:pixelated;border:1px solid #526b70}.sd28Port .sd28Scene{max-height:72px}.sd28SectionArt{margin:4px 0 8px}.sd28SectionArt[hidden]{display:none!important}#home09 .sd28Scene{max-height:130px;margin:8px auto;max-width:520px}#home09 .home-tile09 .sd28Icon{width:42px;height:24px;margin:0 0 3px}#stats .sd28Icon{width:20px;height:12px}body.sd26-retro .panel,body.sd26-retro .card,body.sd26-retro button,body.sd26-retro .home-tile09{border-radius:2px!important}body.sd26-retro .home-brand09{letter-spacing:.03em}body.sd26-retro #battleView .cell{border-radius:0!important}body.sd26-retro #battleView .grid{gap:2px}body.sd26-retro #atlas{image-rendering:pixelated}body:not(.sd26-retro) .sd28SectionArt,body:not(.sd26-retro) #home09 .sd28Scene{display:none!important}
@media(max-width:760px){#nav8>button .sd28Icon,#nav8>details>summary .sd28Icon{width:24px;height:15px;margin:0}.sd28Scene{max-height:65px}#home09 .sd28Scene{max-height:85px}#home09 .home-tile09 .sd28Icon{width:32px;height:18px}}
`;document.head.append(css);
const hero=document.querySelector('.home-brand09');hero?.insertAdjacentHTML('beforeend',scene('fleet'));
for(const [id,k] of [['homeNew09','fleet'],['homeContinue09','ops'],['homeCloud09','eco'],['homeTutorial09','intel']])adorn($(id),k);
const art=document.createElement('div');art.className='sd28SectionArt';$('hqTitle8').after(art);
let last=null;
function sectionArt(){const k=section8;if(k!==last){last=k;art.innerHTML=scene(k)}art.hidden=k==='map'||!window.sd26PixelArt;for(const [id,kind] of [['eco06','eco'],['intelDialog03','intel'],['design05','yard'],['ops07','ops']]){const el=$(id);if(!el.querySelector(':scope > .sd28SectionArt')){const a=document.createElement('div');a.className='sd28SectionArt';a.innerHTML=scene(kind);el.firstElementChild.after(a)}}}
const stats=renderStats;renderStats=function(){stats();for(const e of $('stats').querySelectorAll('.stat')){const t=e.textContent,k=t.includes('자금')?'eco':t.includes('연료')?'fuel':t.includes('함대')?'fleet':t.includes('영토')?'map':t.includes('군수')?'yard':t.includes('턴')?'turn':null;if(k)adorn(e,k)}};
const draw=drawAtlas;drawAtlas=function(...args){const res=draw(...args);if(!window.sd26PixelArt||!state||home09||battle||building9||section8!=='map')return res;for(const g of $('atlas').querySelectorAll('[data-port]')){const c=[...g.querySelectorAll('circle')].find(e=>!['transparent','none',null].includes(e.getAttribute('fill')));if(!c)continue;const x=Number(c.getAttribute('cx')),y=Number(c.getAttribute('cy')),r=Number(c.getAttribute('r'));if(!Number.isFinite(x+y+r))continue;const p=svgEl('rect',{x:x-r,y:y-r,width:2*r,height:2*r,fill:c.getAttribute('fill'),stroke:'#142b34','stroke-width':r*.25,'pointer-events':'none',class:'sd28PortMarker'});c.after(p);c.setAttribute('opacity','0')}return res};
const hq=renderHQ;renderHQ=function(){hq();navArt();sectionArt()};
const d07=draw07;draw07=function(){d07();navArt()};const d06=drawEco06;drawEco06=function(){d06();navArt()};
const ren=render;render=function(){ren();if(!building9){navArt();sectionArt()}};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);navArt();sectionArt();return result};
navArt();sectionArt();
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9028'};updateHome09();
})();
