'use strict';
const { createServer } = require('node:http');
const { createReadStream, readFileSync, statSync } = require('node:fs');
const { resolve, sep, extname } = require('node:path');
const assert = require('node:assert/strict');
const { chromium } = require('playwright');
const assets = resolve(__dirname,'..');
const mime = { '.html':'text/html; charset=utf-8', '.js':'application/javascript', '.wasm':'application/wasm', '.png':'image/png', '.json':'application/json', '.pck':'application/octet-stream' };
const site = createServer((req,res)=>{
  const uri = new URL(req.url,'http://localhost').pathname;
  if (!uri.startsWith('/sea-dominion/')) { res.writeHead(404).end(); return; }
  const suffix = decodeURIComponent(uri.slice('/sea-dominion/'.length));
  const file = resolve(assets,suffix.endsWith('/') || suffix==='' ? suffix+'index.html':suffix);
  if (!file.startsWith(assets+sep)) { res.writeHead(404).end(); return; }
  try { if (!statSync(file).isFile()) { res.writeHead(404).end(); return; } }
  catch { res.writeHead(404).end(); return; }
  res.writeHead(200,{'Content-Type':mime[extname(file)]??'application/octet-stream'});
  createReadStream(file).pipe(res);
});
(async()=>{
  const manifest = JSON.parse(readFileSync(resolve(assets,'godot/index.manifest.json'),'utf8'));
  assert.equal(manifest.scope,'./');
  assert.equal(manifest.start_url,'./');
  assert.match(readFileSync(resolve(assets,'godot/build-commit.txt'),'utf8').trim(),/^[a-f0-9]{40}$/);
  await new Promise((r,j)=>{site.once('error',j); site.listen(0,'127.0.0.1',r);});
  const origin='http://127.0.0.1:'+site.address().port;
  const browser=await chromium.launch({headless:true,args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
  try {
    for (const [width,height,entry] of [[1366,768,'/sea-dominion/'],[360,740,'/sea-dominion/index.html']]) {
      const ctx=await browser.newContext({viewport:{width,height},isMobile:width<500,hasTouch:width<500,serviceWorkers:'block'});
      const page=await ctx.newPage();
      const faults=[];
      const loaded=new Set();
      page.on('pageerror',e=>faults.push(e.message));
      page.on('response',r=>{
        const url=new URL(r.url());
        if(url.origin===origin && url.pathname.endsWith('.js')&&!url.pathname.startsWith('/sea-dominion/godot/')) faults.push('legacy script loaded: '+url.pathname);
        if(r.ok()&&url.pathname.endsWith('/index.pck')) loaded.add('pck');
        if(r.ok()&&url.pathname.endsWith('/index.wasm')) loaded.add('wasm');
      });
      await page.goto(origin+entry);
      await page.waitForURL(origin+'/sea-dominion/godot/',{timeout:15000});
      await page.waitForFunction(()=>document.querySelector('canvas')?.width>100 && !document.getElementById('status'),{},{timeout:45000});
      assert.deepEqual([...loaded].sort(),['pck','wasm']);
      assert.deepEqual(faults,[]);
      console.log('Godot entry verified',width,height);
      await ctx.close();
    }
  } finally { await browser.close(); }
})().catch(e=>{console.error(e);process.exitCode=1;}).finally(()=>site.close());
