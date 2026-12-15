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



(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});
try{const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.stack||e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('pl');await p.locator('#goal').selectOption('national');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();
const before=await p.evaluate(()=>{const home=HOMES[state.side],i=ownedPorts06(state.side).find(i=>i!==home),f=active();if(i===undefined||!f||!shipsIn(f).length)throw Error('fixture missing');state.cities[home].owner='de';f.city=i;state.cities[i].port=Math.max(2,state.cities[i].port);eco06().cities[i].damage=0;f.supply=0;shipsIn(f).forEach(s=>s.ammo=0);render();persist();return {gold:state.gold,stock:state.stock,id:f.id,linked:connectedSupply(i)}});
assert.equal(before.linked,false);assert.ok(await p.locator('#sd38Recovery').isVisible());assert.ok((await p.locator('#sd38Title').innerText()).includes('본토 회복'));await p.evaluate(()=>sectionSwitch8('fleet'));const supply=p.locator('[data-sd31="supply"]');assert.ok(await supply.isEnabled());await supply.click();assert.deepEqual(await p.evaluate(()=>({gold:state.gold,stock:state.stock,supply:active().supply,ammo:shipsIn(active()).every(s=>s.ammo===ammoMax(s))})),{gold:before.gold-20,stock:before.stock-12,supply:3,ammo:true});assert.ok(await supply.isDisabled());
await p.evaluate(()=>sectionSwitch8('map'));assert.ok(await p.locator('#sd46Recovery').isVisible());
const graph=await p.evaluate(()=>{const adj=[[1,2],[0,3],[0,4],[1,4],[2,3]],m=sd46Paths([0,1,2,3,4],4,i=>adj[i],(i,j)=>i===1||j===1?Infinity:j===3?4:1);return {d:m.dist.get(0),next:m.next.get(0),end:m.next.has(4),blocked:!m.dist.has(1)}});
assert.deepEqual(graph,{d:2,next:2,end:false,blocked:true});
const legal=await p.evaluate(()=>{const snap=()=>JSON.stringify({turn:state.turn,gold:state.gold,fuel:state.fuel,stock:state.stock,active:state.active,owners:state.cities.map(c=>c.owner),fleets:state.fleets,ships:state.ships,battle});const all=sd37Options(),before=snap(),a=sd46Choices();return {same:before===snap(),valid:a.every(o=>all.some(x=>x.fleet===o.fleet&&x.i===o.i)&&o.route.at(-1)===HOMES[state.side]&&new Set(o.route).size===o.route.length)}});
assert.deepEqual(legal,{same:true,valid:true});
await p.evaluate(()=>validate02(menuLocal09().d));console.log('RECOVERY_LOCAL_SUPPLY_PASS');
// Isolated allied harbor: a paid emergency option, never available at a neutral or hostile port.
const ally=await p.evaluate(()=>{const f=active(),i=f.city,k='uk',home=HOMES[state.side];if(i===home)throw Error('allied supply fixture must not use the home port');const retained=state.cities.findIndex((c,j)=>j!==i&&j!==home&&portOn9(j)&&c.owner!==k&&!neighbors(i).includes(j));if(retained<0)throw Error('missing independent retained port');state.cities[retained].owner=state.side;state.cities[i].owner=k;state.diplomacy[pair(state.side,k)]='ally';state.cities[i].port=2;eco06().cities[i].damage=0;state.gold=Math.max(state.gold,prefs01().reserve+100);state.stock=Math.max(state.stock,30);f.supply=0;shipsIn(f).forEach(s=>s.ammo=0);state.ops07.embargo=state.ops07.embargo.filter(x=>x!==k);render();persist();sectionSwitch8('fleet');const q=sd65Readiness(f);if(ended()||!q)throw Error('allied supply fixture unexpectedly ended');return {gold:state.gold,stock:state.stock,foreign:state.aiTreasury[k]||0,allied:q.alliedEmergency,canSupply:q.canSupply,linked:q.linked,k}});
assert.deepEqual({allied:ally.allied,canSupply:ally.canSupply,linked:ally.linked},{allied:true,canSupply:true,linked:false});
await p.locator('[data-sd31="supply"]').click();
assert.deepEqual(await p.evaluate(k=>({gold:state.gold,stock:state.stock,foreign:state.aiTreasury[k],supply:active().supply,ammo:shipsIn(active()).every(s=>s.ammo===ammoMax(s))}),ally.k),{gold:ally.gold-35,stock:ally.stock-12,foreign:ally.foreign+35,supply:3,ammo:true});
assert.ok(await p.locator('[data-sd31="supply"]').isDisabled());
const denied=await p.evaluate(k=>{const f=active(),x=eco06().cities[f.city];f.supply=0;const check=()=>!sd65Readiness(f).canSupply;x.damage=40;const damage=check();x.damage=0;ops07().embargo.push(k);const embargo=check();ops07().embargo=ops07().embargo.filter(x=>x!==k);state.diplomacy[pair(state.side,k)]='peace';const peace=check();state.diplomacy[pair(state.side,k)]='war';const war=check();return {damage,embargo,peace,war}},ally.k);
assert.deepEqual(denied,{damage:true,embargo:true,peace:true,war:true});assert.deepEqual(errors,[]);console.log('RECOVERY_ALLIED_SUPPLY_PASS');await ctx.close();
}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
