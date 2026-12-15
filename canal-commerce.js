/* Strategic canal commerce: game abstraction, not historical route simulation. No new save fields. */
(()=>{
const canals={suez:{label:'수에즈 운하',controller:'uk',note:'이집트 영토 · 영국의 방위 역할을 통행권으로 추상화'},panama:{label:'파나마 운하',controller:'us',note:'미국 관할 운하지대'}};
function canalFor(a,b){
 const west=p=>[1,2,4].includes(p.region)&&p.lon>=-35&&p.lon<=50;
 const east=p=>p.region===3||(p.region===0&&p.lon>=95);
 const atl=p=>p.region===1&&p.lon< -35;
 const pac=p=>p.region===0&&(p.lon< -85||p.lon>=95);
 if((west(a)&&east(b))||(west(b)&&east(a)))return 'suez';
 if((atl(a)&&pac(b))||(atl(b)&&pac(a)))return 'panama';
 return null;
}
function passage(relation,embargo){return !embargo&&['ally','peace','truce'].includes(relation)}
function effectiveQuantity(q,open){return open?q:Math.max(1,Math.floor(q*.75))}
function access(id,actor=state?.side){const c=canals[id];if(!state||!c||!actor)return false;if(actor===c.controller)return true;
 const rel=nationOn9(c.controller)?relation(actor,c.controller):state.history33?(sd33Matrix(date04())[pair(actor,c.controller)]||'peace'):relation(actor,c.controller);
 return passage(rel,actor===state.side&&ops07().embargo.includes(c.controller));
}
function plan(a,b){if(!GEO[a]||!GEO[b])return null;const id=canalFor({region:theaterOf(a),lon:GEO[a][0]},{region:theaterOf(b),lon:GEO[b][0]});return id?{id,...canals[id],open:access(id)}:null}
// Gate the existing direct graph links representing canal crossings, not every inter-theater link.
const navalLinks=[{id:'suez',ports:['알렉산드리아','아덴'],nm:1650},{id:'panama',ports:['뉴욕','샌디에이고'],nm:4500}].map(x=>({...x,ids:x.ports.map(n=>CITIES.findIndex(c=>c[0]===n))}));
if(navalLinks.some(x=>x.ids.some(i=>i<0)||!EDGES.some(e=>x.ids.every(i=>e.includes(i)))))throw Error('운하 작전 항로 등록 오류');
function navalLink(a,b){return navalLinks.find(x=>a!==b&&x.ids.includes(a)&&x.ids.includes(b))||null}
function navalAllowed(a,b,actor){const link=navalLink(a,b);return !link||access(link.id,actor)}
window.sdCanal={canals,canalFor,passage,effectiveQuantity,access,plan,navalLinks,navalLink,navalAllowed};
const distanceBase=distance07;
distance07=function(a,b){return navalLink(a,b)?.nm??distanceBase(a,b)};
const launchBase=launchError;
launchError=function(i){const fleet=state&&active();if(fleet&&portOn9(i)&&rawNeighbors(fleet.city).includes(i)){const link=navalLink(fleet.city,i);if(link&&!navalAllowed(fleet.city,i,state.side))return canals[link.id].label+' 통행 제한 · 다른 항로 이용 필요'}return launchBase(i)};
const previousMap=renderMap;
renderMap=function(){previousMap();if(!state||battle||building9||home09)return;const f=active(),host=$('cityDetail');if(!f||!host)return;const link=navalLink(f.city,selectedCity);if(!link||!rawNeighbors(f.city).includes(selectedCity))return;
 host.querySelector('#sdCanalNaval')?.remove();const p=document.createElement('p');p.id='sdCanalNaval';p.className='muted';p.textContent=canals[link.id].label+' · '+(navalAllowed(f.city,selectedCity,state.side)?'통행 가능':'통행 제한')+' · 항로 '+link.nm.toLocaleString('ko-KR')+'해리 / 함대 항속 '+range07(f).toLocaleString('ko-KR')+'해리 · 기존 연료·보급·정비 조건 적용';host.prepend(p);
};
const baseStatus=routeStatus06;
routeStatus06=function(r){const status=baseStatus(r);if(!status.path)return status;const p=plan(r.a,r.b);if(!p)return status;
 const risk=clamp06(status.risk+(p.open?-.02:.12),.01,.65);
 return {...status,risk,canal:p,text:status.text.replace(/손실 위험 \d+%/,'손실 위험 '+Math.round(risk*100)+'%')+' · '+p.label+(p.open?' 통행 가능':' 제한 · 우회 / 최대 화물 75%')};
};
const baseTick=tradeTick06;
tradeTick06=function(){const routes=eco06().routes,changed=[];try{
 for(const r of routes){if(r.paused39)continue;const p=plan(r.a,r.b);if(!p||p.open||!routeStatus06(r).path)continue;changed.push([r,r.qty,r.last,p]);r.qty=effectiveQuantity(r.qty,false)}
 return baseTick();
 }finally{for(const [r,qty,last,p] of changed){r.qty=qty;if(r.last!==last)r.last+=' · '+p.label+' 우회 (계약 '+qty+' / 상한 '+effectiveQuantity(qty,false)+')'}}
};
const oldDraw=drawEco06;
drawEco06=function(){oldDraw();if(!state||home09||building9||battle||ecoTab06!=='trade')return;
 const host=$('ecoPane06');if(!host)return;host.querySelector('#sdCanalTrade')?.remove();
 const box=document.createElement('section');box.id='sdCanalTrade';box.className='sd34Box';const h=document.createElement('h3');h.textContent='전략 운하 · 통행권 및 교역';box.append(h);
 for(const [id,c] of Object.entries(canals)){const p=document.createElement('p');p.dataset.canal=id;p.textContent=c.label+' · '+(access(id)?'통행 가능':'통행 제한 · 우회')+' · '+c.note;box.append(p)}
 const note=document.createElement('p');note.textContent='해당 교역권의 계약은 통행 가능 시 손실 위험 2%p 감소, 제한 시 우회로 손실 위험 12%p 증가 및 최대 화물 75% (최소 1). 계약 수량은 유지되며 실제 정산만 제한합니다. 전쟁·금수 조치로 통행권이 바뀝니다. 함대는 운하 직통 연결에서 동일한 통행권을 적용하며, 제한 시 다른 항로로 이동해야 합니다. 항로 거리 및 통행권은 게임 추상화입니다.';box.append(note);host.prepend(box);
};
})();
