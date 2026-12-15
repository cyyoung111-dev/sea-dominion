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




(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});try{const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');await p.locator('#goal').selectOption('world');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();

// Crew management uses existing per-ship state and a single fleet action.
const crewFixture=await p.evaluate(()=>{const f=state.fleets.find(f=>mine(f.city)&&shipsIn(f).length);if(!f)throw Error('missing local fleet');state.active=f.id;state.gold=Math.max(state.gold,prefs01().reserve+100);const saved=shipsIn(f).map(s=>({id:s.id,...crew07(s)}));for(const s of shipsIn(f)){const c=crew07(s);c.fatigue=85;c.morale=60;c.trained=-1}render();persist();const old=JSON.stringify(state),p=sd64Crew.plan(f);return {id:f.id,saved,p,gold:state.gold,used:f.used,turn:state.turn,unchanged:old===JSON.stringify(state)}});assert.ok(crewFixture.p.rest.ok&&crewFixture.p.summary.fatiguePenalty&&crewFixture.unchanged);
await p.evaluate(()=>sectionSwitch8('fleet'));await p.locator('#sd64Crew summary').click();await p.locator('[data-sd64="rest"]').click();const crewAfter=await p.evaluate(()=>({gold:state.gold,used:active().used,rows:sd64Crew.plan(active()).rows,blocked:sd64Crew.apply(active().id,'train')}));assert.equal(crewAfter.gold,crewFixture.gold-crewFixture.p.rest.cost);assert.equal(crewAfter.used,crewFixture.turn);assert.equal(crewAfter.blocked,false);assert.ok(crewAfter.rows.every(c=>c.fatigue===50&&c.morale===68&&c.trained===crewFixture.turn));await p.evaluate(()=>validate02(menuLocal09().d));await p.reload();await p.locator('#homeContinue09').click();assert.ok(await p.evaluate(id=>sd64Crew.plan(state.fleets.find(f=>f.id===id)).rows.every(c=>c.fatigue===50&&c.morale===68),crewFixture.id));
await p.evaluate(fix=>{const f=state.fleets.find(f=>f.id===fix.id);state.active=f.id;f.used=fix.used;for(const c of fix.saved){const {id,...v}=c;Object.assign(crew07(state.ships.find(s=>s.id===id)),v)}state.gold=fix.gold;render();persist()},crewFixture);
const trainFixture=await p.evaluate(()=>{const f=active(),saved=shipsIn(f).map(s=>({id:s.id,...crew07(s)}));for(const s of shipsIn(f)){const c=crew07(s);c.xp=20;c.morale=60;c.fatigue=10;c.trained=-1}const p=sd64Crew.plan(f);return {saved,p,gold:state.gold,used:f.used,turn:state.turn}});assert.ok(trainFixture.p.train.ok);await p.evaluate(()=>sectionSwitch8('fleet'));if(!await p.locator('#sd64Crew').evaluate(e=>e.open))await p.locator('#sd64Crew summary').click();await p.locator('[data-sd64="train"]').click();
const trainAfter=await p.evaluate(()=>({gold:state.gold,used:active().used,rows:sd64Crew.plan(active()).rows}));assert.equal(trainAfter.gold,trainFixture.gold-trainFixture.p.train.cost);assert.equal(trainAfter.used,trainFixture.turn);assert.ok(trainAfter.rows.filter(c=>trainFixture.p.train.ids.includes(c.id)).every(c=>c.xp===32&&c.morale===65&&c.fatigue===15));
await p.evaluate(fix=>{active().used=fix.used;state.gold=fix.gold;for(const c of fix.saved){const {id,...v}=c;Object.assign(crew07(state.ships.find(s=>s.id===id)),v)}render();persist()},trainFixture);console.log('FLEET_CREW_READINESS_PASS');
await p.evaluate(()=>sectionSwitch8('fleet'));await p.locator('#sd65Command summary').click();const national=await p.evaluate(()=>{const before=JSON.stringify({gold:state.gold,stock:state.stock,fuel:state.fuel,turn:state.turn,active:state.active,ships:state.ships,fleets:state.fleets}),o=sd65FleetCommand.overview();return {rows:o.rows.map(r=>({id:r.id,ships:r.ships,health:r.health})),budget:o.budget,stock:o.stock,estimate:o.estimate,unchanged:before===JSON.stringify({gold:state.gold,stock:state.stock,fuel:state.fuel,turn:state.turn,active:state.active,ships:state.ships,fleets:state.fleets})}});assert.ok(national.unchanged);assert.equal(await p.locator('[data-sd65-fleet]').count(),national.rows.length);assert.ok(national.estimate.cost<=national.budget&&national.estimate.stock<=national.stock);assert.equal(new Set(national.estimate.actions.filter(a=>a.kind==='repair').map(a=>a.ship)).size,national.estimate.actions.filter(a=>a.kind==='repair').length);
const selection=p.locator('[data-sd65-select]').last(),id=Number(await selection.getAttribute('data-sd65-select'));const balances=await p.evaluate(()=>({gold:state.gold,stock:state.stock,turn:state.turn,fuel:state.fuel}));await selection.click();assert.equal(await p.evaluate(()=>state.active),id);assert.deepEqual(await p.evaluate(()=>({gold:state.gold,stock:state.stock,turn:state.turn,fuel:state.fuel})),balances);assert.ok(await p.locator('#sd31Ready').isVisible());assert.ok(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth+2));console.log('NATIONAL_FLEET_COMMAND_PASS');
const batchFixture=await p.evaluate(()=>{const f=state.fleets.find(f=>mine(f.city)&&shipsIn(f).some(s=>total(s.hp)>1));if(!f)throw Error('missing repair fixture');const ship=shipsIn(f).find(s=>total(s.hp)>1);const old={gold:state.gold,stock:state.stock,active:state.active,ships:state.ships.map(s=>({id:s.id,hp:s.hp.slice(),ammo:s.ammo,special:s.special})),fleets:state.fleets.map(f=>({id:f.id,supply:f.supply}))};state.gold=Math.max(state.gold,prefs01().reserve+200);state.stock=Math.max(state.stock,40);const j=ship.hp.findIndex(h=>h>0);ship.hp[j]--;f.supply=0;state.active=f.id;render();persist();const plan=sd65FleetCommand.overview().estimate;return {old,plan,gold:state.gold,stock:state.stock,turn:state.turn,ship:ship.id}});
assert.ok(batchFixture.plan.actions.some(a=>a.kind==='repair'&&a.ship===batchFixture.ship));
const reject=await p.evaluate(()=>{const b=JSON.stringify(state);const r=sd65FleetCommand.service([{id:-1,kind:'repair',ship:-1,cost:0,stock:0}]);return {r,unchanged:b===JSON.stringify(state)}});assert.deepEqual(reject,{r:{ok:false,count:0},unchanged:true});
await p.evaluate(()=>sectionSwitch8('fleet'));if(!await p.locator('#sd65Command').evaluate(e=>e.open))await p.locator('#sd65Command summary').click();await p.locator('#sd65Service').click();const serviced=await p.evaluate(id=>({gold:state.gold,stock:state.stock,turn:state.turn,repair:repairCost(state.ships.find(s=>s.id===id))}),batchFixture.ship); 

