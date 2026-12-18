const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
const script=html.split('/* BEGIN MULTIPLAYER_60 */')[1].split('/* END MULTIPLAYER_60 */')[0];
assert(script.includes("mpRequest60('advance'"));assert(html.includes('id="mp60"'));assert(html.includes('openMP60()'));
const calls=[];const ctx={clubs:['Palmeiras','Flamengo','Corinthians','São Paulo'],window:{cloudRequest52:async(op,p)=>{calls.push([op,p]);return {ok:true}}},owner52:()=> 'owner',document:{},console};
vm.createContext(ctx);vm.runInContext(html.split('/* BEGIN SPORT_RULES_107 */')[1].split('/* END SPORT_RULES_107 */')[0]+script,ctx);
(async()=>{assert.equal(vm.runInContext('mpClub60(3)',ctx),'São Paulo');const r=await vm.runInContext("mpRequest60('advance',{id:'league',round:2})",ctx);assert(r.ok);assert.equal(calls[0][0],'multiplayer');assert.equal(calls[0][1].owner,'owner');assert.equal(calls[0][1].action,'advance');assert.equal(calls[0][1].data.round,2);ctx.owner52=()=>'';assert.equal((await vm.runInContext("mpRequest60('list')",ctx)).ok,false);assert.equal(calls.length,1);console.log('PASS: routing, account guard, server round payload')})().catch(e=>{console.error(e);process.exitCode=1});
