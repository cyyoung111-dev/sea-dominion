/* v0.9035: abstract arcade opening choices and pixel combat feedback. No real-world combat guidance. */
(()=>{
const styles={balanced:{name:'균형',desc:'기존 행동력·탐지 유지'},scan:{name:'탐색 우선',desc:'첫 라운드 행동력 −1 / 탐지 +2'},rush:{name:'공격 우선',desc:'첫 라운드 행동력 +1 / 탐지 −2'},guard:{name:'방어 우선',desc:'첫 라운드 행동력 −1 / 첫 아군 피해 1회 −1'}};
const ap=apMax;apMax=function(){const n=ap(),q=battle?.posture35;if(!q||battle.round!==1||battle.deploy01)return n;return Math.max(1,n+(q.kind==='rush'?1:q.kind==='scan'||q.kind==='guard'?-1:0))};
function choice(k){const b=battle;if(!b?.deploy01||b.done||!styles[k]||k==='rush'&&b.sonar<2)return; b.posture35={kind:k,guardUsed:false};renderBattle();persist()}
const deploy=endDeploy01;endDeploy01=function(){const b=battle;if(!b?.deploy01)return deploy();const kind=b.posture35?.kind||'balanced';b.posture35={kind,guardUsed:false};deploy();if(battle!==b||b.deploy01||b.done)return;b.ap=apMax();if(kind==='scan')b.sonar+=2;if(kind==='rush')b.sonar=Math.max(0,b.sonar-2);log(b.logs,'전투 방침 · '+styles[kind].name);renderBattle();persist()};
let effects=[],effectBattle=null;
const dmg=damage;damage=function(f,i,d){const b=battle;if(b&&effectBattle!==b){effects=[];effectBattle=b}const q=b?.posture35;const guard=!!b&&!b.deploy01&&b.round===1&&q?.kind==='guard'&&!q.guardUsed&&f===b.own&&d>0&&f.cells[i]&&f.ships[f.cells[i][0]]?.hp[f.cells[i][1]]>0;const z=dmg(f,i,guard?Math.max(0,d-1):d);if(z&&guard){q.guardUsed=true;log(b.logs,'방어 방침 · 첫 피해 1 감소')}if(z&&b){effects.push({side:f===b.own?'own':'enemy',i,kind:z.damage>0?'hit':'miss'});if(effects.length>40)effects.shift()}return z};
const css=document.createElement('style');css.textContent=`
#sd35Posture{margin:5px 0;padding:7px;border:1px solid #667d79;background:#193441}#sd35Posture[hidden]{display:none!important}#sd35Posture h3{margin:0 0 4px;color:var(--gold)}#sd35Choices{display:grid;grid-template-columns:repeat(auto-fit,minmax(125px,1fr));gap:4px}#sd35Choices button{min-height:44px;text-align:left;white-space:normal}#sd35Choices small{display:block;line-height:1.3}#sd35Choices [aria-pressed="true"]{border:2px solid #d6b77e;background:#37554f}#sd35Report{font-size:12px;line-height:1.4}.sd35Flash{position:relative}.sd35Flash:after{content:'';position:absolute;inset:18%;pointer-events:none;background:#e7bf75;clip-path:polygon(0 35%,25% 35%,25% 0,75% 0,75% 35%,100% 35%,100% 65%,75% 65%,75% 100%,25% 100%,25% 65%,0 65%);animation:sd35Burst .32s steps(4,end) forwards}.sd35Splash:after{background:#95cbd1;animation:sd35Burst .25s steps(3,end) forwards}@keyframes sd35Burst{0%{transform:scale(.4);opacity:1}45%{transform:scale(1.2);opacity:.9}100%{transform:scale(1.6);opacity:0}}body.sd10Fast .sd35Flash:after{display:none}@media(prefers-reduced-motion:reduce){.sd35Flash:after{display:none}}
`;document.head.append(css);
const panel=document.createElement('section');panel.id='sd35Posture';panel.hidden=true;panel.innerHTML='<h3>전투 방침</h3><div id="sd35Choices"></div><p id="sd35Report"></p>';$('battleControls01').after(panel);
function draw(){const b=battle;panel.hidden=!b||b.done;if(!b||b.done)return;const kind=b.posture35?.kind||'balanced',q=styles[kind];const choices=$('sd35Choices');choices.replaceChildren();if(b.deploy01)for(const [k,x] of Object.entries(styles)){const e=document.createElement('button');e.type='button';e.dataset.sd35=k;e.setAttribute('aria-pressed',String(k===kind));e.disabled=k==='rush'&&b.sonar<2;e.innerHTML=window.sd28Icon(k==='scan'?'intel':k==='guard'?'ops':'fleet')+'<b>'+x.name+'</b><small>'+x.desc+'</small>';e.onclick=()=>choice(k);choices.append(e)}
 $('sd35Report').textContent=b.deploy01?'선택: '+q.name+' · '+q.desc+' · 배치 완료 시 확정':q.name+' · '+(b.round===1?q.desc+(kind==='guard'&&b.posture35.guardUsed?' · 방어 효과 사용':''):'첫 라운드 효과 종료');
 if(effectBattle===b&&effects.length){for(const x of effects.splice(0)){const e=$(x.side+'Grid').querySelectorAll('button.cell')[x.i];if(e){e.classList.add('sd35Flash');if(x.kind==='miss')e.classList.add('sd35Splash')}}}
}

// A compact game-status ledger; enemy hidden positions are never consulted.
function fleetStatus(ships){
 const sums=ships.reduce((a,s)=>{a.hp+=s.hp;a.max+=s.max;if(s.hp>0){a.alive++;a.ammo+=s.ammo;a.special+=s.special}else a.lost++;return a},{hp:0,max:0,alive:0,lost:0,ammo:0,special:0});
 return {...sums,readiness:sums.max?Math.round(100*sums.hp/sums.max):0}
}
window.sd60FleetStatus=fleetStatus;
const report=document.createElement('details');report.id='sd60BattleReport';report.hidden=true;report.innerHTML='<summary></summary><div id="sd60BattleMetrics"></div><div id="sd60ShipLedger"></div><p class="muted">아군 상태와 이미 화면에 표시된 게임 정보만 사용합니다. 자동 명령이나 숨은 적군 정보는 제공하지 않습니다.</p>';panel.after(report);
const reportCss=document.createElement('style');reportCss.textContent='#sd60BattleReport{margin:5px 0;padding:7px;border:1px solid #667d79;background:#193441}#sd60BattleReport[hidden]{display:none!important}#sd60BattleReport summary{color:var(--gold);font-weight:bold;min-height:40px;display:flex;align-items:center;cursor:pointer}#sd60BattleMetrics{display:grid;grid-template-columns:repeat(auto-fit,minmax(105px,1fr));gap:4px;margin:5px 0}#sd60BattleMetrics div,#sd60ShipLedger button{background:#274650;padding:5px;text-align:left;min-width:0}#sd60BattleMetrics b,#sd60BattleMetrics small,#sd60ShipLedger b,#sd60ShipLedger small{display:block;overflow-wrap:anywhere}#sd60ShipLedger{display:grid;gap:4px;grid-template-columns:repeat(auto-fit,minmax(125px,1fr))}#sd60ShipLedger button{min-height:44px;white-space:normal}#sd60ShipLedger [aria-pressed="true"]{border-color:#dfc68a}#sd60BattleReport:not([open])>:not(summary){display:none!important}';document.head.append(reportCss);
let ledgerBattle=null;
function drawLedger(){
 const b=battle;report.hidden=!b||b.done;if(report.hidden)return;
 if(ledgerBattle!==b){ledgerBattle=b;report.open=false}
 const ships=b.own.ships.map(s=>({id:s.id,label:SHIPS[s.k].name,hp:total(s.hp),max:shipMax(s),ammo:s.ammo||0,special:s.special||0})),t=fleetStatus(ships);
 report.querySelector('summary').textContent='전투 현황 · 아군 '+t.alive+'척 · 내구 '+t.readiness+'% · AP '+b.ap;
 const host=$('sd60BattleMetrics');host.replaceChildren();
 for(const [k,v] of [['전장',b.n+'×'+b.n],['라운드',b.round],['행동력',b.ap],['탐지',b.sonar],['일반 탄약',t.ammo],['특수 탄약',t.special],['섬·암초',b.terrain16?.length||0],['아군 방어 토큰',b.own.mines16?.length||0]]){
  const tile=document.createElement('div'),label=document.createElement('small'),val=document.createElement('b');label.textContent=k;val.textContent=v;tile.append(label,val);host.append(tile)
 }
 const ledger=$('sd60ShipLedger');ledger.replaceChildren();
 for(const s of ships){const btn=document.createElement('button');btn.type='button';btn.dataset.sd60Ship=s.id;btn.disabled=!s.hp||!!b.deploy01;btn.setAttribute('aria-pressed',String(b.selected===s.id));const title=document.createElement('b'),info=document.createElement('small');title.textContent=s.label;info.textContent='내구 '+s.hp+'/'+s.max+' · 탄 '+s.ammo+' · 특 '+s.special+(s.hp?'':' · 전투 불능');btn.append(title,info);btn.onclick=()=>{if(battle!==b||b.done||b.deploy01)return;const existing=$('shipOrders').querySelector('[data-order="'+s.id+'"]');if(existing&&!existing.disabled)existing.click()};ledger.append(btn)}
}
const rb=renderBattle;renderBattle=function(){rb();draw();drawLedger()};
const v=validate02;validate02=function(d){const x=v(d),q=x.battle?.posture35;if(q!==undefined&&(!q||!Object.hasOwn(styles,q.kind)||typeof q.guardUsed!=='boolean'))throw Error('전투 방침 저장 오류');return x};
const home=updateHome09;updateHome09=function(){home();const e=document.querySelector('.home-status09 b');if(e)e.textContent='개발 버전 v0.9035'};updateHome09();
})();
