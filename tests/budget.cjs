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




(async()=>{await new Promise(r=>server.listen(0,'127.0.0.1',r));const url='http://127.0.0.1:'+server.address().port+'/';const browser=await chromium.launch({headless:true});try{const ctx=await browser.newContext({viewport:{width:390,height:844},isMobile:true,hasTouch:true});await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>errors.push(e.message));p.on('dialog',d=>d.accept());await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption('se');await p.locator('#goal').selectOption('national');await p.evaluate(()=>{$('size9').value='world';applyPreset9()});await p.locator('#reset').click();const id=await p.evaluate(()=>{const a=HOMES[state.side],k=nations.find(k=>k!==state.side&&relation(state.side,k)==='peace'&&ownedPorts06(k).length),b=ownedPorts06(k)[0];if(!addRoute06(a,b,k,'food','buy',2,null))throw Error('fixture route');return eco06().routes[0].id});await p.evaluate(()=>openEco06());await p.locator('[data-eco-tab="trade"]').click();assert.ok(await p.locator('#sd39Budget').isVisible());await p.locator('[data-sd39-route="'+id+'"]').click();const paused=await p.evaluate(()=>{const g=state.gold,food=eco06().res.food;tradeTick06();return {gold:state.gold-g,food:eco06().res.food-food,paused:eco06().routes[0].paused39}});assert.deepEqual(paused,{gold:0,food:0,paused:true});await p.reload();await p.locator('#homeContinue09').click();assert.equal(await p.evaluate(()=>eco06().routes[0].paused39),true);await p.evaluate(()=>openEco06());await p.locator('[data-eco-tab="trade"]').click();await p.locator('[data-sd39-route="'+id+'"]').click();const resumed=await p.evaluate(()=>{const g=state.gold;tradeTick06();return {gold:state.gold-g,paused:eco06().routes[0].paused39}});assert.ok(resumed.gold<0);assert.equal(resumed.paused,false);await p.evaluate(()=>{persist();validate02(menuLocal09().d)});assert.deepEqual(errors,[]);console.log('BUDGET_PAUSE_RESUME_PASS');await ctx.close()}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
