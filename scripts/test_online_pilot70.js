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
for(const op of ['profile','beta_list','beta_create','beta_join','beta_view','beta_leave','beta_start','beta_tactic','beta_train','beta_pause','beta_resume','beta_stadium','beta_ticket','beta_offer','beta_offer_reply','beta_notifications','beta_notification_read','beta_notifications_read','beta_finance_history','beta_transfer_history','beta_report_bug','beta_admin_log','beta_daily_summary']) assert(allowed.includes(op),'Android rejects '+op);
assert(!allowed.includes('beta_advance'),'Manual round advancement must remain blocked');
console.log('PASS: Android allows all pilot RPC actions');

assert(code.includes('Fechar inscrições e iniciar liga'));assert(code.includes('onlineStartPoll71(id)'));assert(code.includes("l.paused?'resume':'pause'"));

const layout=html.split('/* BEGIN ONLINE_LAYOUT_72 */')[1].split('/* END ONLINE_LAYOUT_72 */')[0];assert(layout.includes('online-pitch72'));assert(layout.includes('online-dock72'));assert(layout.includes("onlineAction72('tactic'"));assert(layout.includes('onlinePending72'));const pure=layout.slice(layout.indexOf('const onlineForms72'),layout.indexOf('function onlineTile72'));vm.runInNewContext(pure+';const ps=onlinePositions72.flatMap((pos,i)=>Array.from({length:[2,6,6,8][i]},(_,j)=>({pos,num:i*10+j+1,skill:80-j,ends:null})));const ids=onlineArrange72(ps,[],"4-3-3",{cutoff:new Date().toISOString()});if(ids.length!==11||new Set(ids).size!==11||onlineFormation72(ps,ids)!=="4-3-3")throw Error("formation");');console.log('PASS: online visual layout and formation selection');

const features=html.split('/* BEGIN ONLINE_FEATURES_73 */')[1].split('/* END ONLINE_FEATURES_73 */')[0];const scoreFn=features.slice(features.indexOf('function onlineScores73'),features.indexOf('function onlineLiveHTML73'));vm.runInNewContext(scoreFn+`;const v=onlineScores73([{home:0,away:1}],[{home:0,club:1,kind:'goal'},{home:0,club:0,kind:'chance'}]);if(v[0].liveHome!==0||v[0].liveAway!==1)throw Error('live score')`);assert(features.includes('onlineMarket73'));assert(features.includes('onlineStadium73'));assert(features.includes('onlineScorers73'));console.log('PASS: live scoreboard, scorer, market and stadium views');

const notices=html.split('/* BEGIN ONLINE_NOTIFICATIONS_74 */')[1].split('/* END ONLINE_NOTIFICATIONS_74 */')[0];assert(notices.includes('online-bell74'));assert(notices.includes('notification_read'));assert(notices.includes('notifications_read'));const badgeFn=notices.slice(notices.indexOf('function onlineNoticeBadge74'),notices.indexOf('function onlineNoticeStop74'));vm.runInNewContext(badgeFn+";if(onlineNoticeBadge74(3)!=='3'||onlineNoticeBadge74(100)!=='99+')throw Error('badge')");console.log('PASS: notification badge, read actions and Android allowlist');

const management=html.split('/* BEGIN ONLINE_MANAGEMENT_75 */')[1].split('/* END ONLINE_MANAGEMENT_75 */')[0];const mgPure=management.slice(management.indexOf('function onlineCashTotals75'),management.indexOf('function onlineSyncDraw75'));vm.runInNewContext(mgPure+";const totals=onlineCashTotals75([{kind:'opening',amount:8000},{kind:'sale',amount:500},{kind:'purchase',amount:-300}]);if(totals.income!==500||totals.expense!==300||onlineSyncLabel75(100,90,false,0)!=='Sincronizado')throw Error('management');");console.log('PASS: financial totals and sync status');
