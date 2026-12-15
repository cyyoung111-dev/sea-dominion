const { chromium } = require('playwright');
const assert = require('node:assert/strict');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname, '..');
const server = http.createServer((req,res)=>{
  const file = path.resolve(root, '.' + new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));
  if(!file.startsWith(root + path.sep)||!fs.existsSync(file)||!fs.statSync(file).isFile()){res.writeHead(404).end();return}
  res.setHeader('Content-Type',file.endsWith('.js')?'application/javascript; charset=utf-8':'text/html; charset=utf-8');
  fs.createReadStream(file).pipe(res);
});





(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});try{const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');await p.locator('#goal').selectOption('world');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#difficulty').selectOption('normal');await p.locator('#reset').click();
const report=await p.evaluate(()=>{const k='pl',i=HOMES[k],adj=neighbors(i);if(adj.length<2)throw Error('fixture requires two adjacent ports');const [a,b]=adj;state.cities[i].owner=k;state.cities[a].owner='de';state.cities[b].owner='su';state.diplomacy[pair(k,'de')]='war';state.diplomacy[pair(k,'su')]='war';const key=Object.keys(SHIPS).find(x=>SHIPS[x].side===k),ships=[{k:key,id:999001,hp:[1],ammo:2},{k:key,id:999002,hp:[1],ammo:2}];const before=JSON.stringify(ships),g=state.gold;
const one=sd40Force(k,i,a,ships.slice(0,1),4).length,two=sd40Force(k,i,a,ships,4).length,unchanged=JSON.stringify(ships)===before;
state.cities[i].owner='de';const recover=sd40Score(k,a,i),reserve=sd40CashReserve(k);return {one,two,unchanged,recover,reserve,goldSame:state.gold===g}});
assert.equal(report.one,0);assert.equal(report.two,1);assert.ok(report.unchanged&&report.goldSame);assert.ok(report.recover>=22);assert.equal(report.reserve,15);
const levels=await p.evaluate(()=>['easy','normal','hard','expert'].map(k=>({k,...sd41Policy(k)})));assert.deepEqual(levels.map(x=>x.battleAP),[2,3,4,4]);assert.deepEqual(levels.map(x=>x.actorCap),[3,6,6,7]);assert.ok(levels.every((x,i)=>!i||x.threshold<levels[i-1].threshold));assert.ok(levels.every((x,i)=>!i||x.reserveFactor<=levels[i-1].reserveFactor));
const decision=await p.evaluate(()=>{const old=state.difficulty,oldRandom=Math.random;try{const opts=[{score:1},{score:9},{score:5}];Math.random=()=>.99;return ['easy','normal','hard','expert'].map(k=>{state.difficulty=k;return sd41Pick(opts).score})}finally{state.difficulty=old;Math.random=oldRandom}});assert.deepEqual(decision,[1,9,9,9]);console.log('AI_DIFFICULTY_PASS '+JSON.stringify(levels));
const doctrine=await p.evaluate(()=>{const us=sd49Doctrine('us'),jp=sd49Doctrine('jp'),all=nations.map(k=>sd49Doctrine(k)),scale=['easy','normal','hard','expert'].map(k=>sd49Weights('jp',k).home);
const i=HOMES.jp,adj=neighbors(i);if(adj.length<2)throw Error('Japan fixture requires two adjacent ports');const [a,b]=adj;const old=[state.cities[i].owner,state.cities[a].owner,state.cities[b].owner],rel=state.diplomacy[pair('jp','us')];try{state.cities[i].owner='jp';state.cities[a].owner='us';state.cities[b].owner='us';state.diplomacy[pair('jp','us')]='war';const key=Object.keys(SHIPS).find(k=>SHIPS[k].side==='jp'),ships=[{k:key,id:999011,hp:[1],ammo:2},{k:key,id:999012,hp:[1],ammo:2}];return {us,jp,all,scale,one:sd40Force('jp',i,a,ships.slice(0,1),4).length,two:sd40Force('jp',i,a,ships,4).length}}finally{[i,a,b].forEach((x,j)=>state.cities[x].owner=old[j]);state.diplomacy[pair('jp','us')]=rel}});
assert.equal(doctrine.all.length,27);assert.ok(doctrine.all.every(x=>x.label!=='균형형'));assert.ok(doctrine.all.every(x=>x.label&&x.reserve>=0));assert.ok(doctrine.jp.home>doctrine.us.home&&doctrine.jp.region>doctrine.us.region);assert.ok(doctrine.scale.every((x,i)=>!i||x>doctrine.scale[i-1]));assert.equal(doctrine.one,0);assert.equal(doctrine.two,1);
console.log('AI_COUNTRY_PROFILES_PASS '+JSON.stringify({us:doctrine.us,jp:doctrine.jp,scale:doctrine.scale}));

await p.evaluate(()=>sectionSwitch8('dip'));assert.ok(await p.locator('.sd40Doctrine').count()>0);const preview=await p.evaluate(()=>{const ks=(state.activeNations9||nations).filter(k=>k!==state.side&&ownedPorts06(k).length);const k=ks.find(k=>relation(state.side,k)==='ally');if(!k)throw Error('missing allied nation fixture');const before=JSON.stringify(state),o=sd57DiplomaticPreview(k,'peace');return {unchanged:before===JSON.stringify(state),ports:ownedPorts06(k).length,delta:o.totalDelta,goalDelta:o.goalDelta,locked:o.locked,cost:o.price,invalid:sd57DiplomaticPreview(k,'ally')===null,nation:k}});assert.ok(preview.unchanged&&preview.invalid);assert.equal(preview.delta,-preview.ports);assert.equal(preview.goalDelta,0);assert.equal(preview.locked,false);assert.equal(preview.cost,0);assert.ok(await p.locator('[data-sd57-nation="'+preview.nation+'"][data-sd57-next="peace"]').isVisible());console.log('DIPLOMATIC_IMPACT_PREVIEW_PASS');
const setup=await p.evaluate(()=>{const k=(state.activeNations9||nations).find(k=>k!==state.side&&ownedPorts06(k).length&&relation(state.side,k)==='war');if(!k)throw Error('missing truce peer');const key=pair(state.side,k);state.gold=Math.max(state.gold,prefs01().reserve+400);state.diplomacy[key]='truce';state.truce[key]=state.turn+2;(state.affinity27??={})[key]=8;render();persist();const before=JSON.stringify(state),extend=sd68Diplomacy.plan(k,'extend'),peace=sd68Diplomacy.plan(k,'peace');return {k,key,gold:state.gold,foreign:state.aiTreasury[k]||0,turn:state.turn,extend,peace,pure:before===JSON.stringify(state)}});
assert.ok(setup.pure&&setup.extend.ok&&setup.peace.ok);
const desk=p.locator('#sd68Desk');if(!await desk.evaluate(e=>e.open))await desk.locator('summary').click();
const row=desk.locator('[data-sd68-nation="'+setup.k+'"]');await row.locator('[data-sd68-action="extend"]').click();
assert.deepEqual(await p.evaluate(({k,key})=>({gold:state.gold,foreign:state.aiTreasury[k],expires:state.truce[key],rel:relation(state.side,k),again:sd68Diplomacy.apply(k,'extend')}),setup),{gold:setup.gold-setup.extend.price,foreign:setup.foreign+setup.extend.price,expires:setup.turn+6,rel:'truce',again:false});
const settle=await p.evaluate(k=>sd68Diplomacy.plan(k,'peace'),setup.k);assert.ok(settle.ok);
await row.locator('[data-sd68-action="peace"]').click();
assert.deepEqual(await p.evaluate(({k,key})=>({gold:state.gold,foreign:state.aiTreasury[k],expires:Object.hasOwn(state.truce,key),rel:relation(state.side,k),again:sd68Diplomacy.apply(k,'peace')}),setup),{gold:setup.gold-setup.extend.price-settle.price,foreign:setup.foreign+setup.extend.price+settle.price,expires:false,rel:'peace',again:false});
await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(k=>relation(state.side,k),setup.k),'peace');console.log('DIPLOMATIC_SETTLEMENT_PASS');

