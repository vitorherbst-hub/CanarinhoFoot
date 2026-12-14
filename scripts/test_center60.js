const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
const src=html.split('/* BEGIN CENTER_60 */')[1].split('/* END CENTER_60 */')[0];
let owner='u',saved=new Map(),keys=new Map(),seq=0;
const card={hidden:false},dock={hidden:false};
let ctx={app:{querySelector:selector=>selector==='.start-card'?card:selector==='.startup-dock'?dock:null},syncThumbDock:()=>{},window:{},clubs:['Palmeiras','São Paulo'],owner52:()=>owner,readArchive52:id=>saved.get(id)||null,archiveWrite52:x=>{saved.set(x._career52,x);return true},stored52:k=>keys.get(k)||null,store52:(k,x)=>{keys.set(k,x);return true},localStorage:{removeItem:k=>keys.delete(k)},uuid52:()=>String(++seq),queueSync52:()=>{},s:null,m:null,wm:null,fastRunning:false,render:()=>{},load:()=>{},openLocalCareer52:()=>{},openRemoteCareer52:()=>{},document:{getElementById:()=>null}};
vm.createContext(ctx);vm.runInContext(src,ctx);
function run(x){return vm.runInContext(x,ctx)}
const x={_career52:'a',_checkpoint52:'old',_owner52:'u',club:0,year:2027,round:6};
saved.set('a',x);keys.set('cfm13',x);ctx.s=x;
assert.equal(run("mutateCareer60(s,'Meu clube','trash')"),true);assert.equal(saved.get('a')._status60,'trash');assert.equal(keys.has('cfm13'),false);assert.equal(ctx.s,null);assert.equal(card.hidden,true);assert.equal(dock.hidden,true);
assert.equal(run("mutateCareer60(readArchive52('a'),'Meu clube','active')"),true);assert.equal(saved.get('a').round,6);assert.equal(saved.get('a')._status60,'active');
run('creating60=true;render()');assert.equal(card.hidden,false);assert.equal(dock.hidden,false);
owner='other';assert.equal(run("visibleCareer60(readArchive52('a'))"),false);assert.equal(run("mutateCareer60(readArchive52('a'),'x','trash')"),false);
assert(html.includes('recover_finish'));assert(html.includes('auth-repeat-input60'));console.log('PASS: archive/trash/restore, account isolation, auth flow markup');
