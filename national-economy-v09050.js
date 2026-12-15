/* v0.9050: optional national economic specializations. Fictional game balance, not historical statistics. */
(()=>{
const profiles={
 us:['산업 물류','industry','steel',.10],jp:['조선 군수','industry','parts',.20],uk:['호송 상업','trade','escort',.05],de:['중공업','industry','steel',.20],
 it:['지역 상업','trade','peace',.03],fr:['조선 재건','industry','parts',.15],su:['중공업','industry','steel',.15],nl:['중계 교역','trade','peace',.04],
 au:['농산물 공급','security','food',.15],ca:['호송 교역','trade','escort',.05],cn:['민생 재건','security','food',.15],br:['지역 교역','trade','peace',.03],
 pl:['지역 자립','security','food',.20],no:['호송 상업','trade','escort',.05],gr:['지역 자립','security','food',.20],nz:['식량 공급','security','food',.20],
 fi:['지역 자립','security','food',.20],ro:['정유 산업','industry','oil',.15],th:['식량 공급','security','food',.20],se:['중립 교역','trade','peace',.04]
};
Object.assign(profiles,{"tr":["해협 교역","trade","peace",0.04],"es":["연안 교역","trade","peace",0.04],"pt":["대서양 교역","trade","peace",0.04],"ar":["농산물 교역","security","food",0.15],"za":["호송 교역","trade","escort",0.05],"dk":["연안 방위","security","food",0.15],"cl":["태평양 교역","trade","peace",0.04]});
const profile=k=>{const a=profiles[k];return a?{label:a[0],policy:a[1],resource:a[2],rate:a[3]}:null};
function productionBonus(p,policy,base,site){
 if(!p||p.policy!==policy||p.policy==='trade'||!Number.isFinite(base)||base<4||site.damage>=40)return 0;
 const eligible=p.resource==='food'?site.specialty==='food'&&site.order>=70&&site.morale>=60:p.resource==='parts'?['parts','steel'].includes(site.specialty):site.specialty===p.resource;
 return eligible?Math.max(1,Math.floor(base*p.rate)):0
}
function adjustedRisk(p,policy,risk,escort,relation){
 if(!p||p.policy!=='trade'||policy!=='trade'||!Number.isFinite(risk))return risk;
 return p.resource==='escort'&&escort||p.resource==='peace'&&['peace','ally'].includes(relation)?Math.max(.01,risk-p.rate):risk
}
window.sd56Economy={profile,productionBonus,adjustedRisk};
const prod=production06;production06=function(i){
 const r=prod(i);if(!state||!mine(i))return r;const p=profile(state.side);if(!p||p.policy==='trade')return r;
 const d=eco06(),x=d.cities[i],k=p.resource;
 r[k]+=productionBonus(p,d.policy,r[k],{specialty:specialty06(i),damage:x.damage,order:x.order,morale:x.morale});
 return r
};
const route=routeStatus06;routeStatus06=function(r){
 const st=route(r);if(!st.path)return st;const p=profile(state.side),risk=adjustedRisk(p,eco06().policy,st.risk,st.escort,relation(state.side,r.k));if(risk===st.risk)return st;
 return {...st,risk,text:st.text.replace(/손실 위험 \d+%/,'손실 위험 '+Math.round(risk*100)+'%')+' · 국가 교역 특화'}
};
function paint(){
 if(!state||building9||home09||battle||!['trade','cities'].includes(ecoTab06))return;
 const host=$('ecoPane06'),p=profile(state.side);if(!host||!p)return;
 const d=eco06(),active=d.policy===p.policy,b=document.createElement('section');b.id='sd56Economy';b.className='sd34Box';
 const title=document.createElement('h3');title.textContent='국가 경제 특화 · '+p.label;b.append(title);
 const desc=document.createElement('p');
 const detail=p.policy==='trade'?(p.resource==='escort'?'호위가 준비된 교역':'평화·동맹국 교역')+' 손실 확률 최대 '+Math.round(p.rate*100)+'%p 감소':RES06[p.resource]+' 특화 항구 생산 보너스 '+Math.round(p.rate*100)+'% (기본 생산 4점 이상, 최소 1점'+(p.resource==='food'?', 치안 70·민심 60 이상':'')+')';
 desc.textContent=(active?'활성':'비활성')+' · '+POL06[p.policy]+' 정책 선택 시 '+detail+' · 기존 정책 효과에 추가';b.append(desc);
 const note=document.createElement('small');note.textContent='게임 내 특화 규칙입니다. 균형·다른 정책에서는 추가 효과 없음. 자원과 자금이 자동 지급되지 않습니다.';b.append(note);
 if(!active&&!ended()){const button=document.createElement('button');button.type='button';button.textContent=POL06[p.policy]+' 정책으로 변경';button.style.cssText='display:block;margin-top:6px;min-height:44px';button.onclick=()=>{if(battle||ended()||!confirm('국가 정책을 변경하시겠습니까? 기존 정책 효과를 대체합니다.'))return;eco06().policy=p.policy;render();persist();drawEco06()};b.append(button)}
 host.prepend(b)
}
const draw=drawEco06;drawEco06=function(){draw();paint()};
})();