assert.deepEqual(serviced,{gold:batchFixture.gold-batchFixture.plan.cost,stock:batchFixture.stock-batchFixture.plan.stock,turn:batchFixture.turn,repair:0});
assert.equal(await p.evaluate(actions=>sd65FleetCommand.service(actions).ok,batchFixture.plan.actions),false);
await p.evaluate(()=>validate02(menuLocal09().d));
await p.evaluate(old=>{state.gold=old.gold;state.stock=old.stock;state.active=old.active;for(const v of old.ships){const s=state.ships.find(s=>s.id===v.id);s.hp=v.hp;s.ammo=v.ammo;s.special=v.special}for(const v of old.fleets)state.fleets.find(f=>f.id===v.id).supply=v.supply;render();persist()},batchFixture.old);console.log('NATIONAL_FLEET_SERVICE_PASS');


// The campaign list exposes each eligible option without issuing a movement or spending resources.
await p.evaluate(()=>sectionSwitch8('map'));await p.locator('#sd44Choices summary').click();
const options=await p.evaluate(()=>sd37Options().map(o=>[o.fleet,o.i].join(':')).sort());assert.equal(await p.locator('[data-sd44-port]').count(),options.length);
assert.deepEqual(await p.locator('[data-sd44-port]').evaluateAll(bs=>bs.map(b=>[b.dataset.sd44Fleet,b.dataset.sd44Port].join(':')).sort()),options);
if(options.length){const before=await p.evaluate(()=>({turn:state.turn,gold:state.gold,fuel:state.fuel,cities:state.fleets.map(f=>f.city)}));await p.locator('[data-sd44-port]').first().click();assert.deepEqual(await p.evaluate(()=>({turn:state.turn,gold:state.gold,fuel:state.fuel,cities:state.fleets.map(f=>f.city)})),before)}
const reasons=await p.evaluate(()=>{const f=active(),old=f.used;try{f.used=state.turn;return sd44Blocked().filter(x=>x.fleet===f.id).map(x=>x.reason)}finally{f.used=old}});assert.ok(reasons.includes('이번 턴 행동 완료'),'missing spent-turn reason');

