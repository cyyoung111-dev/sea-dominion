/* v0.9040: differentiated fictional campaign AI, public board state and own units only. */
(()=>{
const types={us:'major',jp:'major',uk:'major',de:'major',it:'regional',fr:'regional',su:'regional',nl:'regional',au:'regional',ca:'regional',cn:'regional',br:'regional',pl:'small',no:'small',gr:'small',nz:'small',fi:'small',ro:'small',th:'small',se:'neutral'};
const labels={major:'해상권 확대',regional:'지역 거점 우선',small:'본토 방어·재건',neutral:'중립 유지·자국 방어'};
const type=k=>types[k]||'regional',small=k=>['small','neutral'].includes(type(k));
const threat=(k,i,except=-1)=>neighbors(i).filter(j=>j!==except&&state.cities[j].owner!==k&&relation(k,state.cities[j].owner)==='war').length;
const homeLost=k=>state.cities[HOMES[k]]?.owner!==k;
window.sd40Force=(k,i,t,army,cap)=>{
 const own=army.filter(s=>SHIPS[s.k]?.side===k&&total(s.hp)>0).sort((a,b)=>strength02(b)-strength02(a)||a.id-b.id);
 if(!own.length)return [];
 // A threatened small-country home must retain one living unit if another hostile route remains.
 const retain=small(k)&&i===HOMES[k]&&threat(k,i,t)>0?1:0;
 return own.slice(0,Math.min(cap,Math.max(0,own.length-retain)));
};
window.sd40Score=(k,i,t)=>{
 let score=t===HOMES[k]&&homeLost(k)?(small(k)?22:12):0;
 if(small(k)){score+=neighbors(t).filter(j=>state.cities[j].owner===k).length*1.5;score-=i===HOMES[k]?threat(k,i,t)*2:0}
 if(type(k)==='regional'&&theaterOf(t)===theaterOf(HOMES[k]))score+=3;
 return score;
};
window.sd40CashReserve=k=>small(k)?(homeLost(k)?15:35):type(k)==='regional'?20:10;
window.sd40Frontiers=(k,ports)=>ports.slice().sort((a,b)=>{const value=i=>((i===HOMES[k]?6:0)+threat(k,i)*2)+(homeLost(k)&&neighbors(i).includes(HOMES[k])?12:0)-cityShips(i).filter(s=>SHIPS[s.k]?.side===k).length;return value(b)-value(a)||a-b});
function paint(){if(!state||home09||battle||section8!=='dip')return;for(const card of $('dipView').querySelectorAll('[data-affinity-nation]')){const k=card.dataset.affinityNation;if(!types[k])continue;let p=card.querySelector('.sd40Doctrine');if(!p){p=document.createElement('small');p.className='sd40Doctrine';p.style.display='block';p.style.color='var(--muted)';card.append(p)}p.textContent='AI 기본 성향 · '+labels[type(k)]}}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9040'};updateHome09();
})();