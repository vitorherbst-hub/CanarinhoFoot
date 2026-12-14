const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
const code=html.split('/* BEGIN ONLINE_PILOT_70 */')[1].split('/* END ONLINE_PILOT_70 */')[0];
const calls=[];const ctx={window:{openMP60:()=>{}},mpJoin60:()=>{},mpProfilePage60:()=>{},mpRequest60:async(a,d)=>{calls.push([a,d]);return {ok:true}},mpList60:()=>{},mpCreate60:()=>{},mpView60:()=>{},setInterval:()=>1,clearInterval:()=>{},thumbCareerDock:()=>'<div class="menu33-title">Conta e configurações</div>'};
vm.createContext(ctx);vm.runInContext(code,ctx);
(async()=>{await vm.runInContext("mpRequest60('profile')",ctx);await vm.runInContext("mpRequest60('train',{id:'league',round:2,season:1,player:3,kind:'technical'})",ctx);assert.equal(calls[0][0],'profile');assert.equal(calls[1][0],'beta_train');assert.equal(calls[1][1].season,1);assert(vm.runInContext('thumbCareerDock()',ctx).includes('Liga online'));assert(html.includes('onclick="centerMP60()">Liga online (Beta)'));console.log('PASS: online pilot RPC routing, round/season, menu entry')})().catch(e=>{console.error(e);process.exitCode=1});

const native=fs.readFileSync('app/src/main/java/br/com/canarinho/footmanager/CloudBridge.java','utf8');
const allowlist=native.match(/Arrays\.asList\(([^\n]+?)\)\.contains\(action\)/);
assert(allowlist,'Android multiplayer allowlist not found');
const allowed=[...allowlist[1].matchAll(/"([^"]+)"/g)].map(x=>x[1]);
for(const op of ['profile','beta_list','beta_create','beta_join','beta_view','beta_leave','beta_start','beta_tactic','beta_train','beta_pause','beta_resume']) assert(allowed.includes(op),'Android rejects '+op);
assert(!allowed.includes('beta_advance'),'Manual round advancement must remain blocked');
console.log('PASS: Android allows all pilot RPC actions');

assert(code.includes('Fechar inscrições e iniciar liga'));assert(code.includes('onlineStartPoll71(id)'));assert(code.includes("l.paused?'resume':'pause'"));
