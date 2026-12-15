/* v0.9063: long-term civic decisions, officer merit and reciprocal diplomatic offers. Fictional campaign rules. */
(()=>{
function civicPick(rows,food){
 const valid=rows.filter(r=>r.owned&&!r.used);
 const ordered=(a,b)=>b.priority-a.priority||a.i-b.i;
 const repairs=valid.filter(r=>r.damage>=25).map(r=>({...r,kind:'repair',priority:r.damage+(r.home?15:0)})).sort(ordered);
 if(repairs.length)return repairs[0];
 const relief=valid.filter(r=>r.morale<65||r.order<60).map(r=>({...r,kind:'relief',priority:100-r.morale+100-r.order+(r.home?15:0)+(food<40?10:0)})).sort(ordered);
 if(relief.length)return relief[0];
 return valid.filter(r=>r.commerce<r.cap&&r.damage<25&&r.order>=60).map(r=>({...r,kind:'commerce',priority:(r.home?15:0)+(r.trade?5:0)-r.commerce})).sort(ordered)[0]??null
}
function meritTier(wins,level){return level===0&&wins>=2?{tier:1,cost:25,xp:20,loyalty:8}:level===1&&wins>=5?{tier:2,cost:45,xp:40,loyalty:12}:null}
function offerPick(rows){
 return rows.filter(x=>x.active&&x.affordable&&!x.embargo&&(x.kind==='trade'?['ally','peace'].includes(x.relation)&&!x.treaty&&x.affinity>=10:x.kind==='access'?x.relation==='peace'&&x.affinity>=20:x.kind==='extend'&&!x.locked&&x.relation==='truce'&&x.remaining>=1&&x.remaining<=3&&x.affinity>=-12))
 .sort((a,b)=>Number(b.kind==='extend')-Number(a.kind==='extend')||Number(a.kind==='access')-Number(b.kind==='access')||b.affinity-a.affinity||b.priority-a.priority||a.k.localeCompare(b.k))[0]??null
}
const ready=()=>!!state&&!home09&&!building9&&!battle&&!ended();
const reserve=()=>Math.max(0,prefs01().reserve);
const civicKinds={repair:{label:'항구 복구 지원',gold:40,resource:'parts',qty:8},relief:{label:'지역 민생 지원',gold:30,resource:'food',qty:8},commerce:{label:'지역 상업 진흥',gold:50,resource:'steel',qty:6}};
function civicRows(){const d=eco06();return ownedPorts06(state.side).map(i=>{const c=state.cities[i],x=d.cities[i];return {i,owned:true,used:x.work===state.turn||c.developed===state.turn,damage:x.damage,morale:x.morale,order:x.order,commerce:c.commerce,cap:Math.min(5,profiles05[i].cap.commerce),home:i===HOMES[state.side],trade:specialty06(i)==='trade'}})}
function civicReview(){
 if(!state||state.turn<12||state.turn%6!==0||state.civic73?.turn===state.turn)return false;
 const p=civicPick(civicRows(),eco06().res.food);if(!p)return false;
 state.civic73={turn:state.turn,expires:state.turn+3,i:p.i,kind:p.kind,status:'pending'};
 log(state.logs,'국가 운영 현안 · '+name(p.i)+' '+civicKinds[p.kind].label);return true
}
function civicPlan(){
 const r=state?.civic73;if(!r||r.status!=='pending'||state.turn>=r.expires)return null;
 const k=civicKinds[r.kind],row=civicRows().find(x=>x.i===r.i),stock=eco06().res[k.resource];
 const condition=row&&(r.kind==='repair'?row.damage>=15:r.kind==='relief'?row.morale<85||row.order<85:row.commerce<row.cap&&row.damage<25&&row.order>=60);
 const reason=!ready()?'현재 명령 불가':!row?'자국 항구 상실':row.used?'이번 턴 항구 작업 완료':!condition?'지원 필요 조건 변경':state.gold-k.gold<reserve()?'예비자금 부족':stock<k.qty?'물자 부족':'';
 return {...r,...k,ok:!reason,reason}
}
function resolveCivic(accept){
 const p=civicPlan();if(!p||!ready()||accept&&!p.ok)return false;
 const r=state.civic73;
 if(accept){const d=eco06(),x=d.cities[p.i],c=state.cities[p.i];state.gold-=p.gold;d.res[p.resource]-=p.qty;
  if(p.kind==='repair')x.damage=Math.max(0,x.damage-20);
  if(p.kind==='relief'){x.morale=Math.min(100,x.morale+12);x.order=Math.min(100,x.order+6);window.sd61RecordCivil?.(p.i)}
  if(p.kind==='commerce'){c.commerce++;c.developed=state.turn}
  x.work=state.turn;r.status='accepted';
 }else r.status='declined';
 log(state.logs,'국가 운영 현안 · '+name(p.i)+' · '+(accept?'지원 결정':'보류'));event07('국가 운영',name(p.i)+' · '+(accept?p.label:'지원 보류'));render();persist();return true
}
const careerData=j=>state?.career73?.[j]||{focus:null,merit:0};
const officerOK=j=>ready()&&Number.isInteger(j)&&state.people.includes(j)&&PEOPLE[j]?.side===state.side&&allowedPerson(j);
function careerPlan(j){
 if(!officerOK(j))return null;
 const d=state.personData[j],old=careerData(j),wins=state.ops07?.officerStats?.[j]?.wins||0,merit=meritTier(wins,old.merit);
 return {j,focus:old.focus,merit:old.merit,wins,xp:d.xp,loyalty:d.loyalty,canFocus:!old.focus&&d.xp>=80&&state.gold-30>=reserve(),award:merit?{...merit,ok:state.gold-merit.cost>=reserve()}:null}
}
function careerApply(j,kind){
 const p=careerPlan(j);if(!p)return false;
 if(kind==='award'&&!p.award?.ok||kind!=='award'&&(!['politics','intel'].includes(kind)||!p.canFocus))return false;
 const m=(state.career73??={})[j]??={focus:null,merit:0};const d=state.personData[j];
 if(kind==='award'){const q=p.award;state.gold-=q.cost;m.merit=q.tier;d.xp+=q.xp;d.loyalty=Math.min(100,d.loyalty+q.loyalty)}
 else {state.gold-=30;m.focus=kind}
 log(state.logs,'인사 · '+PEOPLE[j].name+' · '+(kind==='award'?'공적 표창 '+m.merit+'등급':kind==='politics'?'행정 전문화':'정보 전문화'));render();persist();return true
}
function offerRows(){
 const d=state.ops07||{},rows=[];
 for(const k of (state.activeNations9||nations).filter(k=>k!==state.side&&ownedPorts06(k).length)){
  const rel=relation(state.side,k),affinity=sd27Affinity(state.side,k),common={k,active:true,embargo:d.embargo?.includes(k)||false,relation:rel,affinity,priority:sd49Doctrine(k).trade,treaty:d.treaties?.some(t=>t.k===k)||false};
  rows.push({...common,kind:'trade',affordable:sd72AIEconomy.canSpend(k,20)});
  rows.push({...common,kind:'extend',locked:!!state.history33&&state.goal!=='world',remaining:(state.truce[pair(state.side,k)]||0)-state.turn,affordable:sd72AIEconomy.canSpend(k,35)});
 }return rows.concat(window.sdPortAccess?.offerCandidates()||[])
}
function offerReview(){
 if(!state||state.turn<6||state.turn%6!==0||state.offer73?.turn===state.turn)return false;
 const p=offerPick(offerRows());if(!p)return false;
 state.offer73={turn:state.turn,expires:state.turn+3,k:p.k,kind:p.kind,...(p.kind==='access'?{i:p.i}:{}),status:'pending'};
 log(state.logs,short03(p.k)+' · 외교 제안 도착');return true
}
function offerPlan(){
 const p=state?.offer73;if(!p||p.status!=='pending'||state.turn>=p.expires)return null;
 const row=offerRows().find(r=>r.k===p.k&&r.kind===p.kind&&(p.kind!=='access'||r.i===p.i)),ok=ready()&&!!row&&!!offerPick([row]);
 return {...p,price:p.kind==='access'?40:p.kind==='trade'?20:35,ok,reason:ok?'':'협정 조건 변경 · 수락 불가'}
}
function resolveOffer(accept){
 const p=offerPlan();if(!p||!ready()||accept&&!p.ok)return false;
 if(accept){
  if(p.kind==='access'){if(!window.sdPortAccess?.sign(p.i,true))return false}else{state.aiTreasury[p.k]-=p.price;state.gold+=p.price;if(p.kind==='trade')ops07().treaties.push({k:p.k,turn:state.turn});else state.truce[pair(state.side,p.k)]=state.turn+6;}
  state.offer73.status='accepted';
 }else state.offer73.status='declined';
 log(state.logs,short03(p.k)+' · 외교 제안 '+(accept?'수락':'거절'));event07('외교',short03(p.k)+' · '+(accept?'협정 수락':'제안 거절'));render();persist();return true
}
window.sd73Depth={civicPick,meritTier,offerPick,civicReview,civicPlan,resolveCivic,careerPlan,careerApply,offerReview,offerPlan,resolveOffer};
const v=validate02;validate02=function(d){
 const x=v(d),s=x.state,validRecord=(p,min)=>p&&Number.isInteger(p.turn)&&p.turn>=min&&p.turn%6===0&&p.turn<=s.turn&&p.expires===p.turn+3&&['pending','accepted','declined'].includes(p.status);
 const c=s.civic73;if(c!==undefined&&(!validRecord(c,12)||!Object.hasOwn(civicKinds,c.kind)||!Number.isInteger(c.i)||!s.cities[c.i]))throw Error('국가 현안 저장 오류');
 const o=s.offer73;if(o!==undefined&&(!validRecord(o,6)||!nations.includes(o.k)||o.k===s.side||(!['trade','extend','access'].includes(o.kind)||(o.kind==='access'&&(!Number.isInteger(o.i)||!s.cities[o.i])))))throw Error('외교 제안 저장 오류');
 const m=s.career73;if(m!==undefined&&(!m||typeof m!=='object'||Array.isArray(m)||Object.entries(m).some(([j,a])=>String(Number(j))!==j||!PEOPLE[j]||PEOPLE[j].side!==s.side||!a||![null,'politics','intel'].includes(a.focus)||![0,1,2].includes(a.merit))))throw Error('인물 경력 저장 오류');return x
};
const turn=endTurn;endTurn=function(){
 if(!ready())return turn();const old=state,from=state.turn,result=turn();
 if(state===old&&state.turn===from+1&&!ended()){
  const c=civicReview(),o=offerReview();if(c||o){paint();persist()}
 }return result
};
const css=document.createElement('style');css.textContent='.sd73Depth{padding:8px;margin:6px 0;border:1px solid #657d79;background:#193441}.sd73Depth summary{cursor:pointer;color:var(--gold);font-weight:bold;min-height:42px;display:flex;align-items:center}.sd73Depth:not([open])>:not(summary){display:none!important}.sd73Depth button,.sd73Depth select{min-height:44px;width:100%;white-space:normal;text-align:left;margin:4px 0}.sd73Depth p{font-size:12px;line-height:1.5;overflow-wrap:anywhere}';document.head.append(css);
let session=null,opened={},jSelected=null;
function box(id,host,title,force=false){
 host.querySelector('#'+id)?.remove();const b=document.createElement('details');b.id=id;b.className='sd73Depth';b.open=force||!!opened[id];b.ontoggle=()=>{if(b.isConnected)opened[id]=b.open};const h=document.createElement('summary');h.textContent=title;b.append(h);host.prepend(b);return b
}
function para(b,t){const p=document.createElement('p');p.textContent=t;b.append(p)}
function btn(b,id,t,ok,fn){const e=document.createElement('button');e.type='button';e.id=id;e.textContent=t;e.disabled=!ok;e.onclick=()=>{if(confirm(t+'?'))fn()};b.append(e)}
function civicView(){
 const host=$('sd29Report');if(!host)return;
 const p=civicPlan(),b=box('sd73Civic',host,'국가 운영 현안 · '+(p?name(p.i)+' / '+p.label:'중장기 검토'),!!p);
 para(b,'12턴 이후 6턴마다 실제 항구 피해·민심·치안·개발 여건을 검토합니다. 지원은 3턴 내 선택하며 강제 지출 또는 자동 불이익은 없습니다.');
 if(!p)return;
 const effect={repair:'시설 피해 최대 −20%p',relief:'민심 +12 · 치안 +6',commerce:'상업 +1'}[p.kind];
 para(b,'지원 비용 '+p.gold+'금 · '+RES06[p.resource]+' '+p.qty+'점 · '+effect+' · '+(p.expires-state.turn)+'턴 남음'+(p.reason?' · '+p.reason:''));
 btn(b,'sd73CivicAccept','지원 시행',p.ok,()=>resolveCivic(true));btn(b,'sd73CivicDecline','이번 현안 보류',ready(),()=>resolveCivic(false))
}
function careerView(){
 const host=$('peopleView'),list=state.people.filter(j=>allowedPerson(j)&&PEOPLE[j].side===state.side);if(!list.length)return;
 if(!list.includes(jSelected))jSelected=list[0];const p=careerPlan(jSelected),b=box('sd73Career',host,'인물 경력 · 공적과 전문화');
 para(b,'실제 지휘관 승전 2회·5회 달성 시 단계별 유료 표창. 경험 80 이상인 장교는 행정 또는 정보 전문화 1회 선택 가능(30금, 해당 실효 능력 +4, 최대 100). 기존 기본 특기는 변경하지 않습니다.');
 const sel=document.createElement('select');sel.id='sd73Officer';sel.setAttribute('aria-label','경력 확인 인물');for(const j of list)sel.add(new Option(PEOPLE[j].name+' · 경험 '+state.personData[j].xp,j));sel.value=String(jSelected);sel.onchange=()=>{jSelected=+sel.value;opened.sd73Career=true;careerView()};b.append(sel);if(!p)return;
 para(b,'지휘관 승전 '+p.wins+'회 · 표창 '+p.merit+'/2 · 경험 '+p.xp+' · 충성 '+p.loyalty+' · '+(p.focus==='politics'?'행정 전문':p.focus==='intel'?'정보 전문':'전문화 미선택'));
 for(const [k,t] of [['politics','행정 전문화 30금'],['intel','정보 전문화 30금']])btn(b,'sd73Focus'+k,t,p.canFocus,()=>careerApply(p.j,k));
 if(p.award)btn(b,'sd73Merit','공적 표창 '+p.award.tier+'등급 · '+p.award.cost+'금 · 경험 +'+p.award.xp+' / 충성 +'+p.award.loyalty,p.award.ok,()=>careerApply(p.j,'award'))
}
function offerView(){
 const host=$('dipView'),p=offerPlan(),b=box('sd73Offers',host,'상대국 외교 제안 · '+(p?short03(p.k):'대기'),!!p);
 para(b,'6턴마다 상대국이 우호도·기존 관계·재정 조건을 검토하여 무역 협정·휴전 갱신 또는 인접한 평화국 항구 기항권을 제안할 수 있습니다. 수락은 직접 결정하며 역사 진영 제한을 유지합니다. 상대국의 정확한 재정은 표시하지 않습니다.');
 if(!p)return;para(b,(p.kind==='access'?name(p.i)+' · 기항권 6턴 / 자국 부담 '+p.price+'금':(p.kind==='trade'?'무역 협정 체결':'휴전 6턴 갱신')+' · 상대국 부담 '+p.price+'금 수령')+' · '+(p.expires-state.turn)+'턴 남음'+(p.reason?' · '+p.reason:''));
 btn(b,'sd73OfferAccept','제안 수락',p.ok,()=>resolveOffer(true));btn(b,'sd73OfferDecline','제안 거절',ready(),()=>resolveOffer(false))
}
function paint(){
 if(!state||home09||building9||battle)return;
 if(session!==state){session=state;opened={};jSelected=null}
 if(section8==='map'){civicView();const old=$('sd73OfferNotice');old?.remove();const p=offerPlan();if(p){const n=document.createElement('button');n.id='sd73OfferNotice';n.type='button';n.textContent=short03(p.k)+' 외교 제안 · '+(p.expires-state.turn)+'턴 남음 · 외교 본부 열기';n.onclick=()=>sectionSwitch8('dip');$('sd73Civic')?.after(n)}}if(section8==='people')careerView();if(section8==='dip')offerView()
}
const hq=renderHQ;renderHQ=function(){hq();if(section8!=='map')paint()};const person=renderPersonnel;renderPersonnel=function(){person();if(section8==='people')paint()};const ren=render;render=function(){ren();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const x=ss(...a);paint();return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9063'};updateHome09();
})();
