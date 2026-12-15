/* v0.9060: personnel council, appointments, transfers and role exchanges. */
(()=>{
function proposal(slots,officer,target,eligible){
 const to=slots.find(s=>s.key===target),from=slots.filter(s=>s.j===officer);
 const fail=reason=>({ok:false,reason});
 if(!eligible.includes(officer))return fail('임명할 수 없는 인물');
 if(!to)return fail('보직 없음');
 if(from.length>1)return fail('중복 보직 · 기존 배정 확인 필요');
 const src=from[0]||null,other=to.j??null;
 if(src?.key===target)return fail('이미 해당 보직');
 if(to.locked||src?.locked)return fail('이번 턴 행동 완료 함대의 보직 변경 불가');
 if(other!==null&&(!eligible.includes(other)||slots.filter(s=>s.j===other).length!==1))return fail('기존 담당자 배정 확인 필요');
 return {ok:true,officer,target,source:src?.key??null,other,kind:other!==null?(src?'swap':'replace'):src?'transfer':'appoint'}
}
const reserve=()=>Math.max(0,prefs01().reserve);
const ready=()=>!!state&&!home09&&!building9&&!battle&&!ended();
const eligible=()=>state.people.filter(j=>allowedPerson(j)&&PEOPLE[j].side===state.side);
const roleLabel={commander:'사령관',deputy:'부관',governor:'총독'};
const roleAttr={commander:'command',deputy:'intel',governor:'politics'};
function roster(){
 const out=[];for(const f of state.fleets)for(const role of ['commander','deputy'])out.push({key:role+':'+f.id,role,id:f.id,j:f[role]??null,locked:f.used===state.turn,label:'제'+f.id+'함대 '+roleLabel[role]});
 for(const i of ownedPorts06(state.side))out.push({key:'governor:'+i,role:'governor',id:i,j:state.cities[i].governor??null,locked:false,label:name(i)+' 총독'});
 return out
}
const ability=(j,s)=>j==null?0:sd58Staff.effective(j,roleAttr[s.role]);
function plan(j,key){
 if(!ready())return {ok:false,reason:'현재 명령 불가'};
 const slots=roster(),p=proposal(slots,j,key,eligible());if(!p.ok)return p;
 const to=slots.find(s=>s.key===key),from=slots.find(s=>s.key===p.source);
 return {...p,to:to.label,from:from?.label??'대기',attr:roleLabel[to.role],before:ability(p.other,to),after:ability(j,to),sourceBefore:from?ability(j,from):null,sourceAfter:from?ability(p.other,from):null}
}
function put(s,j){if(s.role==='governor')state.cities[s.id].governor=j;else state.fleets.find(f=>f.id===s.id)[s.role]=j}
function apply(expected){
 if(!expected?.ok)return false;const p=plan(expected.officer,expected.target);
 if(!p.ok||JSON.stringify(p)!==JSON.stringify(expected))return false;
 const slots=roster(),to=slots.find(s=>s.key===p.target),from=slots.find(s=>s.key===p.source);
 if(from)put(from,p.other);put(to,p.officer);
 log(state.logs,'인사 · '+PEOPLE[p.officer].name+' → '+p.to+(p.other!==null?' / '+PEOPLE[p.other].name+' → '+p.from:''));
 render();persist();return true
}
function pay(j,kind){
 if(!ready()||!Number.isInteger(j)||PEOPLE[j]?.side!==state.side||!allowedPerson(j))return false;
 const d=state.personData[j],owned=state.people.includes(j),cost=kind==='recruit'?55:kind==='award'?20:Infinity;
 if(state.gold-cost<reserve()||kind==='recruit'&&owned||kind==='award'&&(!owned||d.loyalty>=100))return false;
 state.gold-=cost;if(kind==='recruit')state.people.push(j);else d.loyalty=Math.min(100,d.loyalty+10);
 log(state.logs,'인사 · '+PEOPLE[j].name+' '+(kind==='recruit'?'영입':'포상'));render();persist();return true
}
window.sd70Personnel={proposal,roster,plan,apply,pay};
const css=document.createElement('style');css.textContent='#sd70Council{padding:8px;margin:6px 0;border:1px solid #657d79;background:#193441}#sd70Council summary{cursor:pointer;color:var(--gold);font-weight:bold;min-height:42px;display:flex;align-items:center}#sd70Council:not([open])>:not(summary){display:none!important}#sd70Council select,#sd70Council button{width:100%;min-height:44px;margin:4px 0;white-space:normal;text-align:left}#sd70Council p{font-size:12px;line-height:1.5;overflow-wrap:anywhere}';document.head.append(css);
let session=null,open=false,selected=null,target=null;
function paint(){
 if(!state||home09||building9||battle||section8!=='people')return;const host=$('peopleView');host.querySelector('#sd70Council')?.remove();
 if(session!==state){session=state;open=false;selected=null;target=null}
 for(const b of host.querySelectorAll('[data-recruit],[data-bonus]')){
  const kind=b.dataset.recruit!==undefined?'recruit':'award',j=Number(b.dataset.recruit??b.dataset.bonus),cost=kind==='recruit'?55:20;
  b.disabled=b.disabled||!ready()||!allowedPerson(j)||state.gold-cost<reserve();b.onclick=()=>pay(j,kind);
  if(state.gold-cost<reserve())b.title='최소 예비자금 보호';
 }
 const list=eligible(),slots=roster(),box=document.createElement('details');box.id='sd70Council';box.open=open;box.ontoggle=()=>{if(box.isConnected)open=box.open};
 const heading=document.createElement('summary');heading.textContent='인사 회의 · 보직 '+slots.length+'곳 / 공석 '+slots.filter(s=>s.j==null).length;box.append(heading);
 const note=document.createElement('p');note.textContent='현재 담당자와 후보의 실효 능력을 비교하여 임명·전보·교환을 결정합니다. 이미 행동한 함대는 이번 턴 보직 변경 불가. 정보국 겸임은 유지합니다. 인사 이동 자체에는 비용이나 충성도 변화가 없습니다. 영입·포상은 예비자금을 보호합니다.';box.append(note);
 if(!list.length||!slots.length){const e=document.createElement('p');e.textContent='배정 가능한 인물 또는 보직 없음';box.append(e);host.prepend(box);return}
 if(!slots.some(s=>s.key===target))target=slots[0].key;
 if(!list.includes(selected))selected=list[0];
 const select=document.createElement('select');select.id='sd70Role';select.setAttribute('aria-label','변경 보직');
 for(const s of slots)select.add(new Option(s.label+' · '+(s.j==null?'공석':PEOPLE[s.j]?.name||'미확인')+(s.locked?' · 행동 완료':''),s.key));
 select.value=target;select.onchange=()=>{target=select.value;open=true;paint()};box.append(select);
 const s=slots.find(s=>s.key===target),off=document.createElement('select');off.id='sd70Officer';off.setAttribute('aria-label','후보 인물');
 for(const j of list.slice().sort((a,b)=>ability(b,s)-ability(a,s)||a-b)){const current=slots.find(x=>x.j===j);off.add(new Option(PEOPLE[j].name+' · 실효 '+ability(j,s)+' · '+(current?.label??'대기'),j))}
 off.value=String(selected);off.onchange=()=>{selected=+off.value;open=true;paint()};box.append(off);
 const p=plan(selected,target),desc=document.createElement('p');desc.id='sd70Preview';
 desc.textContent=p.ok?p.to+' · '+p.before+' → '+p.after+(p.source?' / '+p.from+' · '+p.sourceBefore+' → '+p.sourceAfter:'')+(p.other!==null?' · 기존 담당 '+PEOPLE[p.other].name+' → '+p.from:''):p.reason;box.append(desc);
 const button=document.createElement('button');button.id='sd70Apply';button.type='button';button.disabled=!p.ok;button.textContent=p.ok?({swap:'보직 교환',replace:'담당자 교체',transfer:'보직 전보',appoint:'공석 임명'}[p.kind])+' · '+PEOPLE[selected].name:'현재 실행 불가';
 button.onclick=()=>{if(confirm(button.textContent+'? '+desc.textContent)&&!apply(p))toast8('인사 조건 변경 · 다시 확인하세요')};box.append(button);host.prepend(box)
}
const person=renderPersonnel;renderPersonnel=function(){person();paint()};const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9060'};updateHome09();
})();
