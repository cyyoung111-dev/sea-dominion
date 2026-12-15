/* v0.9056: optional arcade battle achievements and after-action evaluation. */
(()=>{
const goals={standard:{label:'기본 임무',desc:'기존 승리 조건 유지 · 추가 보상 없음'},preserve:{label:'함대 보존',desc:'승리 · 전함정 생존 · 시작 내구도 75% 이상 유지'},endurance:{label:'지속 운용',desc:'승리 · 시작 내구도 50% 이상 · 일반 탄약 잔량 25% 이상'}};
const metrics=b=>({ships:b.own.ships.length,alive:b.own.ships.filter(s=>total(s.hp)>0).length,hp:b.own.ships.reduce((n,s)=>n+total(s.hp),0),ammo:b.own.ships.filter(s=>total(s.hp)>0).reduce((n,s)=>n+(s.ammo||0),0)});
function assess(kind,initial,current,win){
 const hp=initial.hp?Math.min(100,Math.floor(current.hp*100/initial.hp)):0,ammo=initial.ammo?Math.min(100,Math.floor(current.ammo*100/initial.ammo)):0;
 const success=!!win&&(kind==='preserve'?current.alive===initial.ships&&hp>=75:kind==='endurance'?hp>=50&&initial.ammo>0&&ammo>=25:false);
 return {hp,ammo,alive:current.alive,ships:initial.ships,success,bonus:success?4:0}
}
window.sd66BattleAssessment=assess;
function initialize(b){if(!b.mission66)b.mission66={kind:'standard',initial:metrics(b),result:null};return b.mission66}
const deploy=endDeploy01;endDeploy01=function(){const b=battle;if(b?.deploy01&&!b.done)initialize(b);return deploy()};
function select(k){const b=battle;if(!b?.deploy01||b.done||!Object.hasOwn(goals,k))return;initialize(b).kind=k;renderBattle();persist()}
const end=finish;finish=function(win,retreat=false,enemyRetreat=false){
 const b=battle;if(!b||b.done)return end(win,retreat,enemyRetreat);
 const q=b.mission66,current=q?metrics(b):null;const r=end(win,retreat,enemyRetreat);
 if(q&&b.done&&!q.result){q.result=assess(q.kind,q.initial,current,!!b.win&&!retreat);
  if(q.result.bonus){for(const s of b.own.ships.filter(s=>total(s.hp)>0)){const c=crew07(s);c.xp=Math.min(100,c.xp+q.result.bonus)}event07('해전 평가',name(b.target)+' · '+goals[q.kind].label+' 달성 · 생존 승조원 경험 +4')}
  render();persist()
 }return r
};
const css=document.createElement('style');css.textContent='#sd66Mission{margin:6px 0;padding:8px;border:1px solid #657d79;background:#193441}#sd66Mission[hidden],#sd66Result[hidden]{display:none!important}#sd66Mission h3,#sd66Result h3{color:var(--gold);margin:0 0 5px}#sd66Choices{display:grid;grid-template-columns:repeat(auto-fit,minmax(135px,1fr));gap:4px}#sd66Choices button{min-height:48px;text-align:left;white-space:normal}#sd66Choices small{display:block}#sd66Choices [aria-pressed="true"]{border:2px solid #d6b77e}#sd66Mission p,#sd66Result p{font-size:12px;line-height:1.5;margin:5px 0}#sd66Result{margin:5px 0;padding:7px;border:1px solid #657d79;background:#193441}';document.head.append(css);
const panel=document.createElement('section');panel.id='sd66Mission';panel.hidden=true;panel.innerHTML='<h3>선택 전투 과제</h3><div id="sd66Choices"></div><p id="sd66Progress"></p>';$('sd35Posture').after(panel);
const result=document.createElement('section');result.id='sd66Result';result.hidden=true;$('resultText').after(result);
function draw(){
 const b=battle;panel.hidden=!b||b.done;result.hidden=!b?.done||!b.mission66?.result;
 if(!b)return;
 const q=b.mission66;
 if(b.done){if(result.hidden)return;const r=q.result;result.replaceChildren();const h=document.createElement('h3');h.textContent='해전 평가 · '+goals[q.kind].label;const p=document.createElement('p');p.textContent='생존 '+r.alive+'/'+r.ships+'척 · 시작 내구도 대비 '+r.hp+'% · 일반 탄약 잔량 '+r.ammo+'%';const t=document.createElement('p');t.textContent=q.kind==='standard'?'기본 임무 · 추가 보상 없음':r.success?'선택 과제 달성 · 생존 승조원 경험 +4 (최대 100)':'선택 과제 미달 · 기존 전투 결과 유지';result.append(h,p,t);return}
 const kind=q?.kind||'standard',host=$('sd66Choices');host.replaceChildren();
 if(b.deploy01)for(const [k,g] of Object.entries(goals)){const x=document.createElement('button');x.type='button';x.dataset.sd66=k;x.setAttribute('aria-pressed',String(k===kind));const h=document.createElement('b'),s=document.createElement('small');h.textContent=g.label;s.textContent=g.desc;x.append(h,s);x.onclick=()=>select(k);host.append(x)}
 const a=q?assess(kind,q.initial,metrics(b),false):null;
 $('sd66Progress').textContent=goals[kind].label+' · '+(b.deploy01?'배치 완료 시 확정 · 선택 과제 달성 시 생존 승조원 경험 +4':a?'생존 '+a.alive+'/'+a.ships+'척 · 내구 '+a.hp+'% · 탄약 '+a.ammo+'%':'기존 전투 · 추가 과제 없음')
}
const rb=renderBattle;renderBattle=function(){rb();draw()};
const valid=validate02;validate02=function(d){const x=valid(d),b=x.battle,q=b?.mission66;if(q===undefined)return x;
 const n=(v,min,max)=>Number.isInteger(v)&&v>=min&&v<=max;
 if(!q||!Object.hasOwn(goals,q.kind)||!q.initial||!n(q.initial.ships,1,7)||q.initial.ships!==b.own.ships.length||!n(q.initial.alive,0,q.initial.ships)||!n(q.initial.hp,1,10000)||!n(q.initial.ammo,0,10000))throw Error('선택 전투 과제 저장 오류');
 const r=q.result;if(r!==null&&(!r||!b.done||!n(r.hp,0,100)||!n(r.ammo,0,100)||r.ships!==q.initial.ships||!n(r.alive,0,r.ships)||typeof r.success!=='boolean'||r.bonus!==(r.success?4:0)))throw Error('해전 평가 저장 오류');return x
};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9056'};updateHome09();
})();