// Actual turn settlement, legacy saves, invalid record rejection, UI and reload.
await p.evaluate(()=>{sectionSwitch8('map');for(const k of state.activeNations9||nations)if(k!==state.side&&relation(state.side,k)==='war'){state.diplomacy[pair(state.side,k)]='peace';delete state.truce[pair(state.side,k)]}render();persist()});
assert.equal(await p.locator('#sd69Chronicle').isVisible(),true);
const chronicle=await p.evaluate(()=>{const old=state.turn,before=sd69Chronicle.snapshot(),legacy=!state.chronicle69;endTurn();const rows=state.chronicle69;return {old,before,legacy,turn:state.turn,rows,after:sd69Chronicle.snapshot(),valid:sd69Chronicle.validHistory(rows,state.turn)}});
assert.ok(chronicle.legacy&&chronicle.valid);assert.equal(chronicle.turn,chronicle.old+1);assert.equal(chronicle.rows.length,1);assert.deepEqual(chronicle.rows[0].before,chronicle.before);assert.deepEqual(chronicle.rows[0].after,chronicle.after);
assert.ok(await p.evaluate(()=>{const d=JSON.parse(JSON.stringify(menuLocal09().d));d.state.chronicle69[0].after.gold=null;try{validate02(d);return false}catch(e){return String(e).includes('국가 연대기')}}));
await p.reload();await p.locator('#homeContinue09').click();assert.deepEqual(await p.evaluate(()=>state.chronicle69),chronicle.rows);
assert.equal(await p.locator('#sd69Chronicle').isVisible(),true);await p.locator('#sd69Chronicle summary').click();assert.equal(await p.locator('#sd69Detail tbody tr').count(),9);assert.equal(await p.locator('#sd69Month option').count(),1);
assert.ok(await p.evaluate(()=>{const {appendRecord,validHistory,delta}=sd69Chronicle;const sample=state.chronicle69[0];let h=[];for(let t=2;t<=17;t++)h=appendRecord(h,{...sample,turn:t});return h.length===12&&h[0].turn===6&&validHistory(h,17)&&appendRecord(h,{...sample,turn:17}).length===12&&appendRecord(h,{...sample,turn:19}).length===1&&delta([], 'gold')===null}));
console.log('CAMPAIGN_CHRONICLE_PASS');

