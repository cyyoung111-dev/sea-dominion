/* v0.9061: optional national research specialization; fictional game rules. */
(()=>{
const tracks={"industry":{"label":"산업·군수 연구","tech":["logistics","armor"],"tip":"장기 운영과 함대 유지 기반"},"aviation":{"label":"항공·탐지 연구","tech":["aircraft","radar"],"tip":"항공 전력과 탐지 기술"},"escort":{"label":"호송·탐지 연구","tech":["logistics","radar"],"tip":"보급 중심의 안정적 운영"},"maneuver":{"label":"기동·보급 연구","tech":["engine","logistics"],"tip":"연료 효율과 원거리 운영"},"defense":{"label":"연안 방위 연구","tech":["armor","radar"],"tip":"생존과 방위 기반"},"gunnery":{"label":"함대 전력 연구","tech":["fire","engine"],"tip":"기존 함대 기술 중심 성장"}};
const countries={"us":["industry","aviation"],"jp":["aviation","gunnery"],"uk":["escort","aviation"],"de":["maneuver","gunnery"],"it":["gunnery","maneuver"],"fr":["industry","defense"],"su":["industry","defense"],"nl":["escort","maneuver"],"au":["maneuver","escort"],"ca":["escort","industry"],"cn":["defense","industry"],"br":["escort","defense"],"pl":["defense","maneuver"],"no":["escort","defense"],"gr":["defense","gunnery"],"nz":["escort","maneuver"],"fi":["defense","maneuver"],"ro":["maneuver","defense"],"th":["maneuver","escort"],"se":["defense","industry"]};
Object.assign(countries,{"tr":["defense","escort"],"es":["defense","escort"],"pt":["defense","escort"],"ar":["defense","escort"],"za":["defense","escort"],"dk":["defense","escort"],"cl":["defense","escort"]});
function cost(base,focus,key){return Number.isFinite(base)&&base>=0?Math.ceil(base*(tracks[focus]?.tech.includes(key)?.8:1)):null}
function choices(side){return (countries[side]||[]).slice()}
function decision(side,focus,tech,completed,active,gold,reserve,base){
 const eligible=choices(side).includes(focus),price=cost(base,eligible?focus:null,tech);
 const reason=price===null?'연구 기술 없음':active?'다른 연구 진행 중':completed.includes(tech)?'이미 연구 완료':gold-price<reserve?'예비 자금 부족':'';
 return {price,ok:!reason,reason,discount:price!==null&&price<base}
}
const ready=()=>!!state&&!home09&&!building9&&!battle&&!ended();
const selected=()=>state?.researchFocus71??null;
function choose(k){
 if(!ready()||selected()!==null||state.research||!choices(state.side).includes(k)||tracks[k].tech.every(t=>state.tech.includes(t)))return false;
 state.researchFocus71=k;log(state.logs,'국가 연구 특화 · '+tracks[k].label+' 선택');render();persist();return true
}
function plan(k){
 if(!state||!Object.hasOwn(TECH,k))return null;
 const p=decision(state.side,selected(),k,state.tech,!!state.research,state.gold,Math.max(0,prefs01().reserve),TECH[k][1]);
 return {...p,k,base:TECH[k][1],ready:state.turn+2,ok:ready()&&p.ok,reason:ready()?p.reason:'현재 명령 불가'}
}
function start(k){
 const p=plan(k);if(!p?.ok)return false;
 state.gold-=p.price;state.research={k,ready:p.ready};log(state.logs,TECH[k][0]+' 연구 시작 · '+p.price+'금'+(p.discount?' · 국가 연구 특화':''));
 render();persist();return true
}
window.sd71Doctrine={choices,cost,decision,choose,plan,start,profile:k=>tracks[k]?{...tracks[k],tech:tracks[k].tech.slice()}:null};
const validate=validate02;validate02=function(d){
 const x=validate(d),s=x.state;
 if(s.researchFocus71!==undefined&&!choices(s.side).includes(s.researchFocus71))throw Error('국가 연구 특화 저장 오류');
 return x
};
const css=document.createElement('style');css.textContent='#sd71Research{padding:8px;margin:6px 0;border:1px solid #657d79;background:#193441}#sd71Research summary{cursor:pointer;min-height:42px;display:flex;align-items:center;color:var(--gold);font-weight:bold}#sd71Research:not([open])>:not(summary){display:none!important}#sd71Research button{width:100%;min-height:44px;white-space:normal;text-align:left;margin:4px 0}#sd71Research p{font-size:12px;line-height:1.5;overflow-wrap:anywhere}#sd71Setup{display:block;margin:5px 0;color:var(--muted);font-size:12px;line-height:1.5}';document.head.append(css);
function setup(){
 const host=$('countryPreview8');if(!host)return;host.querySelector('#sd71Setup')?.remove();
 const note=document.createElement('small');note.id='sd71Setup';note.textContent='국가별 연구 선택지 · '+choices($('startSide').value).map(k=>tracks[k].label).join(' / ')+' · 캠페인 중 한 가지를 선택하면 해당 기술 2종 연구비 20% 절감';host.append(note)
}
const preview=setupPreview8;setupPreview8=function(){preview();setup()};setup();
let session=null,expanded=false;
function paint(){
 if(!state||home09||building9||battle||section8!=='tech')return;
 const host=$('techView');host.querySelector('#sd71Research')?.remove();
 if(session!==state){session=state;expanded=false}
 const focus=selected(),box=document.createElement('details');box.id='sd71Research';box.open=expanded;box.ontoggle=()=>{if(box.isConnected)expanded=box.open};
 const title=document.createElement('summary');title.textContent='국가 연구 특화 · '+(focus?tracks[focus].label:'선택 가능');box.append(title);
 const desc=document.createElement('p');desc.textContent='국가별 두 가지 연구 방향 중 하나를 캠페인당 한 번 선택합니다. 선택 비용 없음 · 해당 일반 기술 2종의 연구비 20% 절감(올림) · 기간 2턴 유지 · 다른 연구도 가능. 완료 연구 환급 없음. 진행 중 연구에는 적용되지 않습니다. AI의 기존 규칙과 엔딩 조건은 그대로입니다.';box.append(desc);
 for(const k of choices(state.side)){
  const t=tracks[k],line=document.createElement('p');line.textContent=t.label+' · '+t.tip+' · '+t.tech.map(j=>TECH[j][0]+' '+TECH[j][1]+'→'+cost(TECH[j][1],k,j)+'금'+(state.tech.includes(j)?' (완료)':'')).join(' / ');box.append(line);
  if(!focus){const b=document.createElement('button');b.type='button';b.dataset.sd71Focus=k;b.textContent=t.label+' 선택 (변경 불가)';b.disabled=!ready()||!!state.research||t.tech.every(j=>state.tech.includes(j));b.onclick=()=>{if(confirm(b.textContent+'?'))choose(k)};box.append(b)}
 }
 for(const b of host.querySelectorAll('[data-tech]')){
  const p=plan(b.dataset.tech);if(!p)continue;
  b.disabled=!p.ok;
  if(!state.tech.includes(p.k)&&state.research?.k!==p.k)b.textContent=p.price+'금'+(p.discount?' · 특화 할인':'')+(p.reason?' · '+p.reason:'');
  b.onclick=()=>start(p.k)
 }
 host.prepend(box)
}
const hq=renderHQ;renderHQ=function(){hq();paint()};const ss=sectionSwitch8;sectionSwitch8=function(...a){const result=ss(...a);paint();return result};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9061'};updateHome09();
})();
