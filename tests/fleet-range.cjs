const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const http=require('node:http'),fs=require('node:fs'),path=require('node:path');
const root=path.resolve(__dirname,'..');
const server=http.createServer((req,res)=>{const f=path.resolve(root,'.'+new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));if(!f.startsWith(root+path.sep)||!fs.existsSync(f)||!fs.statSync(f).isFile()){res.writeHead(404).end();return}res.setHeader('Content-Type',f.endsWith('.js')?'application/javascript; charset=utf-8':'text/html; charset=utf-8');fs.createReadStream(f).pipe(res)});
(async()=>{
 await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';
 const browser=await chromium.launch({headless:true});
 try{
  for(const action of ['join','detach','refit']){
   const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
   const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));p.on('dialog',d=>d.accept());
   await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');await p.locator('#goal').selectOption('world');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();
   if(await p.locator('#sd50Start').isVisible())await p.locator('#sd50Start').click();
   const fixture=await p.evaluate(action=>{
    // Isolated synthetic campaign fixture, using actual game map and ship rules.
    const f=active();const routes=[];for(const i of CITIES.map((_,i)=>i).filter(portOn9))for(const j of neighbors(i)){const d=distance07(i,j);if(d>2800&&d<=5000)routes.push({i,j,d})}
    const route=action==='refit'?routes.find(o=>o.d<=3300)||routes.find(o=>o.d>3300&&o.d<=3800):routes[0];
    if(!route)throw Error('missing range-test map edge '+action);
    const {i,j,d}=route;
    state.cities[i].owner=state.side;state.cities[j].owner=state.side;state.cities[i].industry=3;eco06().cities[i].damage=0;state.gold=2000;state.fuel=2000;eco06().res.parts=200;f.city=i;f.used=0;f.supply=3;ops07().cooldown[f.id]=0;
    if(!state.tech.includes('engine'))state.tech.push('engine');
    for(const s of shipsIn(f)){delete s.fleet;s.city=i}
    function get(type){let s=state.ships.find(s=>SHIPS[s.k]?.side===state.side&&SHIPS[s.k].abbr===type);if(!s){const k=Object.keys(SHIPS).find(k=>SHIPS[k].side===state.side&&SHIPS[k].abbr===type&&allowedShip(k));if(!k)throw Error('missing type '+type);s=newShip(k,{city:i})}return s}
    const dd=get('DD'),cv=get('CV'),ao=get('AO');for(const s of [dd,cv]){s.fleet=f.id;delete s.city;crew07(s).refit=0;crew07(s).trained=-1}
    delete ao.fleet;ao.city=i;crew07(ao).refit=0;
    if(action==='refit'&&d>3300)crew07(dd).refit=1;
    render();sectionSwitch8('fleet');
    const before={gold:state.gold,parts:eco06().res.parts,range:range07(f),turn:state.turn,ships:JSON.stringify(state.ships)};
    const plans=sd51RangePlans(f),plan=plans.find(x=>x.kind===action&&x.ports.includes(j));
    if(!plan)throw Error('missing legal '+action+' plan '+JSON.stringify({route,range:before.range,reason:launchError(j),plans}));
    return {before,plan,target:j,dd:dd.id,ao:ao.id,city:i,unchanged:before.ships===JSON.stringify(state.ships)&&before.gold===state.gold&&before.parts===eco06().res.parts};
   },action);
   assert.ok(fixture.unchanged);assert.ok(fixture.plan.after>fixture.before.range);
   const button=p.locator('[data-sd51="'+action+'"]').first();assert.ok(await button.isVisible());await button.click();
   const result=await p.evaluate(({target,dd,ao})=>({gold:state.gold,parts:eco06().res.parts,range:range07(active()),turn:state.turn,reason:launchError(target),dd:state.ships.find(s=>s.id===dd),ao:state.ships.find(s=>s.id===ao),fleet:active().id,city:active().city}),fixture);
   assert.equal(result.gold,fixture.before.gold-fixture.plan.cost);assert.equal(result.parts,fixture.before.parts-fixture.plan.parts);assert.equal(result.turn,fixture.before.turn);assert.equal(result.range,fixture.plan.after);assert.equal(result.reason,'');
   if(action==='join')assert.equal(result.ao.fleet,result.fleet);
   if(action==='detach'){assert.equal(result.dd.fleet,undefined);assert.equal(result.dd.city,fixture.city)}
   assert.deepEqual(errors,[]);console.log('FLEET_RANGE_PASS '+JSON.stringify({action,before:fixture.before.range,after:result.range,cost:fixture.plan.cost,parts:fixture.plan.parts}));await ctx.close();
  }
  const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
  const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));p.on('dialog',d=>d.accept());
  await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('se');await p.locator('#goal').selectOption('national');await p.locator('#sd16Mode').selectOption('historic');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();if(await p.locator('#sd50Start').isVisible())await p.locator('#sd50Start').click();
  const fixture=await p.evaluate(()=>{const f=state.fleets.find(f=>mine(f.city)&&shipsIn(f).length);if(!f)throw Error('no home fleet');state.active=f.id;f.used=0;for(const s of shipsIn(f)){const c=crew07(s);Object.assign(c,{xp:63,morale:70,fatigue:30,trained:-1})}const reserve=Math.max(0,prefs01().reserve);state.gold=reserve+10;sectionSwitch8('fleet');const snapshot=JSON.stringify(state),p=sd64Fleet.review(f.id);return {id:f.id,turn:state.turn,reserve,p,unchanged:snapshot===JSON.stringify(state),fleetCount:state.fleets.length}});
  assert.ok(fixture.unchanged);assert.equal(fixture.p.trainees.length,1);assert.equal(fixture.p.cost,10);assert.equal(await p.locator('[data-sd64-fleet]').count(),fixture.fleetCount);await p.locator('#sd64Fleet details summary').click();
  await p.locator('[data-sd64-action="train"]').click();
  const trained=await p.evaluate(id=>({gold:state.gold,p:sd64Fleet.review(id),trained:crew07(state.ships.find(s=>s.id===sd64Fleet.review(id).ships.find(s=>s.trained===state.turn).id))}),fixture.id);
  assert.equal(trained.gold,fixture.reserve);assert.equal(trained.trained.xp,75);assert.equal(trained.trained.morale,75);assert.equal(trained.trained.fatigue,35);assert.equal(trained.p.trainees.length,0);assert.equal(trained.p.totals.veterans,1);assert.equal(await p.evaluate(id=>sd64Fleet.train(id),fixture.id),false);
  await p.locator('[data-sd64-action="rest"]').click();const rested=await p.evaluate(id=>({gold:state.gold,p:sd64Fleet.review(id),used:state.fleets.find(f=>f.id===id).used,launch:neighbors(state.fleets.find(f=>f.id===id).city).filter(portOn9).map(i=>launchError(i))}),fixture.id);
  assert.equal(rested.gold,fixture.reserve);assert.equal(rested.used,fixture.turn);assert.ok(rested.p.ships.every(s=>s.fatigue===0));assert.equal(rested.p.rest,false);assert.ok(rested.launch.every(x=>x.includes('행동 완료')));assert.equal(await p.evaluate(id=>sd64Fleet.rest(id),fixture.id),false);
  await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeContinue09').click();const restored=await p.evaluate(id=>sd64Fleet.review(id),fixture.id);assert.deepEqual(restored,rested.p);
  await p.evaluate(()=>{endTurn();validate02(menuLocal09().d)});assert.equal(await p.evaluate(()=>state.turn),fixture.turn+1);assert.ok(await p.evaluate(id=>sd64Fleet.review(id).idle,fixture.id));assert.deepEqual(errors,[]);await ctx.close();console.log('FLEET_TRAIN_REST_LIFECYCLE_PASS');
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