// Personnel council: actual UI swap, no duplicate assignment, unchanged cash and save reload.
const personnel=await p.evaluate(()=>{sectionSwitch8('people');const slots=sd70Personnel.roster(),candidates=slots.filter(s=>!s.locked&&s.j!=null&&allowedPerson(s.j));const a=candidates[0],b=candidates.find(s=>s.j!==a?.j);if(!a||!b)throw Error('two assigned officers required');const before=JSON.stringify(state),plan=sd70Personnel.plan(a.j,b.key);return {a,b,plan,pure:before===JSON.stringify(state),gold:state.gold}});
assert.ok(personnel.pure&&personnel.plan.ok&&personnel.plan.kind==='swap');
const council=p.locator('#sd70Council');if(!await council.evaluate(e=>e.open))await council.locator('summary').click();
await council.locator('#sd70Role').selectOption(personnel.b.key);await council.locator('#sd70Officer').selectOption(String(personnel.a.j));await council.locator('#sd70Apply').click();
const assigned=await p.evaluate(({a,b,plan})=>{const slots=sd70Personnel.roster();return {a:slots.find(s=>s.key===a.key).j,b:slots.find(s=>s.key===b.key).j,count:slots.filter(s=>s.j===a.j||s.j===b.j).length,gold:state.gold,stale:sd70Personnel.apply(plan)}},personnel);
assert.deepEqual(assigned,{a:personnel.b.j,b:personnel.a.j,count:2,gold:personnel.gold,stale:false});
await p.reload();await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(k=>sd70Personnel.roster().find(s=>s.key===k).j,personnel.b.key),personnel.a.j);
console.log('PERSONNEL_COUNCIL_PASS');

// National research choice: real button, cost and reserve checks, persistent selection.
const focus=await p.evaluate(()=>{sectionSwitch8('tech');state.gold=Math.max(state.gold,500+prefs01().reserve);render();const k=sd71Doctrine.choices(state.side).find(k=>sd71Doctrine.profile(k).tech.some(t=>!state.tech.includes(t)));const tech=sd71Doctrine.profile(k).tech.find(t=>!state.tech.includes(t));return {k,tech,gold:state.gold,base:TECH[tech][1],turn:state.turn}});
const research=p.locator('#sd71Research');if(!await research.evaluate(e=>e.open))await research.locator('summary').click();await research.locator('[data-sd71-focus="'+focus.k+'"]').click();
const quote=await p.evaluate(({k,tech})=>({p:sd71Doctrine.plan(tech),chosen:state.researchFocus71,again:sd71Doctrine.choose(sd71Doctrine.choices(state.side).find(x=>x!==k))}),focus);
assert.equal(quote.chosen,focus.k);assert.equal(quote.again,false);assert.equal(quote.p.price,Math.ceil(focus.base*.8));assert.ok(quote.p.ok);
await p.locator('[data-tech="'+focus.tech+'"]').click();assert.deepEqual(await p.evaluate(()=>({gold:state.gold,research:state.research})),{gold:focus.gold-quote.p.price,research:{k:focus.tech,ready:focus.turn+2}});
assert.ok(await p.evaluate(()=>{const d=JSON.parse(JSON.stringify(menuLocal09().d));d.state.researchFocus71='invalid';try{validate02(d);return false}catch(e){return String(e).includes('국가 연구 특화')}}));
await p.reload();await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(()=>state.researchFocus71),focus.k);assert.equal(await p.evaluate(()=>state.research.k),focus.tech);
console.log('NATIONAL_RESEARCH_FOCUS_PASS');

