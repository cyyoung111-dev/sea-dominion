/* v0.9038: recovery advice and targeted peaceful decisions. */
(()=>{
const card=document.createElement('section');card.id='sd38Recovery';card.hidden=true;card.innerHTML='<b id="sd38Title"></b><p id="sd38Reason" class="muted"></p><div id="sd38Actions" class="row"></div>';$('sd37Council').after(card);
const css=document.createElement('style');css.textContent='#sd38Recovery{border:1px solid #b29866;background:#213c45;margin:6px 0;padding:8px}#sd38Recovery[hidden]{display:none!important}#sd38Recovery b{color:var(--gold)}#sd38Recovery button{min-height:42px;white-space:normal}';document.head.append(css);
function paint(){card.hidden=building9||!state||home09||!!battle||section8!=='map'||ended()||!state.national30; if(card.hidden)return;
 const g=state.national30,own=ownedPorts06(state.side),lost=!mine(g.home),result=goalStatus(),unmet=result.conditions.filter(x=>!x.ok);
 const host=$('sd38Actions');host.replaceChildren();$('sd38Title').textContent=lost?'본토 회복 계획':'국가 목표 · 다음 과제';$('sd38Reason').textContent=lost?'본토 '+name(g.home)+' 상실 · 남은 항구 '+own.length+'개. 승리 조건은 유지됩니다. 자국 군항에서 긴급 보급 후 합법적인 이동·출정을 준비하세요.':unmet.map(x=>x.label+' '+x.value+'/'+x.target).join(' · ');
 function link(label,fn){const b=document.createElement('button');b.type='button';b.textContent=label;b.onclick=fn;host.append(b)}
 if(lost){const o=sd37Options().find(x=>x.kind==='recover');link(o?'본토 탈환 후보':'본토 위치 확인',()=>{if(o)state.active=o.fleet;choosePort(g.home,true)});link('현지 보급·함대 준비',()=>sectionSwitch8('fleet'));link('항구 복구·군항 개발',()=>openEco06());}
 else{if(g.gold>state.gold||g.commerce>state.cities[g.home].commerce)link('경제·내정 개선',()=>openEco06());if(g.neutral&&(state.activeNations9||nations).some(k=>k!==state.side&&relation(state.side,k)==='war'))link('외교 관계 확인',()=>sectionSwitch8('dip'));if(g.regionTarget||own.length<g.own)link('작전 후보 확인',()=>$('sd37Council').scrollIntoView({block:'nearest'}));if(!host.children.length)link('인사·교육 및 다음 턴 준비',()=>sectionSwitch8('people'));}
}
const ren=render;render=function(){ren();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9038'};updateHome09();
})();