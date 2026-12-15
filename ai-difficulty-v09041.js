/* v0.9041 — difficulty adjusts fictional AI decisions, not historical affiliations. */
(()=>{
const levels={
 easy:{actorCap:3,threshold:1.4,battleAP:2,rank:2,reserveFactor:1.3,description:'신중한 AI · 적은 작전 · 느슨한 후보 선택'},
 normal:{actorCap:6,threshold:.85,battleAP:3,rank:1,reserveFactor:1,description:'국가별 기본 성향 · 균형형 AI'},
 hard:{actorCap:6,threshold:.78,battleAP:4,rank:0,reserveFactor:1,description:'적극적인 AI · 최적 후보 선택 · 강화된 전투'},
 expert:{actorCap:7,threshold:.7,battleAP:4,rank:0,reserveFactor:.85,description:'가장 적극적인 AI · 높은 작전 빈도 · 강화된 전투'}
};
const policy=level=>levels[level||state?.difficulty]||levels.normal;
window.sd41Policy=policy;
window.sd41Pick=opts=>{const a=opts.slice().sort((x,y)=>y.score-x.score);if(!a.length)return null;const rank=policy().rank;return a[Math.min(rank===2?Math.floor(Math.random()*Math.min(3,a.length)):0,a.length-1)]};
const reserve=window.sd40CashReserve;window.sd40CashReserve=k=>Math.ceil(reserve(k)*policy().reserveFactor);
const note=document.createElement('small');note.id='sd41Difficulty';note.style.display='block';note.style.color='var(--muted)';note.style.lineHeight='1.5';$('difficulty').after(note);
function setup(){const p=policy($('difficulty').value);note.textContent=p.description+' · 적 전투 행동력 '+p.battleAP+' · 국가별 외교 관계는 유지'}
$('difficulty').addEventListener('change',setup);const preview=setupPreview8;setupPreview8=function(){preview();setup()};setup();
const baseHQ=renderHQ;renderHQ=function(){baseHQ();if(!state||home09||battle||section8!=='dip')return;for(const e of $('dipView').querySelectorAll('.sd40Doctrine'))if(!e.textContent.includes(' · 난이도'))e.textContent+=' · 난이도 '+rules().label};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9041'};updateHome09();
})();