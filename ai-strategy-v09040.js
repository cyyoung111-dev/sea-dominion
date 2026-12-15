/* v0.9040: differentiated fictional campaign AI, public board state and own units only. */
(()=>{
const types={us:'major',jp:'major',uk:'major',de:'major',it:'regional',fr:'regional',su:'regional',nl:'regional',au:'regional',ca:'regional',cn:'regional',br:'regional',pl:'small',no:'small',gr:'small',nz:'small',fi:'small',ro:'small',th:'small',se:'neutral',tr:'neutral',es:'neutral',pt:'neutral',ar:'neutral',za:'small',dk:'small',cl:'neutral'};
const labels={major:'해상권 확대',regional:'지역 거점 우선',small:'본토 방어·재건',neutral:'중립 유지·자국 방어'};
const type=k=>types[k]||'regional',small=k=>['small','neutral'].includes(type(k));
const doctrines={
 us:['산업·함대 확장',2,1,1,12],jp:['거점 유지·함대 집중',4,3,1,18],uk:['교역·호송망 유지',3,1,3,16],de:['교역 경쟁·지역 집중',2,2,2,13],
 it:['지중해 지역 집중',3,3,1,14],fr:['본토 재건·지역 안정',4,2,2,18],su:['연안 보전·본토 유지',5,2,0,20],nl:['교역 거점 유지',3,2,3,18],au:['남태평양 거점 유지',4,2,2,18],ca:['대서양 교역 유지',3,1,3,18],cn:['연안 재건',5,3,0,20],br:['지역 교역 유지',3,2,3,18],
 pl:['독립·본토 보전',5,3,0,35],no:['연안·교역 보전',5,2,2,35],gr:['연안·본토 보전',5,3,0,35],nz:['지역 방위·호송',4,2,2,35],fi:['본토 방어',5,3,0,35],ro:['연안 방위',5,3,0,35],th:['지역 자립',4,3,1,35],se:['무장 중립·경제 유지',5,2,3,40]
};
Object.assign(doctrines,{tr:['해협 방어·중립 교역',5,3,3,40],es:['연안 보전·함대 재건',5,2,2,40],pt:['대서양 교역·항구 보전',5,2,3,40],ar:['남대서양 연안 방어',5,2,2,35],za:['희망봉 호송·항구 방어',5,2,3,35],dk:['해협 방어·해군 존속',5,3,1,40],cl:['남태평양 연안·교역 보전',5,2,3,40]});
const doctrine=k=>doctrines[k]||['균형형',3,2,1,20];
window.sd49Doctrine=k=>{const [label,home,region,trade,reserve]=doctrine(k);return {label,home,region,trade,reserve}};
function weights(k,level='normal'){
 const d=window.sd49Doctrine(k),scale={easy:.5,normal:1,hard:1.15,expert:1.3}[level]??1;
 return {...d,home:d.home*scale,region:d.region*scale,trade:d.trade*scale};
}
window.sd49Weights=weights;

const threat=(k,i,except=-1)=>neighbors(i,k).filter(j=>j!==except&&state.cities[j].owner!==k&&relation(k,state.cities[j].owner)==='war').length;
const homeLost=k=>state.cities[HOMES[k]]?.owner!==k;
window.sd40Force=(k,i,t,army,cap)=>{
 const own=army.filter(s=>SHIPS[s.k]?.side===k&&total(s.hp)>0).sort((a,b)=>strength02(b)-strength02(a)||a.id-b.id);
 if(!own.length)return [];
 // A threatened small-country home must retain one living unit if another hostile route remains.
 const retain=i===HOMES[k]&&threat(k,i,t)>0&&(small(k)||doctrine(k)[1]>=4)?1:0;
 return own.slice(0,Math.min(cap,Math.max(0,own.length-retain)));
};
window.sd40Score=(k,i,t)=>{
 let score=t===HOMES[k]&&homeLost(k)?(small(k)?22:12):0;
 if(small(k)){score+=neighbors(t,k).filter(j=>state.cities[j].owner===k).length*1.5;score-=i===HOMES[k]?threat(k,i,t)*2:0}
 if(type(k)==='regional'&&theaterOf(t)===theaterOf(HOMES[k]))score+=3;
 const d=weights(k,state.difficulty);if(theaterOf(t)===theaterOf(HOMES[k]))score+=d.region;
 if(t===HOMES[k]&&homeLost(k))score+=d.home;
 if(i===HOMES[k]&&threat(k,i,t)>0)score-=d.home;
 if(['trade','base'].includes(specialty06(t)))score+=d.trade;
 return score;
};
window.sd40CashReserve=k=>small(k)&&homeLost(k)?15:doctrine(k)[4];
window.sd40Frontiers=(k,ports)=>ports.slice().sort((a,b)=>{const value=i=>((i===HOMES[k]?6:0)+threat(k,i)*2)+(homeLost(k)&&neighbors(i,k).includes(HOMES[k])?12:0)-cityShips(i).filter(s=>SHIPS[s.k]?.side===k).length;return value(b)-value(a)||a-b});
function paint(){if(!state||home09||battle||section8!=='dip')return;for(const card of $('dipView').querySelectorAll('[data-affinity-nation]')){const k=card.dataset.affinityNation;if(!types[k])continue;let p=card.querySelector('.sd40Doctrine');if(!p){p=document.createElement('small');p.className='sd40Doctrine';p.style.display='block';p.style.color='var(--muted)';card.append(p)}p.textContent='AI 기본 성향 · '+labels[type(k)]+' / '+doctrine(k)[0]}}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9040'};updateHome09();
})();