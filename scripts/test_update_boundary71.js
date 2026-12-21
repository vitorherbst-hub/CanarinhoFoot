const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
const layer=html.split('/* BEGIN UPDATE_BOUNDARY_71 */')[1].split('/* END UPDATE_BOUNDARY_71 */')[0];
function fixture(){let calls=0,writes=0,starts=0,now=10000000,saveOK=true;const nodes=new Map(),handlers={};const createElement=()=>({id:'',style:{},setAttribute(){},remove(){nodes.delete(this.id)}});const ctx={window:{CanarinhoAndroid:{updateBoundary(){calls++}}},Date:{now:()=>now,parse:Date.parse},document:{getElementById:id=>nodes.get(id),createElement,body:{appendChild:e=>nodes.set(e.id,e)},addEventListener:(type,fn)=>handlers[type]=fn},s:{},m:null,wm:null,fastRunning:false,finishDepth69:0,onlineData72:null,mpBusy60:false,mpEl60:()=>({open:true}),save(){writes++;return saveOK},begin(){starts++},nextDirect(){starts++},thumbAdvance(){starts++},worldPlay(){starts++},newYear(){starts++}};vm.createContext(ctx);vm.runInContext(layer,ctx);return {ctx,nodes,handlers,now:n=>now=n,saveOK:v=>saveOK=v,counts:()=>[calls,writes,starts]}}
for(const data of [{m:{done:false,paused:true}},{m:{done:false,minute:45}},{m:{done:false,minute:90,shootout:{}}},{wm:{done:false}},{fastRunning:true},{finishDepth69:1},{mpBusy60:true},{onlineData72:{live:{},league:{state:'running'}}}]){const f=fixture(),c=f.ctx;Object.assign(c,data);assert.equal(c.window.prepareUpdate71(), 'busy');assert.equal(c.window.prepareUpdate71(true),'busy');assert.equal(f.counts()[1],0);assert(!f.nodes.has('update-lock71'))}
{
 const f=fixture(),c=f.ctx;c.m={done:false};assert.equal(c.window.prepareUpdate71(),'busy');c.m.done=true;assert.equal(c.window.prepareUpdate71(),'summary');assert.equal(f.counts()[1],0);c.nextDirect();assert.deepEqual(f.counts(),[1,0,0]);assert.equal(c.window.prepareUpdate71(true),'ready');assert.equal(f.counts()[1],1);assert(f.nodes.has('update-lock71'));c.begin();assert.equal(f.counts()[2],0);let stopped=false;f.handlers.click({preventDefault(){stopped=true},stopImmediatePropagation(){}});assert(stopped);assert.equal(c.window.prepareUpdate71(true),'ready');assert.equal(f.counts()[1],1);c.window.clearUpdateBoundary71();assert(!f.nodes.has('update-lock71'));c.begin();assert.equal(f.counts()[2],1);
}
{
 const f=fixture(),c=f.ctx;c.wm={done:true};assert.equal(c.window.prepareUpdate71(),'summary');c.worldPlay();assert.equal(f.counts()[2],0);assert.equal(c.window.prepareUpdate71(true),'ready');
}
{
 const f=fixture(),c=f.ctx;c.m={done:true};c.window.prepareUpdate71();c.m=null;assert.equal(c.window.prepareUpdate71(),'ready');assert.equal(f.counts()[1],1);
}
{
 const f=fixture(),c=f.ctx;f.saveOK(false);assert.equal(c.window.prepareUpdate71(),'save_failed');assert.equal(c.window.prepareUpdate71(),'save_failed');assert.equal(f.counts()[1],1);assert(!f.nodes.has('update-lock71'));c.begin();assert.equal(f.counts()[2],0);f.saveOK(true);assert.equal(c.window.prepareUpdate71(true),'ready');
}
{
 const f=fixture(),c=f.ctx;c.onlineData72={live:null,clockOffset:0,league:{state:'running',due:new Date(9999000).toISOString()}};assert.equal(c.window.prepareUpdate71(),'busy');f.now(12000000);assert.equal(c.window.prepareUpdate71(),'ready');
}
{
 const f=fixture(),c=f.ctx;c.s=null;assert.equal(c.window.prepareUpdate71(),'ready');assert.equal(f.counts()[1],0);
}
const java=fs.readFileSync('app/src/main/java/br/com/canarinho/footmanager/GameUpdater.java','utf8');assert(java.includes('defer(()->{block();notifyApk'));assert(java.includes('defer(()->retryOrExit("Não foi possível validar a versão.'));assert(java.includes('openOfficialDownload(url)'));assert(!java.includes('ACTION_INSTALL_PACKAGE'));const main=fs.readFileSync('app/src/main/java/br/com/canarinho/footmanager/MainActivity.java','utf8');assert(main.includes('window.prepareUpdate71'));assert(main.includes('if("\\"ready\\"".equals(value)){applyUpdateBoundary();return;}'));assert(main.includes('if(!resumed||pendingBoundary==null||boundaryInFlight'));console.log('PASS: partida, intervalo, pausa, penaltis, Copa, online, resumo, bloqueio de inicio, falha de save, menu, recuperacao e integracao nativa (estatica)');
