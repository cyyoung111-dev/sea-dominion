/* v0.9032: decision-focused personnel assignments and academy, using existing experience and rank rules. */
(()=>{
const reserve=()=>Math.max(0,prefs01().reserve);
const owned=j=>state.people.includes(j)&&allowedPerson(j);

// Experience and loyalty make the same officer more or less effective in existing civilian and intelligence roles.
function effectiveAbility(base,xp=0,rank=0,loyalty=75){
 if(!Number.isFinite(base))return 0;
 return Math.max(0,Math.min(100,Math.round(base+Math.floor(Math.max(0,Math.min(400,xp))/80)+Math.max(0,Math.min(3,rank))*2+Math.floor((Math.max(0,Math.min(100,loyalty))-75)/5))))
}
function effective(j,attr){
 if(!state||!Number.isInteger(j)||!owned(j))return 0;
 const p=PEOPLE[j],d=state.personData[j];return Math.min(100,effectiveAbility(p[attr],d.xp||0,d.rank||0,d.loyalty??75)+(state.career73?.[j]?.focus===attr?4:0))
}
function governorYield(base,j){
 if(!state||!Number.isInteger(j)||!owned(j))return base;
 return Math.max(1,Math.round(base*(1+(effective(j,'politics')-PEOPLE[j].politics)/250)))
}
window.sd58Staff={effectiveAbility,effective,governorYield};
const previousYield=baseYield05;baseYield05=function(i){const b=previousYield(i);return mine(i)?governorYield(b,state.cities[i].governor):b};
const previousIntel=intelSkill04;intelSkill04=function(){const j=state?.strat04?.officer;return Number.isInteger(j)&&owned(j)?effective(j,'intel'):previousIntel()};
const current=j=>{for(const f of state.fleets){if(f.commander===j)return '제'+f.id+'함대 사령관';if(f.deputy===j)return '제'+f.id+'함대 부관'}const i=ownedPorts06(state.side).find(i=>state.cities[i].governor===j);return i!==undefined?name(i)+' 총독':strat04().officer===j?'정보 담당':'대기'};
const free=j=>owned(j)&&current(j)==='대기';
function vacancies(){
 const result=[];for(const f of state.fleets){if(f.commander==null)result.push({key:'commander:'+f.id,role:'commander',id:f.id,attr:'command',label:'제'+f.id+'함대 사령관'});if(f.deputy==null)result.push({key:'deputy:'+f.id,role:'deputy',id:f.id,attr:'intel',label:'제'+f.id+'함대 부관'})}
 for(const i of ownedPorts06(state.side))if(state.cities[i].governor==null)result.push({key:'governor:'+i,role:'governor',id:i,attr:'politics',label:name(i)+' 총독'});
 if(!officer04())result.push({key:'intel:0',role:'intel',id:0,attr:'intel',label:'정보 담당'});
 return result;
}
function assign(j,key){if(!state||battle||ended()||!free(j))return false;const v=vacancies().find(x=>x.key===key);if(!v)return false;if(v.role==='intel')strat04().officer=j;else if(v.role==='governor')state.cities[v.id].governor=j;else state.fleets.find(f=>f.id===v.id)[v.role]=j;log(state.logs,PEOPLE[j].name+' · '+v.label+' 임명');render();persist();return true}
const ranks=['장교','함장','준장','제독'];
function training(j){if(!owned(j)||ended()||battle||state.gold<reserve()+30||!academy07(j))return false;log(state.logs,PEOPLE[j].name+' · 참모과정 시작 (2턴)');render();persist();return true}
function promote(j){const d=state.personData[j];if(!owned(j)||ended()||battle||d.rank>=3||d.xp<((d.rank||0)+1)*80||state.gold<reserve()+30)return false;state.gold-=30;d.rank=(d.rank||0)+1;d.loyalty=Math.min(100,d.loyalty+8);log(state.logs,PEOPLE[j].name+' · '+ranks[d.rank]+' 승진');render();persist();return true}
const css=document.createElement('style');css.textContent=`
#sd32Personnel{border:1px solid #657d79;padding:8px;margin:6px 0;background:#193442}#sd32Personnel h3{margin:0 0 5px;color:var(--gold)}#sd32Personnel .row{gap:5px}.sd32Career{padding:7px;margin-top:6px;border-top:1px solid var(--line);font-size:12px}.sd32Career .row{gap:4px}.sd32Career select{min-width:0;max-width:100%;width:100%}.sd32Career button{min-height:38px;white-space:normal}.sd32Career .sd28Icon{width:26px;height:16px}.sd32Xp{height:6px;margin:4px 0;background:#3f555c}.sd32Xp i{display:block;height:100%;background:#d3b77d}.sd32Best{color:#b7d9c6}
`;document.head.append(css);
function enhance(){
 if(!state||building9||home09||battle||section8!=='people')return;
 const host=$('peopleView');host.querySelector('#sd32Personnel')?.remove();const vs=vacancies(),idle=state.people.filter(free),acad=ops07().academy;
 const summary=document.createElement('section');summary.id='sd32Personnel';summary.innerHTML='<h3>인사·교육 본부</h3><div class="row"><span class="tag">영입 '+state.people.filter(owned).length+'명</span><span class="tag">대기 '+idle.length+'명</span><span class="tag">공석 '+vs.length+'곳</span></div><p class="muted">'+(acad?html8(PEOPLE[acad.j].name)+' 교육 중 · '+Math.max(0,acad.ready-state.turn)+'턴 남음':'참모과정 30금 · 2턴 뒤 경험 +120')+' · 최소 자금 '+money(reserve())+'금 보호</p>';host.prepend(summary);
 const recommendations=document.createElement('details');recommendations.id='sd58Recommendations';const heading=document.createElement('summary');heading.textContent='보직별 추천 인재 · 실효 능력';recommendations.append(heading);
 const note=document.createElement('p');note.className='muted';note.textContent='경험 80당 +1 (최대 5), 계급당 +2, 충성도 75 기준 5점당 ±1을 적용합니다. 실효 정치력은 총독 세입과 민생 명령, 실효 정보력은 기존 정보 작전에 반영됩니다. 다른 능력의 실효값은 인사 참고용입니다.';recommendations.append(note);
 for(const role of ['commander','deputy','governor','intel']){
  const v=vs.find(x=>x.role===role&&(role!=='governor'||x.id===HOMES[state.side]))||vs.find(x=>x.role===role);if(!v)continue;
  const j=idle.slice().sort((a,b)=>effective(b,v.attr)-effective(a,v.attr)||state.personData[b].loyalty-state.personData[a].loyalty||a-b)[0];if(j===undefined)continue;
  const btn=document.createElement('button');btn.type='button';btn.dataset.sd58Assign=v.key;btn.style.cssText='display:block;width:100%;min-height:44px;text-align:left;white-space:normal;margin:4px 0';btn.textContent=v.label+' · '+PEOPLE[j].name+' · 실효 '+effective(j,v.attr)+' / 기본 '+PEOPLE[j][v.attr];btn.disabled=ended();btn.onclick=()=>{if(confirm(btn.textContent+' · 임명하시겠습니까?'))assign(j,v.key)};recommendations.append(btn)
 }
 summary.append(recommendations);
 for(const card of host.querySelectorAll('.person-card')){
  const btn=card.querySelector('[data-bonus]');if(!btn)continue;const j=Number(btn.dataset.bonus);if(!owned(j))continue;card.querySelector('.sd32Career')?.remove();
  const p=PEOPLE[j],d=state.personData[j],rank=d.rank||0,next=(rank+1)*80,top=[['command','사령관'],['intel','정보·부관'],['politics','총독'],['logistics','군수'],['gunnery','포술'],['aviation','항공'],['submarine','잠수전']].sort((a,b)=>p[b[0]]-p[a[0]])[0];
  const c=document.createElement('div');c.className='sd32Career';c.dataset.officer=j;c.innerHTML='<b>'+html8(current(j))+' · '+ranks[rank]+'</b><div class="sd32Best">강점 '+top[1]+' '+p[top[0]]+' · 충성 '+d.loyalty+' · 경험 '+d.xp+'</div><div class="sd32Xp"><i style="width:'+Math.min(100,rank>=3?100:d.xp/next*100)+'%"></i></div><small>'+(rank>=3?'최고 계급':next+' XP에서 다음 승진 · 준장 이상 첫 전투 턴 AP +1')+'</small>';
  const ability=document.createElement('small');ability.style.display='block';ability.className='sd58Ability';ability.textContent='실효 정치 '+effective(j,'politics')+' / '+p.politics+' · 실효 정보 '+effective(j,'intel')+' / '+p.intel+' · 실효 통솔 참고 '+effective(j,'command');c.append(ability);
  const row=document.createElement('div');row.className='row';
  if(free(j)&&vs.length){const select=document.createElement('select');select.setAttribute('aria-label','임명 보직');for(const v of vs.slice().sort((a,b)=>effective(j,b.attr)-effective(j,a.attr)))select.add(new Option(v.label+' · 실효 능력 '+effective(j,v.attr),v.key));const apply=document.createElement('button');apply.type='button';apply.dataset.sd32Assign=String(j);apply.textContent='임명';apply.disabled=ended();apply.onclick=()=>assign(j,select.value);c.append(select);row.append(apply)}
  const train=document.createElement('button');train.type='button';train.dataset.sd32Train=String(j);train.textContent=acad?.j===j?'교육 진행 중':'참모과정 30금';train.disabled=ended()||!!acad||state.gold<reserve()+30;train.onclick=()=>training(j);
  const pro=document.createElement('button');pro.type='button';pro.dataset.sd32Promote=String(j);pro.textContent='승진 30금';pro.disabled=ended()||rank>=3||d.xp<next||state.gold<reserve()+30;pro.onclick=()=>promote(j);row.append(train,pro);c.append(row);card.append(c);
  const old=card.querySelector('[data-promote6]');if(old)old.hidden=true;
 }
}
const person=renderPersonnel;renderPersonnel=function(){person();enhance()};
const hq=renderHQ;renderHQ=function(){hq();enhance()};
const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);enhance();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9033'};updateHome09();
})();
