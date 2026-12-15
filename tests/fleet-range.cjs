const {chromium}=require('playwright');
const assert=require('node:assert/strict');
const http=require('node:http'),fs=require('node:fs'),path=require('node:path');
const root=path.resolve(__dirname,'..');
const server=http.createServer((req,res)=>{const f=path.resolve(root,'.'+new URL(req.url,'http://localhost').pathname.replace(/\/$/,'/index.html'));if(!f.startsWith(root+path.sep)||!fs.existsSync(f)||!fs.statSync(f).isFile()){res.writeHead(404).end();return}res.setHeader('Content-Type',f.endsWith('.js')?'application/javascript; charset=utf-8':'text/html; charset=utf-8');fs.createReadStream(f).pipe(res)});
(async()=>{
 await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';
 const browser=await chromium.launch({headless:true});
 try{
  for(const action of ['join','detach','refit','progressive','dockyard']){
   const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
   const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));p.on('dialog',d=>d.accept());
   await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('us');await p.locator('#goal').selectOption('world');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();
   if(await p.locator('#sd50Start').isVisible())await p.locator('#sd50Start').click();
   const fixture=await p.evaluate(action=>{
    // Isolated synthetic campaign fixture, using actual game map and ship rules.
    const f=active();const routes=[];for(const i of CITIES.map((_,i)=>i).filter(portOn9))for(const j of neighbors(i)){const d=distance07(i,j);if(d>2800&&d<=5000)routes.push({i,j,d})}
    const route=['progressive','dockyard'].includes(action)?routes.find(o=>o.d>3300&&o.d<=3800):action==='refit'?routes.find(o=>o.d<=3300)||routes.find(o=>o.d>3300&&o.d<=3800):routes[0];
    if(!route)throw Error('missing range-test map edge '+action);
    const {i,j,d}=route;
    state.cities[i].owner=state.side;state.cities[j].owner=state.side;state.cities[i].industry=3;eco06().cities[i].damage=0;state.gold=2000;state.fuel=2000;eco06().res.parts=200;f.city=i;f.used=0;f.supply=3;ops07().cooldown[f.id]=0;
    if(action==='dockyard'){
     state.cities[i].industry=2;state.cities[i].port=2;if(refitYardReady07(i))throw Error('weak yard unexpectedly eligible');
     state.cities[i].port=3;if(!refitYardReady07(i))throw Error('equipped yard cannot refit');
    }
    if(!state.tech.includes('engine'))state.tech.push('engine');
    for(const s of shipsIn(f)){delete s.fleet;s.city=i}
    function get(type){let s=state.ships.find(s=>SHIPS[s.k]?.side===state.side&&SHIPS[s.k].abbr===type);if(!s){const k=Object.keys(SHIPS).find(k=>SHIPS[k].side===state.side&&SHIPS[k].abbr===type&&allowedShip(k));if(!k)throw Error('missing type '+type);s=newShip(k,{city:i})}return s}
    const dd=get('DD'),cv=get('CV'),ao=get('AO');for(const s of [dd,cv]){s.fleet=f.id;delete s.city;crew07(s).refit=0;crew07(s).trained=-1}
    delete ao.fleet;ao.city=i;crew07(ao).refit=0;
    if(action==='refit'&&d>3300)crew07(dd).refit=1;
    render();sectionSwitch8('fleet');
    const before={gold:state.gold,parts:eco06().res.parts,range:range07(f),turn:state.turn,ships:JSON.stringify(state.ships)};
    const plans=sd51RangePlans(f),plan=plans.find(x=>['progressive','dockyard'].includes(action)?x.kind==='refit'&&x.after===3300:x.kind===action&&x.ports.includes(j));
    if(!plan)throw Error('missing legal '+action+' plan '+JSON.stringify({route,range:before.range,reason:launchError(j),plans}));
    return {before,plan,target:j,dd:dd.id,ao:ao.id,city:i,unchanged:before.ships===JSON.stringify(state.ships)&&before.gold===state.gold&&before.parts===eco06().res.parts};
   },action);
   assert.ok(fixture.unchanged);assert.ok(fixture.plan.after>fixture.before.range);
   const button=p.locator('[data-sd51="'+(['progressive','dockyard'].includes(action)?'refit':action)+'"]').first();assert.ok(await button.isVisible());await button.click();
   const result=await p.evaluate(({target,dd,ao})=>({gold:state.gold,parts:eco06().res.parts,range:range07(active()),turn:state.turn,reason:launchError(target),dd:state.ships.find(s=>s.id===dd),ao:state.ships.find(s=>s.id===ao),fleet:active().id,city:active().city}),fixture);
   assert.equal(result.gold,fixture.before.gold-fixture.plan.cost);assert.equal(result.parts,fixture.before.parts-fixture.plan.parts);assert.equal(result.turn,fixture.before.turn);assert.equal(result.range,fixture.plan.after);if(['progressive','dockyard'].includes(action)){assert.ok(result.reason.includes('항속거리 부족'));const second=await p.evaluate(({target,dd})=>{const s=state.ships.find(x=>x.id===dd),f=active();if(sd51RangePlans(f).some(x=>x.kind==='refit'))throw Error('same-turn refit repeated');crew07(s).trained=-1;const plan=sd51RangePlans(f).find(x=>x.kind==='refit'&&x.ports.includes(target));if(!plan)return null;return {plan,applied:sd51ApplyRange(f,'refit',plan.ids),reason:launchError(target)}},fixture);assert.ok(second?.applied);assert.equal(second.reason,'')}else assert.equal(result.reason,'');
   if(action==='join')assert.equal(result.ao.fleet,result.fleet);
   if(action==='detach'){assert.equal(result.dd.fleet,undefined);assert.equal(result.dd.city,fixture.city)}
   assert.deepEqual(errors,[]);console.log('FLEET_RANGE_PASS '+JSON.stringify({action,before:fixture.before.range,after:result.range,cost:fixture.plan.cost,parts:fixture.plan.parts}));await ctx.close();
  }
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