// Isolated fixture: place an existing ship in another friendly game port, then verify planning is not execution.
const join=await p.evaluate(()=>{
 const f=state.fleets.find(f=>shipsIn(f).length>=2);if(!f)throw Error('missing two-ship fleet');
 state.active=f.id;const original=shipsIn(f).slice(),detached=original.slice(1),origin=f.city;
 for(const ship of detached){delete ship.fleet;ship.city=origin}
 let option=sd37Options().find(o=>o.fleet===f.id&&mine(o.i)&&SIZES[CITIES[o.i][1]].cap>=2);
 if(!option)for(const port of ownedPorts06(state.side)){f.city=port;option=sd37Options().find(o=>o.fleet===f.id&&mine(o.i)&&SIZES[CITIES[o.i][1]].cap>=2);if(option)break}
 if(!option)throw Error('missing legal friendly destination');
 detached[0].city=option.i;render();persist();
 return {fleet:f.id,origin,target:option.i,shipIds:detached.map(s=>s.id)};
});
await p.evaluate(()=>sectionSwitch8('fleet'));
const joinOptions=await p.evaluate(()=>sd46Rendezvous(active()));assert.ok(joinOptions.some(o=>o.i===join.target&&o.first===join.target&&o.spare>=1));
const joinButton=p.locator('[data-sd46-join]').first();assert.ok(await joinButton.isVisible());
{const before=await p.evaluate(()=>JSON.stringify({gold:state.gold,fuel:state.fuel,ships:state.ships,fleets:state.fleets}));await joinButton.click();assert.equal(await p.evaluate(()=>JSON.stringify({gold:state.gold,fuel:state.fuel,ships:state.ships,fleets:state.fleets})),before)}
await p.evaluate(({fleet,origin,shipIds})=>{state.active=fleet;active().city=origin;for(const id of shipIds){const s=state.ships.find(s=>s.id===id);s.fleet=fleet;delete s.city}render();persist()},join);

const fixture=await p.evaluate(()=>{const f=active(),i=f.city,original=shipsIn(f).filter(s=>!SHIPS[s.k].serial06);if(!original.length)throw Error('missing original designs');while(shipsIn(f).length>1)loseShip(shipsIn(f).at(-1));state.gold=2000;eco06().res.steel=200;eco06().res.parts=200;const ports=ownedPorts06(state.side);const port=ports.find(j=>sd43Plans(j).length);if(port===undefined)throw Error('no legal serial project');const k=sd43Plans(port)[0],q=SHIPS[k];f.city=port;render();persist();return {port,k,gold:state.gold,steel:eco06().res.steel,parts:eco06().res.parts,cost:Math.ceil(q.cost*.85),mat:mat06(q),count:eco06().serial.length}});
await p.evaluate(()=>sectionSwitch8('fleet'));assert.ok(await p.locator('#sd43Rebuild').isVisible());const ok=await p.evaluate(({port,k})=>sd43Order(port,k),fixture);assert.equal(ok,true);const after=await p.evaluate(()=>({gold:state.gold,steel:eco06().res.steel,parts:eco06().res.parts,count:eco06().serial.length,queued:state.queue.filter(q=>SHIPS[q.k].serial06).length}));assert.deepEqual(after,{gold:fixture.gold-fixture.cost,steel:fixture.steel-fixture.mat.steel,parts:fixture.parts-fixture.mat.parts,count:fixture.count+1,queued:1});assert.equal(await p.evaluate(({port,k})=>sd43Order(port,k),fixture),false);await p.reload();await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(()=>state.queue.filter(q=>SHIPS[q.k].serial06).length),1);await p.evaluate(()=>validate02(menuLocal09().d));assert.deepEqual(errors,[]);console.log('FLEET_REBUILD_PASS');await ctx.close()}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