// AI budget: controlled in-game fixture; restore after verifying actual investment and cash.
const aiGrowth=await p.evaluate(()=>{
 const prior=JSON.stringify(state);try{
  state.turn=6;const k=(state.activeNations9||nations).find(k=>k!==state.side&&ownedPorts06(k).some(i=>profiles05[i].cap.commerce>=2));
  if(!k)throw Error('AI investment fixture missing');const i=ownedPorts06(k).find(i=>profiles05[i].cap.commerce>=2);
  for(const other of nations)if(other!==k){state.diplomacy[pair(k,other)]='peace';delete state.truce[pair(k,other)]}
  for(const j of ownedPorts06(k)){const c=state.cities[j];c.developed=state.turn}
  const c=state.cities[i],x=eco06().cities[i];c.commerce=1;c.industry=profiles05[i].cap.industry;c.developed=0;x.order=80;x.damage=0;
  state.aiTreasury[k]=500;delete ops07().aiGrowth72;const gold=state.gold,before=state.aiTreasury[k],p=sd72AIEconomy.plan(k);
  if(!p)throw Error('no valid AI growth');const result=sd72AIEconomy.invest(k);
  return {k,p,result,after:state.aiTreasury[k],before,value:state.cities[p.i][p.kind],again:sd72AIEconomy.invest(k),playerUnchanged:state.gold===gold,reserveBlocked:!sd72AIEconomy.canSpend(k,5,sd40CashReserve(k)+4)}
 }finally{state=JSON.parse(prior);render();persist()}
});
assert.ok(aiGrowth.result&&aiGrowth.playerUnchanged&&aiGrowth.reserveBlocked);assert.equal(aiGrowth.again,false);assert.equal(aiGrowth.after,aiGrowth.before-aiGrowth.p.cost);assert.equal(aiGrowth.value,aiGrowth.p.value+1);console.log('AI_ECONOMY_PASS');
const repair=await p.evaluate(()=>{const prior=JSON.stringify(state);try{
 state.turn=6;const k=(state.activeNations9||nations).find(k=>k!==state.side&&ownedPorts06(k).length),ports=ownedPorts06(k),i=ports[0],d=eco06();
 for(const other of nations)if(other!==k)state.diplomacy[pair(k,other)]='peace';
 for(const j of ports){state.cities[j].developed=state.turn;d.cities[j].work=state.turn}
 const x=d.cities[i];state.cities[i].developed=0;x.work=0;x.damage=60;x.order=80;delete ops07().aiGrowth72;state.aiTreasury[k]=sd40CashReserve(k)+100+14;const policy=state.difficulty;state.difficulty='easy';const blocked=!sd72AIEconomy.plan(k);state.aiTreasury[k]=500;const before=state.aiTreasury[k],gold=state.gold,p=sd72AIEconomy.plan(k),result=sd72AIEconomy.invest(k);return {blocked,kind:p?.kind,result,damage:x.damage,cost:before-state.aiTreasury[k],samePlayer:state.gold===gold,again:sd72AIEconomy.invest(k)}
 }finally{state=JSON.parse(prior);render();persist()}});
assert.deepEqual(repair,{blocked:true,kind:'repair',result:true,damage:45,cost:15,samePlayer:true,again:false});console.log('AI_REPAIR_PRIORITY_PASS');

