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
const report=await p.evaluate(()=>{const k='pl',i=HOMES[k],adj=neighbors(i);if(adj.length<2)throw Error('fixture requires two adjacent ports');const [a,b]=adj;state.cities[i].owner=k;state.cities[a].owner='de';state.cities[b].owner='su';state.diplomacy[pair(k,'de')]='war';state.diplomacy[pair(k,'su')]='war';const key=Object.keys(SHIPS).find(x=>SHIPS[x].side===k),ships=[{k:key,id:999001,hp:[1],ammo:2},{k:key,id:999002,hp:[1],ammo:2}];const before=JSON.stringify(ships),g=state.gold;
const one=sd40Force(k,i,a,ships.slice(0,1),4).length,two=sd40Force(k,i,a,ships,4).length,unchanged=JSON.stringify(ships)===before;
state.cities[i].owner='de';const recover=sd40Score(k,a,i),reserve=sd40CashReserve(k);return {one,two,unchanged,recover,reserve,goldSame:state.gold===g}});
assert.equal(report.one,0);assert.equal(report.two,1);assert.ok(report.unchanged&&report.goldSame);assert.ok(report.recover>=22);assert.equal(report.reserve,15);
await p.evaluate(()=>sectionSwitch8('dip'));assert.ok(await p.locator('.sd40Doctrine').count()>0);assert.deepEqual(errors,[]);console.log('AI_STRATEGY_PASS '+JSON.stringify(report));await ctx.close()}finally{await browser.close();server.close()}})().catch(e=>{console.error(e);server.close();process.exitCode=1});
