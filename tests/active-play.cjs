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


// Scripted decision-oriented play, not human enjoyment measurement. Never inspect hidden enemy ship locations.
(async()=>{
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});let allBattles=0,allOrders=0;const extended=process.env.EXTENDED==='1',limit=extended?120:10,difficulty=process.env.DIFFICULTY||'normal',seed=Number(process.env.PLAY_SEED||2909029);assert.ok(Number.isInteger(seed)&&seed>=0&&seed<=4294967295);console.log('ACTIVE_SEED '+seed);
 const roster=["us","jp","uk","de","it","fr","su","nl","au","ca","cn","br","pl","no","gr","nz","fi","ro","th","se","tr","es","pt","ar","za","dk","cl"],selection=process.env.NATION||'pl',sides=extended?(selection==='all'?roster:selection.split(',')):['us','jp','pl'];
 assert.ok(sides.length>0&&new Set(sides).size===sides.length&&sides.every(k=>roster.includes(k)),'invalid nation selection');
 console.log('ACTIVE_CAMPAIGNS '+JSON.stringify({sides,difficulty,seed,limit}));
 try{for(const side of sides){
 const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
 await ctx.addInitScript(initial=>{let seed=initial;Math.random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}},seed);
 const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>{errors.push(e.stack||e.message);console.error(e.stack||e.message)});p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption(side);await p.locator('#sd16Mode').selectOption('historic');await p.locator('#startYear').selectOption('1943');await p.locator('#difficulty').selectOption(difficulty);await p.locator('#goal').selectOption(extended?'national':'world');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();
 assert.equal(await p.evaluate(()=>state.difficulty),difficulty);assert.equal(await p.evaluate(()=>state.side),side);const start=await p.evaluate(()=>({gold:state.gold,ports:ownCount(),ships:state.ships.filter(s=>SHIPS[s.k].side===state.side).length}));const defensive=extended?await p.evaluate(()=>['small','neutral'].includes(state.national30?.kind)):side==='pl';const expansion=extended&&!defensive;const trace=[],rangeDuty=new Set();let battles=0,orders=0,lastRetreat=-1;
 async function fight(){if(!await p.evaluate(()=>!!battle))return null;battles++;const start=await p.evaluate(()=>({target:battle.target,kind:battle.kind}));if(await p.evaluate(()=>!!battle.deploy01))await p.locator('#deployDone01').click();let steps=0,reason='';
 while(await p.evaluate(()=>battle&&!battle.done)){
  const condition=await p.evaluate(()=>({ratio:hp(battle.own)/Math.max(1,battle.own.max),round:battle.round,ammo:battle.own.ships.some(s=>total(s.hp)>0&&(s.ammo>0||s.special>0))||battle.sonar>0}));
  if(steps>=24||condition.ratio<.35||!condition.ammo){reason='conserve fleet';await p.evaluate(()=>finish(false,true));break}
  const before=await p.evaluate(()=>[battle.round,battle.ap,battle.sonar,battle.logs[0]].join('|'));await p.locator('#sd25Order').click();orders++;steps++;
  const after=await p.evaluate(()=>battle.done?'done':[battle.round,battle.ap,battle.sonar,battle.logs[0]].join('|'));if(before===after){reason='no legal recommended order';await p.evaluate(()=>finish(false,true));break}
 }
 const result=await p.evaluate(()=>({win:battle.win,round:battle.round}));if(!result.win)lastRetreat=start.target;await p.locator('#returnMap').click();return {...start,...result,steps,reason};
 }
 for(let n=0;n<limit;n++){
  if(await p.evaluate(()=>ended()))break;
  const turn=await p.evaluate(()=>state.turn);const item={turn,actions:[],battles:[]};
  const manage=await p.evaluate(()=>{
   const out=[],home=ownedPorts06(state.side).find(i=>i===HOMES[state.side])??ownedPorts06(state.side)[0];if(home===undefined)return out;
   if(state.cities[home].governor==null&&assign01('governor',home)){out.push('governor');render();persist()}
   for(const f of state.fleets)if(f.commander==null&&assign01('commander',f.id)){out.push('commander');render();persist();break}
   const damaged=state.ships.find(s=>SHIPS[s.k].side===state.side&&total(s.hp)<shipMax(s)&&mine(state.fleets.find(f=>f.id===s.fleet)?.city??s.city)&&state.gold-repairCost(s)>=70);
   if(damaged){const gold=state.gold;repairShip(damaged.id);if(state.gold<gold)out.push('repair')}
   const c=state.cities[home];if(state.gold>140&&c.developed!==state.turn&&c.commerce<5){const old=c.commerce;develop(home,'commerce');if(c.commerce>old)out.push('commerce')}
   return out;
  });item.actions.push(...manage);
  if(extended&&n%6===0){
   // Use existing decisions conservatively; no hidden foreign strength or treasury reads.
   await p.evaluate(()=>sectionSwitch8('map'));
   const civic=p.locator('#sd73CivicAccept');if(await civic.count()&&await civic.isVisible()&&await civic.isEnabled()&&await p.evaluate(()=>{const q=sd73Depth.civicPlan();return q?.ok&&state.gold-q.gold>=Math.max(prefs01().reserve,state.national30?.gold||0)+upkeep02()+80})){await civic.click();item.actions.push('civic:investment')}
   await p.evaluate(()=>sectionSwitch8('dip'));
   const offer=p.locator('#sd73OfferAccept');if(await offer.count()&&await offer.isVisible()&&await offer.isEnabled()){await offer.click();item.actions.push('diplomacy:offer')}
   await p.evaluate(()=>sectionSwitch8('tech'));
   const choice=p.locator('[data-sd71-focus]:enabled').first();if(await choice.count()){const d=p.locator('#sd71Research');if(!await d.evaluate(e=>e.open))await d.locator('summary').click();await choice.click();item.actions.push('research:focus')}
   if(await p.evaluate(()=>{const f=sd71Doctrine.profile(state.researchFocus71);return !!f&&!state.research&&f.tech.some(k=>{const q=sd71Doctrine.plan(k);return q?.ok&&state.gold-q.price>=Math.max(prefs01().reserve,state.national30?.gold||0)+upkeep02()+100})})){
    const k=await p.evaluate(()=>sd71Doctrine.profile(state.researchFocus71).tech.find(k=>{const q=sd71Doctrine.plan(k);return q?.ok&&state.gold-q.price>=Math.max(prefs01().reserve,state.national30?.gold||0)+upkeep02()+100}));
    await p.locator('[data-tech="'+k+'"]').click();item.actions.push('research:'+k)
   }
   await p.evaluate(()=>sectionSwitch8('map'));
  }
  if(defensive&&n%3===0){
    await p.evaluate(()=>openEco06());await p.locator('[data-eco-tab="cities"]').click();
    if(extended&&await p.evaluate(()=>{const a=sd61Program();return a&&a.count<a.target})){
      for(const track of ['civil','trade','defense','development']){
        const task=p.locator('[data-sd61-action="'+track+'"]:enabled');
        if(await task.count()){const before=await p.evaluate(()=>sd61Program().count);await task.click();const after=await p.evaluate(()=>sd61Program().count);assert.ok(after>before,'development choice did not advance');item.actions.push('development:'+track);break}
      }
    }
    if(extended&&n%3===0&&await p.evaluate(()=>{const i=HOMES[state.side],g=state.national30,p=sd62Infrastructure.plan(i,'market',sd62Infrastructure.level(i)===1);return !!p?.ok&&state.gold-p.gold>=Math.max(g.gold,prefs01().reserve)+upkeep02()+60})){
      const section=p.locator('#sd62Infrastructure');if(!await section.evaluate(e=>e.open))await section.locator('summary').click();await p.locator('#sd62Port').selectOption(String(await p.evaluate(()=>HOMES[state.side])));const upgrading=await p.evaluate(()=>sd62Infrastructure.level(HOMES[state.side])===1);const start=upgrading?p.locator('#sd77Upgrade'):p.locator('[data-sd62-project="market"]');if(await start.isEnabled()){await start.click();assert.ok(await p.evaluate(()=>!!state.infrastructure62.active));item.actions.push(upgrading?'infrastructure:upgrade':'infrastructure:market')}
    }
    // Development can finish a national goal mid-turn; an exiled fleet
    // likewise has no owned port to develop.
    const b=p.locator('[data-sd34="commerce"]');
    if(await b.count()){
      if(await b.isEnabled()){await b.click();item.actions.push('economy:commerce')}
    }else{
      const unavailable=await p.evaluate(()=>({finished:ended(),ports:ownedPorts06(state.side).length}));
      assert.ok(unavailable.finished||unavailable.ports===0,'commerce control missing in a live campaign with owned ports');
      item.actions.push(unavailable.finished?'economy:goal-finished':'economy:no-owned-port');
    }
    await p.locator('[data-eco-tab="trade"]').click();if(extended&&n===0){const s=p.locator('#sd76Policy');await s.selectOption('liquidity');item.actions.push('budget:liquidity-policy')}const saving=extended&&await p.evaluate(()=>!!state.national30?.gold&&state.gold<state.national30.gold&&mine(HOMES[state.side]));if(saving){const ids=await p.evaluate(()=>eco06().routes.filter(r=>r.dir==='buy'&&!r.paused39&&eco06().res[r.r]>=40).map(r=>r.id));for(const id of ids){await p.locator('[data-sd39-route="'+id+'"]').click();item.actions.push('budget:pause-import')}const exportOffer=p.locator('[data-sd34-trade][data-direction="sell"]:enabled').first();if(await exportOffer.count()){await exportOffer.click();item.actions.push('budget:export-surplus')}await p.locator('[data-eco-tab="cities"]').click();const tax=await p.evaluate(()=>eco06().tax),safe=await p.evaluate(()=>ownedPorts06(state.side).every(i=>eco06().cities[i].morale>=70));if(safe&&tax!=='high'){await p.locator('#tax06').selectOption('high');item.actions.push('budget:high-tax')}else if(!safe&&tax!=='normal'){await p.locator('#tax06').selectOption('normal');item.actions.push('budget:normal-tax')}if(await p.evaluate(()=>eco06().policy!=='trade')){await p.locator('#policy06').selectOption('trade');item.actions.push('budget:trade-policy')}}else{const offer=p.locator('[data-sd34-trade]').first();if(await offer.count()&&await offer.isEnabled()){await offer.click();item.actions.push('economy:trade')}}
    await p.evaluate(()=>sectionSwitch8('map'));
  }
  if(extended&&defensive&&n%4===0&&!await p.evaluate(()=>ended())&&await p.evaluate(()=>!state.national30?.gold||state.gold>=state.national30.gold+60)){
   await p.evaluate(()=>sectionSwitch8('people'));
   const train=p.locator('[data-sd32-train]:enabled').first();if(await train.count()){await train.click();item.actions.push('academy')}
   const pro=p.locator('[data-sd32-promote]:enabled').first();if(await pro.count()){await pro.click();item.actions.push('promotion')}
   await p.evaluate(()=>sectionSwitch8('map'));
  }
  // Explicit player choices: service a selected fleet through the same visible command panel.
  const fleetIds=await p.evaluate(()=>state.fleets.map(f=>f.id));
  for(const id of fleetIds){
   await p.evaluate(id=>{state.active=id;sectionSwitch8('fleet')},id);
   for(const key of ['repair','supply','fill','build']){
    if(rangeDuty.has(id)&&(key==='fill'||key==='build'))continue;
    const button=p.locator('[data-sd31="'+key+'"]');
    if(await button.count()&&await button.isEnabled()&&!(extended&&key==='build'&&await p.evaluate(()=>state.national30?.gold&&mine(HOMES[state.side])&&state.gold<state.national30.gold+100))){await button.click();item.actions.push('readiness:'+key)}
   }
  }
  if(expansion&&await p.evaluate(()=>state.fleets.some(f=>shipsIn(f).length<3)&&state.gold>=Math.max(250,prefs01().reserve+150))){
   for(const id of fleetIds){
    if(rangeDuty.has(id))continue;
    await p.evaluate(id=>{state.active=id;sectionSwitch8('fleet')},id);
    const rebuild=p.locator('[data-sd43-build]').first();if(await rebuild.count()&&await rebuild.isEnabled()){await rebuild.click();item.actions.push('rebuild:serial');break}
   }
  }
  if(expansion){
   for(const id of fleetIds){
    const yard=await p.evaluate(i=>sd78RangeYard(state.fleets.find(f=>f.id===i)),id);if(!yard?.ok)continue;
    await p.evaluate(i=>{state.active=i;sectionSwitch8('fleet')},id);
    await p.locator('#sd78RangeYard').click();
    assert.equal(await p.evaluate(i=>state.cities[i].industry,yard.port),yard.level+1);
    item.actions.push('readiness:range-yard');break;
   }
   const needsEngine=await p.evaluate(()=>state.fleets.some(f=>sd78RangeNeed(f))&&sd71Doctrine.plan('engine')?.ok&&state.gold>=Math.max(250,prefs01().reserve+150));
   if(needsEngine){await p.evaluate(()=>sectionSwitch8('tech'));await p.locator('[data-tech="engine"]').click();item.actions.push('research:engine-for-range')}
   for(const id of fleetIds){
    await p.evaluate(id=>{state.active=id;sectionSwitch8('fleet')},id);
    const plan=await p.evaluate(()=>(()=>{const f=active(),plans=sd51RangePlans(f);return plans.find(x=>x.kind==='join'&&x.ports.some(i=>!friendly(i)))||plans.find(x=>x.kind==='refit'&&x.ports.some(i=>!friendly(i)))||plans.find(x=>x.kind==='detach'&&x.ports.some(i=>!friendly(i))&&shipsIn(f).filter(s=>!x.ids.includes(s.id)&&SHIPS[s.k].abbr!=='AO').length>=2)||plans.find(x=>x.kind==='join'||x.kind==='refit')})());
    if(plan){const button=p.locator('[data-sd51="'+plan.kind+'"]').first();assert.ok(await button.isVisible());await button.click();assert.ok(await p.evaluate(expected=>range07(active())>=expected,plan.after));item.actions.push('readiness:range:'+plan.kind);if(plan.kind==='detach')rangeDuty.add(id)}
   }
  }
  await p.evaluate(()=>sectionSwitch8('map'));
  const candidate=await p.evaluate(last=>{const g=state.national30,regionMissing=!!g?.regionTarget&&goalStatus().conditions?.some(x=>x.label.includes('자국·동맹 항구')&&!x.ok);return sd37Options().filter(o=>(o.kind==='attack'||o.kind==='recover')&&o.i!==last).map(o=>({fleet:o.fleet,port:o.i,relevant:!!regionMissing&&theaterOf(o.i)===g.region,score:o.score})).sort((a,b)=>Number(b.relevant)-Number(a.relevant)||b.score-a.score||a.fleet-b.fleet||a.port-b.port)[0]||null},lastRetreat);
  const regroup=extended?await p.evaluate(keepRange=>{if(!['major','regional'].includes(state.national30?.kind))return null;for(const f of state.fleets){if(keepRange.includes(f.id)||shipsIn(f).length>=3||state.queue.some(q=>q.city===f.city)||state.ships.some(s=>s.fleet==null&&s.city===f.city&&SHIPS[s.k].side===state.side&&total(s.hp)>0))continue;const o=sd46Rendezvous(f).find(x=>x.spare>0);if(o)return o}return null},[...rangeDuty]):null;
  const recovery=extended?await p.evaluate(()=>sd44HomeOptions().find(x=>x.kind==='recover')):null;
  const homeMove=extended&&!recovery?await p.evaluate(()=>sd44HomeOptions().find(x=>x.kind!=='recover')):null;
  const bridge=extended&&!recovery&&!homeMove?await p.evaluate(last=>sd46Choices().find(x=>!x.cautious&&(friendly(x.i)||x.i!==last)),lastRetreat):null;
  const staging=extended&&!regroup&&!recovery&&!homeMove&&!bridge&&(!candidate||!candidate.relevant)?await p.evaluate(({last,hasCandidate})=>{const plans=sd52FrontierPlans(last);return (hasCandidate?plans.find(x=>x.relevant):plans[0])||null},{last:lastRetreat,hasCandidate:!!candidate}):null;
  if(regroup&&!candidate?.relevant&&!recovery){await p.evaluate(({fleet,first})=>{state.active=fleet;choosePort(first,true)},regroup);await p.locator('#sd10Launch').click();item.actions.push('rebuild:rendezvous')}
  else if(recovery){await p.evaluate(({fleet,i})=>{state.active=fleet;choosePort(i,true)},recovery);await p.locator('#sd10Launch').click();item.actions.push('recover');const result=await fight();if(result)item.battles.push(result)}
  else if(homeMove){await p.evaluate(({fleet,i})=>{state.active=fleet;choosePort(i,true)},homeMove);await p.locator('#sd10Launch').click();item.actions.push('recover:approach')}
  else if(bridge&&!candidate?.relevant){await p.evaluate(({fleet,i})=>{state.active=fleet;choosePort(i,true)},bridge);await p.locator('#sd10Launch').click();item.actions.push('recover:route');const result=await fight();if(result)item.battles.push(result)}
  else if(candidate&&!staging&&(!extended||!defensive)){await p.evaluate(({fleet,port})=>{state.active=fleet;choosePort(port,true)},candidate);await p.locator('#sd10Launch').click();item.actions.push('attack');const result=await fight();if(result)item.battles.push(result)}
  else if(staging){await p.evaluate(({fleet,i})=>{state.active=fleet;choosePort(i,true)},staging);await p.locator('#sd10Launch').click();item.actions.push('frontier:staging')}
  if(!regroup&&!recovery&&!homeMove&&!bridge&&!staging&&(!candidate||defensive)&&extended&&!await p.evaluate(()=>ended())){
   const move=await p.evaluate(()=>{const a=sd37Options();return a.find(x=>x.kind==='defend'||x.kind==='supply')||(!mine(HOMES[state.side])?a.filter(x=>x.kind==='move'&&distance07(x.i,HOMES[state.side])<distance07(state.fleets.find(f=>f.id===x.fleet).city,HOMES[state.side])).sort((x,y)=>distance07(x.i,HOMES[state.side])-distance07(y.i,HOMES[state.side]))[0]:null)});
   if(move){await p.evaluate(({fleet,i})=>{state.active=fleet;choosePort(i,true)},move);await p.locator('#sd10Launch').click();item.actions.push(move.kind)}
  }
  if(!await p.evaluate(()=>ended())){await p.evaluate(()=>endTurn());const result=await fight();if(result)item.battles.push(result);await p.evaluate(()=>validate02(menuLocal09().d));const report=await p.evaluate(()=>({turn:state.turn,monthly:state.monthly29}));assert.ok(report.turn>turn||await p.evaluate(()=>ended()));if(report.turn>turn){assert.equal(report.monthly.to,report.turn);assert.equal(report.monthly.from,turn)}}
  item.end=await p.evaluate(()=>({turn:state.turn,gold:state.gold,ports:ownCount(),ships:state.ships.filter(s=>SHIPS[s.k].side===state.side).length}));trace.push(item);if(extended&&[30,60,120].includes(n+1))console.log('ACTIVE_CHECKPOINT '+JSON.stringify({side,limit:n+1,...item.end,battles,orders,idle:trace.filter(x=>!x.actions.length&&!x.battles.length).length}));
 }
 const outcome=await p.evaluate(()=>({ended:ended(),win:goalStatus().win,conditions:goalStatus().conditions||[],home:mine(HOMES[state.side]),fleetShips:state.fleets.reduce((n,f)=>n+shipsIn(f).length,0),queued:state.queue.length,blockers:ended()?[]:sd44Blocked().map(x=>({fleet:x.fleet,reason:x.reason,count:x.ports.length})),recoveryChoices:sd46Choices().length}));console.log('ACTIVE_OUTCOME '+JSON.stringify({side,difficulty,outcome,summary:{turns:trace.length,ports:trace.at(-1)?.end.ports??start.ports,ships:trace.at(-1)?.end.ships??start.ships,gold:trace.at(-1)?.end.gold??start.gold,battles,orders,idle:trace.filter(x=>!x.actions.length&&!x.battles.length).length}}));assert.deepEqual(errors,[]);if(extended){assert.ok(trace.length===limit||outcome.ended,'campaign stopped without an ending');assert.ok(trace.every(t=>Number.isFinite(t.end.gold)&&t.end.gold>=0&&t.end.ports>=0&&t.end.ships>=0),'invalid campaign metrics');}allBattles+=battles;allOrders+=orders;
 if(extended){const outDir=path.join(root,'test-results');fs.mkdirSync(outDir,{recursive:true});const actions={};for(const t of trace)for(const a of t.actions)actions[a]=(actions[a]||0)+1;
 const record={side,difficulty,seed,limit,start,outcome,summary:{turns:trace.length,end:trace.at(-1)?.end??start,battles,orders,idle:trace.filter(t=>!t.actions.length&&!t.battles.length).length,actions},checkpoints:trace.filter((_,i)=>[29,59,119].includes(i)).map(t=>t.end),errors:errors.length};
 fs.writeFileSync(path.join(outDir,'active-'+side+'-'+difficulty+'-'+seed+'.json'),JSON.stringify(record,null,2))}
 console.log(JSON.stringify({side,difficulty,start,trace,battles,orders,errors:errors.length}));await ctx.close();
 }if(!extended)assert.ok(allBattles>0&&allOrders>0,'no actual combat played');console.log('ACTIVE_PLAY_TOTAL '+JSON.stringify({allBattles,allOrders}));
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