// Integrated late-campaign decisions, officer development and reciprocal diplomacy.
const depth=await p.evaluate(()=>{
 const raw=JSON.stringify(state);try{
  sectionSwitch8('map');state.turn=12;state.gold=1000+prefs01().reserve;
  const i=ownedPorts06(state.side)[0],d=eco06(),x=d.cities[i];for(const n of ownedPorts06(state.side)){d.cities[n].work=state.turn;state.cities[n].developed=state.turn}
  x.damage=40;x.work=0;state.cities[i].developed=0;d.res.parts=100;
  delete state.civic73;const generated=sd73Depth.civicReview(),cp=sd73Depth.civicPlan(),cash=state.gold,stock=d.res.parts,damage=x.damage;
  const applied=sd73Depth.resolveCivic(true),civicOK=generated&&applied&&cp.kind==='repair'&&state.gold===cash-cp.gold&&d.res.parts===stock-cp.qty&&x.damage===damage-20&&!sd73Depth.resolveCivic(true);
  const j=state.people.find(j=>allowedPerson(j)&&PEOPLE[j].side===state.side);state.personData[j].xp=160;state.personData[j].loyalty=70;delete state.career73;ops07().officerStats[j]={wins:2,losses:0};
  const prior=sd58Staff.effective(j,'politics'),funds=state.gold,trained=sd73Depth.careerApply(j,'politics'),delta=sd58Staff.effective(j,'politics')-prior;
  const awarded=sd73Depth.careerApply(j,'award'),careerOK=trained&&delta===Math.min(4,100-prior)&&awarded&&state.gold===funds-55&&state.personData[j].xp===180&&state.personData[j].loyalty===78&&!sd73Depth.careerApply(j,'award')&&!sd73Depth.careerApply(j,'intel');
  const k=(state.activeNations9||nations).find(k=>k!==state.side&&ownedPorts06(k).length);
  for(const a of nations.filter(a=>a!==state.side)){state.diplomacy[pair(a,state.side)]='peace';delete state.truce[pair(a,state.side)]}
  ops07().embargo=nations.filter(a=>a!==state.side&&a!==k);ops07().treaties=ops07().treaties.filter(t=>t.k!==k);state.affinity27??={};state.affinity27[pair(k,state.side)]=30;state.aiTreasury[k]=500;delete state.offer73;
  const offered=sd73Depth.offerReview(),op=sd73Depth.offerPlan(),g=state.gold,foreign=state.aiTreasury[k],accepted=sd73Depth.resolveOffer(true);
  const offerOK=offered&&accepted&&op.kind==='trade'&&op.k===k&&state.gold===g+20&&state.aiTreasury[k]===foreign-20&&ops07().treaties.some(t=>t.k===k)&&!sd73Depth.resolveOffer(true);
  return {civicOK,careerOK,offerOK}
 }finally{state=JSON.parse(raw);sectionSwitch8('map');render();persist()}
});
assert.deepEqual(depth,{civicOK:true,careerOK:true,offerOK:true});console.log('CAMPAIGN_DEPTH_PASS');
// Independent AI agreements settle real in-game balances without diplomatic or territorial credit.
const independentAccess=await p.evaluate(()=>{
 const raw=JSON.stringify(state);try{
  const [buyer,host,enemy]=['jp','uk','de'],key=pair(buyer,host);
  if(![buyer,host,enemy].every(nationOn9))throw Error('AI access nations inactive');
  const edge=CITIES.map((_,i)=>i).filter(portOn9).flatMap(i=>{
   const adj=neighbors(i,buyer).filter(portOn9);
   return adj.filter(h=>adj.some(t=>t!==h&&!neighbors(h,host).includes(t))).map(h=>[i,h,adj.find(t=>t!==h&&!neighbors(h,host).includes(t))])
  }).at(0);
  if(!edge)throw Error('AI access requires a port corridor');
  const [i,h,t]=edge;
  for(const k of nations){if(k!==buyer)state.diplomacy[pair(buyer,k)]='peace';if(k!==host)state.diplomacy[pair(host,k)]='peace'}
  state.cities[i].owner=buyer;state.cities[h].owner=host;state.cities[t].owner=enemy;
  state.diplomacy[pair(buyer,enemy)]='war';state.affinity27??={};
  for(const nation of nations)if(nation!==buyer)state.affinity27[pair(buyer,nation)]=-50;
  state.affinity27[key]=-20;
  const d=eco06();d.cities[h].order=90;d.cities[h].damage=0;d.cities[i].damage=0;
  delete ops07().aiPortAccess96;
  // Give the test the actual unit shape; do not change production ship or victory rules.
  const sk=Object.keys(SHIPS).find(k=>SHIPS[k].side===buyer&&SHIPS[k].armor>=2&&SHIPS[k].len>=2);
  const ship=newShip(sk,{city:i});ship.hp[0]--;ship.hp[1]--;
  const playerCash=state.gold,initialOwners=state.cities.map(c=>c.owner).join();
  state.aiTreasury[buyer]=230;state.aiTreasury[host]=80;
  const badAffinity=sdPortAccess.aiTick(buyer,[i])===false;
  state.affinity27[key]=30;state.aiTreasury[buyer]=sd40CashReserve(buyer)+51;
  const minimumReserve=sdPortAccess.aiTick(buyer,[i])===false;
  state.aiTreasury[buyer]=230;state.aiTreasury[host]=449;
  const cappedHost=sdPortAccess.aiTick(buyer,[i])===false;
  state.aiTreasury[host]=80;
  const affordable=sdPortAccess.aiPlan(buyer,[i]),beforeHp=total(affordable.ship.hp);
  const signed=sdPortAccess.aiTick(buyer,[i]),a=ops07().aiPortAccess96[buyer];
  const balanced=state.aiTreasury[buyer]===178&&state.aiTreasury[host]===132&&state.gold===playerCash&&
    total(affordable.ship.hp)===beforeHp+1&&relation(buyer,host)==='peace'&&state.cities.map(c=>c.owner).join()===initialOwners;
  const duplicate=sdPortAccess.aiTick(buyer,[i])===false;
  const goodSave=sdPortAccess.validAiLedger(JSON.parse(JSON.stringify(state)));
  const tampered=JSON.parse(JSON.stringify(state));tampered.ops07.aiPortAccess96[buyer].until=state.turn+7;
  const corrupt=sdPortAccess.validAiLedger(tampered)===false;
  state.turn++;ship.hp[0]--;const serviced=sdPortAccess.aiResupply()===1&&state.aiTreasury[buyer]===166&&state.aiTreasury[host]===144;
  state.turn++;state.diplomacy[key]='war';const deniedWar=sdPortAccess.aiTick(buyer,[i])===false&&state.aiTreasury[buyer]===166;
  state.diplomacy[key]='peace';state.cities[h].owner=enemy;const deniedCapture=sdPortAccess.aiTick(buyer,[i])===false&&state.aiTreasury[buyer]===166;
  const expires=a.until-state.turn===4;
  state.cities[h].owner=host;state.turn=a.until;
  const expiredNoAutoRenew=sdPortAccess.aiResupply()===0&&state.aiTreasury[buyer]===166;
  // Trigger normal capture damage and prove the AI can settle useful support without a wounded ship.
  delete ops07().aiPortAccess96;state.aiTreasury[buyer]=230;state.aiTreasury[host]=80;
  state.cities[i].owner=enemy;Object.assign(d.cities[i],{damage:0,fort:0,order:85,morale:80});capture(i,buyer);
  for(const q of cityShips(i))if(SHIPS[q.k].side===buyer)q.hp.fill(SHIPS[q.k].armor+(q.upgrade||0));
  const x=d.cities[i],captureDamage=x.damage===22;x.work=state.turn;
  const noDoubleDockWork=sdPortAccess.aiTick(buyer,[i])===false&&state.aiTreasury[buyer]===230;
  delete x.work;
  const dockPlan=sdPortAccess.aiPlan(buyer,[i]);
  const dockRepair=dockPlan?.kind==='dock'&&sdPortAccess.aiTick(buyer,[i])&&x.damage===16&&x.work===state.turn&&
    state.aiTreasury[buyer]===178&&state.aiTreasury[host]===132&&state.cities[i].owner===buyer&&state.gold===playerCash;
  state.turn++;
  const noMinorRepair=sdPortAccess.aiResupply()===0&&x.damage===16&&state.aiTreasury[buyer]===178;
  return {badAffinity,minimumReserve,cappedHost,signed,balanced,duplicate,goodSave,corrupt,serviced,deniedWar,deniedCapture,expires,expiredNoAutoRenew,captureDamage,noDoubleDockWork,dockRepair,noMinorRepair}
 }finally{state=JSON.parse(raw);render();persist()}
});
assert.ok(Object.values(independentAccess).every(Boolean),JSON.stringify(independentAccess));console.log('AI_PORT_ACCESS_SETTLEMENT_PASS '+JSON.stringify(independentAccess));
assert.deepEqual(errors,[]);console.log('AI_STRATEGY_PASS '+JSON.stringify(report));await ctx.close()}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
