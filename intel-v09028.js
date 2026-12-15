/* Fictional alternate-history game events. No real-world operational procedures. */
(()=>{
const actions={split:{name:'동맹 파기',cost:80,chance:35,desc:'교전 상대 두 국가의 동맹을 평화 상태로 전환'},conflict:{name:'적국 간 분쟁',cost:100,chance:30,desc:'평화 상태인 교전 상대 두 국가를 상호 교전 상태로 전환'},cabinet:{name:'정부 위기 · 가상 쿠데타',cost:120,chance:25,desc:'대상 국가에 4턴간 임시정부 상태와 생산 감소 부여'}};
const alt=()=>!!state?.alliance18||state?.history==='free';
const foes=()=> (state.activeNations9||nations).filter(k=>k!==state.side&&relation(state.side,k)==='war'&&count03(k)>0);
const live=(s,k)=> (s?.cabinet28?.[k]||0)>s.turn;

// The existing abstract game events use a bounded, visible probability and the shared intelligence action budget.
function chanceFor(base,skill,difficulty){
 const adjustment={easy:5,normal:0,hard:-5,expert:-10}[difficulty]??0;
 return Math.max(10,Math.min(65,base+Math.round((skill-45)/5)+adjustment))
}
function plan(kind,a,b){
 const q=actions[kind];if(!q||!state)return null;
 const ks=foes(),skill=intelSkill04(),chance=chanceFor(q.chance,skill,state.difficulty),reserve=Math.max(0,prefs01().reserve);
 const reason=building9||home09||battle||ended()?'현재 실행 불가':!alt()?'역사 모드 제한':!ks.includes(a)?'대상 국가 선택':kind==='cabinet'&&live(state,a)?'효과 적용 중':kind!=='cabinet'&&(a===b||!ks.includes(b))?'서로 다른 대상 선택':kind!=='cabinet'&&relation(a,b)!==(kind==='split'?'ally':'peace')?'현재 외교 관계와 불일치':!slots03()?'이번 턴 정보 작전 한도 소진':state.gold-q.cost<reserve?'예비 자금 부족':'';
 return {kind,a,b,cost:q.cost,chance,skill,reason,ok:!reason}
}
window.sd59IntelChance=chanceFor;window.sd59IntelPlan=plan;
function eligible(kind,a,b){return !!plan(kind,a,b)?.ok}
function effect(kind,a,b){const p=plan(kind,a,b);if(!p?.ok||!spendIntel04(p.cost))return false;const q=actions[kind],ok=Math.random()*100<p.chance;let message=q.name+' · '+short03(a)+(kind==='cabinet'?'':' / '+short03(b));if(ok){if(kind==='cabinet'){(state.cabinet28??={})[a]=state.turn+4;message+=' · 임시정부 4턴 / 생산 20% 감소'}else{const key=pair(a,b);state.diplomacy[key]=kind==='split'?'peace':'war';delete state.truce[key];message+=' · 외교 관계 변경'}}else message+=' · 실패 / 비용 소모';history04(message);event07('정보',message);render();persist();drawIntel03();return true}
const prod=production06;production06=function(i){const r=prod(i);if(state&&live(state,state.cities[i].owner))for(const k of Object.keys(r))r[k]=Math.floor(r[k]*.8);return r};
const valid=validate02;validate02=function(d){const x=valid(d),s=x.state,v=s.cabinet28;if(v!==undefined){if(!v||typeof v!=='object'||Array.isArray(v)||Object.keys(v).length>nations.length-1||Object.entries(v).some(([k,n])=>!nations.includes(k)||k===s.side||!Number.isInteger(n)||n<0||n>s.turn+4))throw Error('임시정부 저장 오류')}return x};
const box=document.createElement('section');box.id='sd28Covert';box.innerHTML='<h3>가상 외교 정보 작전</h3><p id="sd28IntelMode" class="muted"></p><div class="row"><label>대상 국가<select id="sd28TargetA"></select></label><label>상대 국가<select id="sd28TargetB"></select></label></div><div id="sd28IntelActions"></div><p id="sd28IntelStatus" role="status"></p>';$('intelHistory03').before(box);
const css=document.createElement('style');css.textContent='#sd28Covert{border:1px solid var(--line);padding:8px;margin:8px 0;background:#172f3b}#sd28Covert .row>label{flex:1;min-width:110px}#sd28Covert select{width:100%;min-width:0}#sd28IntelActions{display:grid;grid-template-columns:repeat(auto-fit,minmax(150px,1fr));gap:5px}#sd28IntelActions button{text-align:left;min-height:68px;white-space:normal}#sd28IntelActions small{display:block;margin-top:3px;line-height:1.4}';document.head.append(css);
for(const [k,q] of Object.entries(actions)){const b=document.createElement('button');b.type='button';b.dataset.sd28Action=k;b.innerHTML=window.sd28Icon(k==='cabinet'?'people':'dip')+'<b>'+q.name+'</b><small>'+q.cost+'금 · 성공 '+q.chance+'% · '+q.desc+'</small>';b.onclick=()=>{const a=$('sd28TargetA').value,c=$('sd28TargetB').value;if(!eligible(k,a,c))return;if(confirm(q.name+' 가상 작전을 실행합니까? 성공 '+plan(k,a,c).chance+'% · '+q.cost+'금 및 정보 작전 1회 소모.'))effect(k,a,c)};$('sd28IntelActions').append(b)}
function update(){if(!state||building9)return;const ks=foes(),a=$('sd28TargetA'),b=$('sd28TargetB'),oldA=a.value,oldB=b.value,key=ks.join(',');if(a.dataset.key!==key){for(const e of [a,b]){e.replaceChildren(...ks.map(k=>new Option(short03(k),k)));e.dataset.key=key}if(ks.includes(oldA))a.value=oldA;if(ks.includes(oldB))b.value=oldB;else if(ks.length>1)b.value=ks[1]}
 $('sd28IntelMode').textContent=alt()?'대체역사 게임 규칙 · 정보 담당관 실효 능력·난이도에 따른 성공률 · 예비 자금 및 기존 정보 작전 한도 공유':'역사 모드 · 역사적 동맹 보호로 가상 진영 변경 및 쿠데타 비활성화';a.disabled=b.disabled=!alt()||!ks.length;for(const btn of box.querySelectorAll('[data-sd28-action]')){const p=plan(btn.dataset.sd28Action,a.value,b.value),q=actions[btn.dataset.sd28Action];btn.disabled=!p?.ok;btn.querySelector('small').textContent=q.cost+'금 · 성공 '+p.chance+'% · '+q.desc+(p.reason?' · '+p.reason:'');}
 const active=ks.filter(k=>live(state,k));$('sd28IntelStatus').textContent=(a.value&&b.value&&a.value!==b.value?'선택 관계: '+relation(a.value,b.value)+' · 우호도 '+window.sd27Affinity(a.value,b.value):'두 국가를 선택하세요')+(active.length?' · 임시정부: '+active.map(k=>short03(k)+' '+(state.cabinet28[k]-state.turn)+'턴').join(', '):'')}
$('sd28TargetA').onchange=update;$('sd28TargetB').onchange=update;
const draw=drawIntel03;drawIntel03=function(){draw();update()};
const renderBase=render;render=function(){renderBase();if(state&&section8==='intel'&&!home09&&!battle)update()};
})();
