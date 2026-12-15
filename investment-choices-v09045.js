/* v0.9045: nationwide investment alternatives using existing city rules. */
(()=>{
const reserve=()=>Math.max(0,prefs01().reserve);
function plans(){
 if(!state||battle||ended())return [];
 const d=eco06(),g=state.national30,home=HOMES[state.side],out=[];
 const add=(i,k,cost,score,detail)=>{
  if(state.gold-cost<reserve())return;
  const shortfall=g?.gold>0&&state.gold-cost<g.gold;
  const homeCommerce=k==='commerce'&&i===home&&state.cities[i].commerce<(g?.commerce||0);
  out.push({i,k,cost,score:score+(homeCommerce?100:0)-(shortfall&&!homeCommerce?50:0),detail,shortfall});
 };
 for(const i of ownedPorts06(state.side)){
  const c=state.cities[i],x=d.cities[i],cap=profiles05[i].cap;
  const front=neighbors(i).some(j=>portOn9(j)&&state.cities[j].owner!=='neutral'&&relation(state.side,state.cities[j].owner)==='war');
  if(x.damage>0&&x.work!==state.turn)add(i,'repair',15,20+x.damage+(i===home?10:0),'시설 피해 '+x.damage+'% → '+Math.max(0,x.damage-15)+'%');
  if(x.damage>=40)continue;
  if(c.developed!==state.turn){
   if(c.commerce<Math.min(5,cap.commerce))add(i,'commerce',devCost(c,'commerce'),18+(i===home?3:0)-c.commerce,'상업 '+c.commerce+' → '+(c.commerce+1)+' · 기본세입 상승');
   if(c.industry<Math.min(5,cap.industry))add(i,'industry',devCost(c,'industry'),15+(specialty06(i)==='steel'||specialty06(i)==='parts'?5:0)+(c.industry<2?8:0),'공업 '+c.industry+' → '+(c.industry+1)+' · 자원 생산 기반');
   if(c.port<Math.min(5,cap.port))add(i,'port',devCost(c,'port'),12+(front?8:0)+(c.port<2?10:0),'군항 '+c.port+' → '+(c.port+1)+' · 건조·보급 시설');
  }
  if(x.fort<Math.min(3,cap.port-1)&&x.work!==state.turn&&d.res.parts>=8)add(i,'fort',35,10+(front?17:0)+(i===home?8:0),'방어시설 '+x.fort+' → '+(x.fort+1)+' · 부품 8');
 }
 return out.sort((a,b)=>b.score-a.score||a.cost-b.cost||a.i-b.i||a.k.localeCompare(b.k));
}
window.sd45Plans=plans;
const labels={repair:'시설 복구',commerce:'상업 개발',industry:'공업 개발',port:'군항 개발',fort:'방어 강화'};
function apply(i,k){
 const p=plans().find(x=>x.i===i&&x.k===k);if(!p)return false;
 const before=state.gold;
 if(k==='repair'){if(!repairCity06(i))return false;log(state.logs,name(i)+' 시설 복구')}
 else if(k==='fort'){if(!fortCity06(i))return false;log(state.logs,name(i)+' 방어시설 강화')}
 else develop(i,k);
 if(state.gold!==before-p.cost)return false;
 render();persist();drawEco06();return true;
}
window.sd45Apply=apply;
const css=document.createElement('style');css.textContent='#sd45Investment{border:1px solid #657d79;background:#193441;padding:6px 8px;margin:6px 0}#sd45Investment summary{cursor:pointer;min-height:42px;display:flex;align-items:center;color:var(--gold);font-weight:bold}#sd45Investment:not([open])>:not(summary){display:none!important}#sd45Investment button{white-space:normal;text-align:left;min-height:46px}#sd45Investment small{display:block}';document.head.append(css);
let previousState=null,expanded=false,filter='recommended';
function paint(){
 if(!state||building9||home09||battle||ended()||ecoTab06!=='cities')return;
 const pane=$('ecoPane06');if(!pane)return;
 if(previousState!==state){previousState=state;expanded=false;filter='recommended'}
 pane.querySelector('#sd45Investment')?.remove();
 const all=plans(),box=document.createElement('details');box.id='sd45Investment';box.open=expanded;box.ontoggle=()=>{if(box.isConnected)expanded=box.open};
 const summary=document.createElement('summary');summary.textContent='국가 투자 검토 · '+all.length+'건';box.append(summary);
 const note=document.createElement('p');note.className='muted';note.textContent='전국 항구의 기존 개발 명령을 비교합니다. 최소 자금 '+money(reserve())+'금 보호 · 엔딩 목표 자금 부족 예상은 별도 표시 · 선택한 사업만 실행';box.append(note);
 const select=document.createElement('select');select.id='sd45Filter';select.setAttribute('aria-label','투자 분야');select.add(new Option('분야별 우선 추천','recommended'));for(const [k,label] of Object.entries(labels))select.add(new Option(label+' ('+all.filter(o=>o.k===k).length+'건)',k));select.value=filter;select.onchange=()=>{filter=select.value;expanded=true;paint()};box.append(select);
 const grid=document.createElement('div');grid.className='sd34Grid';
 const shortlist=[];if(filter==='recommended'){for(const kind of Object.keys(labels)){const o=all.find(x=>x.k===kind);if(o)shortlist.push(o)}}else shortlist.push(...all.filter(o=>o.k===filter));
 for(const o of shortlist.sort((a,b)=>b.score-a.score)){
  const b=document.createElement('button');b.type='button';b.dataset.sd45Kind=o.k;b.dataset.sd45Port=o.i;
  const title=document.createElement('b');title.textContent=name(o.i)+' · '+labels[o.k];
  const desc=document.createElement('small');desc.textContent=o.cost+'금 · '+o.detail+(o.shortfall?' · 목표 자금 미달 예상':'');
  b.append(title,desc);b.onclick=()=>{if(confirm(title.textContent+' / '+desc.textContent+' · 실행하시겠습니까?'))apply(o.i,o.k)};grid.append(b)
 }
 if(!shortlist.length){const p=document.createElement('p');p.textContent='선택 분야에 이번 턴 예산·시설 조건을 충족하는 사업 없음';grid.append(p)}
 box.append(grid);pane.prepend(box);
}
const draw=drawEco06;drawEco06=function(){draw();paint()};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9045'};updateHome09();
})();
