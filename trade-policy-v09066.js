/* v0.9066: configurable trade reserve policy, actual per-contract settlement. */
(()=>{
const policies={"balanced":{"label":"균형 비축","target":{"steel":100,"food":100,"oil":100,"parts":100},"floor":{"steel":40,"food":40,"oil":40,"parts":40},"buffer":0},"stockpile":{"label":"장기 비축","target":{"steel":160,"food":160,"oil":180,"parts":160},"floor":{"steel":80,"food":80,"oil":100,"parts":80},"buffer":0},"liquidity":{"label":"재정 안정","target":{"steel":70,"food":90,"oil":90,"parts":70},"floor":{"steel":45,"food":60,"oil":60,"parts":45},"buffer":1}};
function limitQuantity(q,dir,resource,stock,cash,price,policy,reserve,upkeep){
 if(!Number.isInteger(q)||q<1||!['buy','sell'].includes(dir)||!Object.hasOwn(policy.target,resource)||![stock,cash,price,reserve,upkeep].every(Number.isFinite)||price<=0)return 0;
 const floor=Math.max(0,reserve)+Math.max(0,upkeep)*policy.buffer;
 return Math.max(0,Math.floor(Math.min(q,dir==='buy'?Math.min(policy.target[resource]-stock,(cash-floor)/price):stock-policy.floor[resource])));
}
const policy=()=>policies[state?.tradePolicy76]||policies.balanced;
function setPolicy(k){
 if(!state||home09||building9||battle||ended()||!Object.hasOwn(policies,k))return false;
 state.tradePolicy76=k;prefs01().tradeGuard11=true;log(state.logs,'교역 비축 정책 · '+policies[k].label);render();persist();drawEco06();return true
}
function settle(base){
 const d=eco06(),original=d.routes,p=policy(),reserve=Math.max(0,prefs01().reserve),upkeep=upkeep02();
 // Re-evaluate after actual settlement of each contract, including losses. No reservation for invalid or paused routes.
 // Existing route order and escort behavior are preserved.
 try{for(const r of original){
   if(r.paused39)continue;const status=routeStatus06(r);if(!status.path){r.last=status.text;continue}
   const price=price06(r.r,r.k),q=limitQuantity(r.qty,r.dir,r.r,d.res[r.r],state.gold,price,p,reserve,upkeep);
   if(q<=0){r.last='비축 보호 · 거래 보류';continue}
   const originalQty=r.qty;try{r.qty=q;d.routes=[r];base()}finally{r.qty=originalQty}
 }}finally{d.routes=original}
}
window.sd76Trade={policies,limitQuantity,setPolicy,settle,policy};
const v=validate02;validate02=function(d){const x=v(d),p=x.state.tradePolicy76;if(p!==undefined&&!Object.hasOwn(policies,p))throw Error('교역 비축 정책 저장 오류');return x};
const draw=drawEco06;drawEco06=function(){draw();if(!state||home09||building9||battle||ecoTab06!=='trade')return;
 const host=$('ecoPane06');if(!host)return;host.querySelector('#sd76TradePolicy')?.remove();
 const box=document.createElement('section');box.id='sd76TradePolicy';box.className='sd34Box';
 const title=document.createElement('h3');title.textContent='국가 비축 정책';box.append(title);
 const p=policy(),sel=document.createElement('select');sel.id='sd76Policy';sel.setAttribute('aria-label','국가 비축 정책');
 for(const [k,v] of Object.entries(policies))sel.add(new Option(v.label,k));sel.value=state.tradePolicy76||'balanced';sel.disabled=ended();sel.onchange=()=>setPolicy(sel.value);box.append(sel);
 const status=document.createElement('p');status.textContent=(prefs01().tradeGuard11?'비축 보호 활성':'비축 보호 비활성')+' · 수입 후 예비자금 '+(Math.max(0,prefs01().reserve)+upkeep02()*p.buffer)+'금 이상 유지'+(p.buffer?' (유지비 1턴 추가)':'')+' · 계약은 취소하지 않고 실제 이행량만 제한';box.append(status);
 for(const r of Object.keys(RES06)){const e=document.createElement('p');e.dataset.sd76Resource=r;e.textContent=RES06[r]+' · 현재 '+dAmount(r,eco06().res[r])+' / 수입 목표 '+dAmount(r,p.target[r])+' / 수출 후 하한 '+dAmount(r,p.floor[r]);box.append(e)}
 const note=document.createElement('small');note.textContent='이 정책은 교역 정산에만 적용합니다. 이후 생산·소비·건설에 따라 재고와 자금은 감소할 수 있습니다. 기존 저장은 균형 비축으로 해석합니다.';box.append(note);host.prepend(box)
};
function dAmount(r,n){return window.sd54Units?sd54Units.amount(r,n):n+'점'}
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9071'};updateHome09()
})();
