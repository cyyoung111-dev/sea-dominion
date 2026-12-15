/* v0.9058: fictional diplomatic settlement and armistice administration. */
(()=>{
function terms(kind,c){
 const remaining=Math.max(0,c.expires-c.turn),price=kind==='extend'?Math.max(30,Math.min(60,Math.ceil(45-c.affinity/4-c.skill/10))):Math.max(65,Math.min(150,Math.ceil(110-c.affinity/2-c.skill/5)));
 const reason=!['extend','peace'].includes(kind)?'명령 없음':c.blocked?'현재 실행 불가':c.locked?'역사 진영 유지':!c.active?'상대 국가 없음':c.relation!=='truce'||remaining<1?'유효한 휴전 없음':kind==='extend'&&remaining>3?'휴전 만료 3턴 이내에 연장 가능':kind==='peace'&&c.affinity< -12?'우호도 −12 이상 필요':c.gold-price<c.reserve?'예비 자금 부족':'';
 return {kind,price,remaining,affinity:c.affinity,skill:c.skill,ok:!reason,reason,next:kind==='extend'?c.turn+6:null}
}
function plan(k,kind){
 if(!state||!nations.includes(k)||k===state.side)return null;
 const skill=Math.max(0,...state.people.filter(j=>allowedPerson(j)).map(j=>PEOPLE[j].diplomacy||0));
 return {k,...terms(kind,{expires:state.truce[pair(state.side,k)]||0,turn:state.turn,affinity:sd27Affinity(state.side,k),skill,blocked:!!battle||ended(),locked:!!state.history33&&state.goal!=='world',active:nationOn9(k)&&ownedPorts06(k).length>0,relation:relation(state.side,k),gold:state.gold,reserve:Math.max(0,prefs01().reserve)})}
}
function apply(k,kind){
 const p=plan(k,kind);if(!p?.ok)return false;
 const key=pair(state.side,k);state.gold-=p.price;state.aiTreasury[k]=(state.aiTreasury[k]||0)+p.price;
 if(kind==='extend'){state.truce[key]=p.next;log(state.logs,short03(k)+' · 6턴 휴전 갱신 · '+p.price+'금')}
 else{state.diplomacy[key]='peace';delete state.truce[key];log(state.logs,short03(k)+' · 평화 협정 체결 · '+p.price+'금')}
 event07('외교',short03(k)+' · '+(kind==='extend'?'휴전 갱신':'평화 협정'));render();persist();return true
}
window.sd68Diplomacy={terms,plan,apply};
const css=document.createElement('style');css.textContent='#sd68Desk{padding:8px;margin:6px 0;border:1px solid #657d79;background:#193441}#sd68Desk summary{min-height:42px;cursor:pointer;color:var(--gold);font-weight:bold}#sd68Desk:not([open])>:not(summary){display:none!important}#sd68Desk p{line-height:1.5;font-size:12px;margin:4px 0}#sd68Desk article{border-top:1px solid #617675;padding:6px 0}#sd68Desk button{min-height:44px;width:100%;white-space:normal;text-align:left;margin:2px 0}';document.head.append(css);
let expanded=false,session=null;
function paint(){
 if(!state||building9||home09||battle||section8!=='dip')return;const host=$('dipView');host.querySelector('#sd68Desk')?.remove();
 const peers=(state.activeNations9||nations).filter(k=>k!==state.side&&relation(state.side,k)==='truce'&&ownedPorts06(k).length).sort((a,b)=>(state.truce[pair(state.side,a)]||0)-(state.truce[pair(state.side,b)]||0));
 if(session!==state){session=state;expanded=false}
 const box=document.createElement('details');box.id='sd68Desk';box.open=expanded||peers.some(k=>plan(k,'extend').remaining<=2);box.ontoggle=()=>{expanded=box.open};
 const title=document.createElement('summary');title.textContent='외교 협상 본부 · 휴전 '+peers.length+'개국';box.append(title);
 const note=document.createElement('p');note.textContent='휴전은 만료되면 기존 규칙에 따라 교전으로 돌아갑니다. 만료 3턴 이내에는 비용을 지불해 6턴으로 갱신하거나, 우호도 −12 이상이면 평화 협정을 체결할 수 있습니다. 협정은 플레이어가 결정하며 역사 진영 제한을 유지합니다.';box.append(note);
 for(const k of peers){const a=plan(k,'extend'),b=plan(k,'peace'),row=document.createElement('article');row.dataset.sd68Nation=k;const h=document.createElement('b');h.textContent=short03(k)+' · 휴전 '+a.remaining+'턴 남음';row.append(h);const d=document.createElement('p');d.textContent='우호도 '+a.affinity+' · 최고 외교력 '+a.skill+' · 예비자금 '+money(Math.max(0,prefs01().reserve))+'금';row.append(d);
 for(const p of [a,b]){const btn=document.createElement('button');btn.type='button';btn.dataset.sd68Action=p.kind;btn.disabled=!p.ok;btn.textContent=(p.kind==='extend'?'휴전 6턴 갱신':'평화 협정 체결')+' · '+p.price+'금'+(p.reason?' · '+p.reason:'');btn.onclick=()=>{if(confirm(btn.textContent+'?'))apply(k,p.kind)};row.append(btn)}box.append(row)}
 if(!peers.length){const n=document.createElement('p');n.textContent='현재 유효한 휴전 상대 없음. 교전 상대와 기존 휴전 명령을 먼저 사용하세요.';box.append(n)}
 host.prepend(box)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const r=ss(...a);paint();return r};
const ren=render;render=function(){ren();if(!building9&&!home09&&!battle&&state&&section8==='dip')paint()};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9058'};updateHome09();
})();
