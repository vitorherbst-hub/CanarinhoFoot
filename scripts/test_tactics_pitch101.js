const assert=require('node:assert/strict'),fs=require('node:fs'),vm=require('node:vm');
const h=fs.readFileSync('app/src/main/assets/index.html','utf8');
const helper=h.split('/* BEGIN TACTICS_PITCH_101 */')[1].split('/* END TACTICS_PITCH_101 */')[0];
const pitch=h.slice(h.indexOf('function pitch21('),h.indexOf('/* BEGIN TACTICS_PITCH_101 */'));
const players=Array.from({length:11},(_,i)=>({name:i===0?'Goleiro <A>':'Jogador '+i,fit:90,skill:80,pos:i===0?'GOL':i<=4?'DEF':i<=8?'MEI':'ATA'}));
let event={},line=players.map((_,i)=>i),roles=Object.fromEntries(players.map((p,i)=>[i,p.pos]));
const s={players,line:line.slice(),formation:'4-4-2'},c={s,m:null,upcoming23:()=>event,lineupPlan23:()=>({line,roles}),esc:v=>String(v).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')};
vm.createContext(c);vm.runInContext(h.split('/* BEGIN SPORT_RULES_107 */')[1].split('/* END SPORT_RULES_107 */')[0]+h.split('/* BEGIN TACTICS_CORE_112 */')[1].split('/* END TACTICS_CORE_112 */')[0]+h.split('/* BEGIN SHARED_UI_102 */')[1].split('/* END SHARED_UI_102 */')[0]+pitch+helper,c);
let before=JSON.stringify(s),out=c.careerTacticsPitch101();assert(out.includes('class="pitch21 '));assert(out.includes('Goleiro &lt;A&gt;'));assert.equal((out.match(/class="pitch-player"/g)||[]).length,11);assert(out.includes('11/11 titulares'));assert(out.includes('4-4-2'));assert.equal(JSON.stringify(s),before);
for(const [formation,counts] of [['4-3-3',[1,4,3,3]],['3-5-2',[1,3,5,2]],['4-2-3-1',[1,4,5,1]],['5-3-2',[1,5,3,2]]]){s.formation=formation;roles=Object.fromEntries(['GOL','DEF','MEI','ATA'].flatMap((p,i)=>Array(counts[i]).fill(p)).map((p,i)=>[i,p]));out=c.careerTacticsPitch101();assert(out.includes(formation));assert.equal((out.match(/class="pitch-player"/g)||[]).length,11)}
line=[0,2,99,null];out=c.careerTacticsPitch101();assert(out.includes('2/11 titulares'));assert.equal((out.match(/class="pitch-player"/g)||[]).length,2);
event=null;assert(c.careerTacticsPitch101().includes('11/11 titulares'));
assert(h.includes("if(card)b.prepend(card)"));assert(h.includes('uiPitch102({formation:form,entries})'));assert(h.includes("e.slotMode==='career'?'careerChooseSlot104':'onlineChooseSlot72'"));assert(h.includes('onlineLineupList86(r,ids,editing)'));console.log('PASS V101: campo Carreira com nomes, formação, vagas e estado preservado; campo e lista Online mantidos');
