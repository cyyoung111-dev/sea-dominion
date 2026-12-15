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

// Four shards, each running five nations. Deterministic passive-player stress test.
// A real campaign can legitimately end before a checkpoint; log the outcome rather than force continuation.
(async()=>{
 await new Promise(resolve=>server.listen(0,'127.0.0.1',resolve));
 const url='http://127.0.0.1:'+server.address().port+'/';
 const browser=await chromium.launch({headless:true});
 const shard=Number(process.env.SHARD||0);assert.ok(Number.isInteger(shard)&&shard>=0&&shard<4);
 try{
  const listing=await browser.newPage();await listing.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());await listing.goto(url);
  const countries=await listing.evaluate(()=>nations.slice());await listing.close();assert.equal(countries.length,20);
  for(const side of countries.slice(shard*5,shard*5+5)){
   const ctx=await browser.newContext({viewport:{width:1280,height:800}});
   await ctx.route('**/*',r=>r.request().url().startsWith(url)?r.continue():r.abort());
   await ctx.addInitScript(()=>{let seed=2409024;Math.random=()=>{seed=(Math.imul(seed,1664525)+1013904223)>>>0;return seed/4294967296}});
   const p=await ctx.newPage(),errors=[];p.on('pageerror',e=>{errors.push(e.stack||e.message);console.error(e.stack||e.message)});p.on('dialog',d=>d.accept());
   await p.goto(url);await p.locator('#homeNew09').click();await p.locator('#startSide').selectOption(side);await p.locator('#sd16Mode').selectOption('alliance');await p.locator('#goal').selectOption('world');
   await p.evaluate(()=>{$('size9').value='world';applyPreset9()});
   await p.locator('#reset').click();
   const initial=await p.evaluate(()=>({side:state.side,ports:portCount9(),nations:(state.activeNations9||nations).length,turn:state.turn}));
   assert.deepEqual(initial,{side,ports:154,nations:20,turn:1});
   const reports=[];
   for(const limit of [30,60,120]){
    const result=await p.evaluate(limit=>{
     let retreats=0,turns=0;
     while(state.turn<=limit&&!ended()){
      if(battle){if(!battle.done){finish(false,true);retreats++}if(battle?.done)$('returnMap').click();continue}
      const before=state.turn;endTurn();if(state.turn===before&&!battle)throw Error('turn did not advance');turns++;
      validate02(JSON.parse(localStorage.getItem(KEY02)));
     }
     if(battle){if(!battle.done){finish(false,true);retreats++}if(battle?.done)$('returnMap').click()}
     const d=validate02(JSON.parse(localStorage.getItem(KEY02)));
     return {limit,turn:state.turn,turns,retreats,ports:ownCount(),gold:state.gold,ships:state.ships.filter(x=>SHIPS[x.k].side===state.side).length,ended:ended(),win:goalStatus().win,lastActor:d.state.ops07?.lastActor24||null};
    },limit);
    reports.push(result);assert.ok(result.turn>limit||result.ended);
    if(result.ended)break;
   }
   assert.deepEqual(errors,[]);console.log(JSON.stringify({side,initial,reports,errors:errors.length}));await ctx.close();
  }
 }finally{await browser.close();server.close()}
})().catch(e=>{console.error(e);server.close();process.exitCode=1});
