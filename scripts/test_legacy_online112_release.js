// Legacy production contract: real client controller, isolated authenticated-response fixture; no remote writes.
const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm');
const src=fs.readFileSync('game-src/parts/09-online.js.part','utf8');
const block=src.split('/* BEGIN AUTHORITY_112 */')[1].split('/* END AUTHORITY_112 */')[0];
const id='5f91a7e6-9f86-49c3-a4cf-10da6b6d2817';
const response={ok:true,league:{id,club:0,season:2,round:12,state:'running',cash:8000,seats:25000,ticket:20,stadium_end:null,locked:false,paused:false},members:[{club:0},{club:1}],players:Array.from({length:22},(_,i)=>({num:i,athlete_id:'own-'+i})),market:[{athlete_id:'other',price:500}],offers:[{id:'offer1',buyer:1,seller:0,price:500}],legend_market90:[{id:1,price:1500}],medical92:{level:1,total:0}};
let owner='trainer',reply={ok:true},sent=[],views=[],msg=[];
const c=vm.createContext({onlineData72:response,onlineDraft72:{},owner52:()=>owner,onlineEditable86:r=>!!r&&r.league.state==='running'&&!r.league.locked&&!r.league.paused,medicalKnown32:m=>!!m&&Number.isInteger(m.level)&&Number.isSafeInteger(m.total),medicalCatalog32:l=>({upgrade:[500,1500,3000,6000,null][l-1]}),medicalReady32:()=>false,stadiumReady28:()=>false,marketWindowAction112:(a,d)=>a==='offer'||a==='buy_legend90'||(a==='offer_reply'&&['accept','counter'].includes(d.decision)),onlineWindow112:()=>({open:false}),marketFinanceReady112:r=>r?.market_finance112===1,mpTask60:async f=>f(),mpRequest60:async(action,data)=>{sent.push({action,data});return reply},mpRequire60:a=>a?.ok===true,mpView60:async v=>views.push(v),mpMsg60:m=>msg.push(m)});
vm.runInContext(block,c);
(async()=>{assert(c.legacyReady112(response,'market_finance112'));assert(!c.legacyReady112({...response,market_finance112:0},'market_finance112'));assert(!c.legacyReady112({...response,ok:false},'market_finance112'));
 const actions=[['offer',{athlete:'other',price:500,id:'bad',season:0,round:99}],['offer_reply',{offer:'offer1',decision:'accept'}],['buy_legend90',{legend:1}],['stadium',{}],['ticket',{ticket:30}],['medical_upgrade92',{}]];
 for(const [a,d] of actions)await c.onlineAction72(a,d);
 assert.equal(sent.length,6);assert.equal(views.length,6);for(const s of sent){assert.equal(s.data.id,id);assert.equal(s.data.season,2);assert.equal(s.data.round,12);assert(!('market_finance112'in s.data));assert(!('expectedRev'in s.data));}
 await c.onlineAction72('offer',{athlete:'other',price:9000});await c.onlineAction72('ticket',{ticket:999});response.league.locked=true;await c.onlineAction72('offer',{athlete:'other',price:500});response.league.locked=false;response.league.paused=true;await c.onlineAction72('stadium',{});response.league.paused=false;owner=null;await c.onlineAction72('medical_upgrade92',{});assert.equal(sent.length,6);
 owner='trainer';reply={ok:false};await c.onlineAction72('ticket',{ticket:30});assert.equal(sent.length,7);assert.equal(views.length,6);
 assert(!Object.hasOwn(response,'market_finance112'));console.log('PASS official V112: legacy market, offers, legends, stadium, tickets and medical actions; contextual and lock guards; no fabricated capability; server mock only.');
})().catch(e=>{console.error(e);process.exitCode=1});
