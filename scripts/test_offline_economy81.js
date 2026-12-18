const assert=require('node:assert/strict'),fs=require('node:fs');
const html=fs.readFileSync('app/src/main/assets/index.html','utf8');
function extract(name){const begin=html.indexOf('function '+name+'(');assert(begin>=0,name);const p=html.indexOf('{',begin);let depth=1,i=p+1;while(depth&&i<html.length){if(html[i]==='{')depth++;if(html[i]==='}')depth--;i++}return html.slice(begin,i)}
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const skills=[92,99,94,99,95,93,94,88,99,89,90,88,94,94,99,99,92,87,97,99,99,93,90,94,99,90,99,99,90,95,89,98,99,92,91];
const legends=[12,21,23,29,31,32,34];
let s={club:3,players:skills.map((skill,i)=>({skill,legend:legends.includes(i)}))};let div='A',base=65000;
const division=()=>div,stadiumData31=()=>({base});
let rows={},period={lastRound:-1};const cash64=(kind,n)=>{rows[kind]=(rows[kind]||0)+n},account64=()=>period;
const logic=new Function('s','clamp','division','stadiumData31','cash64','account64',['salary64','payroll64','media64','wageRound64','admin64','matchOperatingCost83','matchSupport83','visitor81','homeMinimum83','winBonus26','operating64','matchFinance81'].map(extract).join('\n')+'\nreturn {salary64,payroll64,media64,wageRound64,visitor81,homeMinimum83,matchOperatingCost83,operating64,matchFinance81}')(s,clamp,division,stadiumData31,cash64,account64);
const {salary64,wageRound64,media64,visitor81,homeMinimum83,matchOperatingCost83,operating64,matchFinance81}=logic;
const wage=wageRound64();assert(wage>=1200&&wage<=1350,wage);assert.equal(media64(),850);assert.equal(visitor81({id:'liga'}),1950);assert.equal(visitor81({id:'cdb'}),1455);assert(salary64({skill:99})>salary64({skill:85}));assert(salary64({skill:99})<140);
function play(home,e={id:'liga'},gross=1920){rows={};period={lastRound:-1};s.round=1;operating64({a:home?s.club:4},e,{gross,revenue:home?gross:visitor81(e)},false);return {net:Object.values(rows).reduce((a,b)=>a+b,0),rows:{...rows}}}
const h=play(true),a1=play(false),home=h.net,away=a1.net;
assert(Math.abs(home-2000)<100,home);assert(Math.abs(away-1000)<100,away);assert.equal(home-away,1000);assert.equal(h.rows['Operação e viagens'],-205);assert.equal(a1.rows['Operação e viagens'],-455);assert.equal(h.rows['Cota de mandante'],780);
assert.equal(play(true,{id:'cdb'}).net,2000);assert.equal(play(false,{id:'cdb'}).net,1000);assert(play(true,{id:'liga'},3200).net>home);
assert((home+away)*19>55000&&(home+away)*19<60000);
const prior=s.players;s.players=Array.from({length:22},()=>({skill:75}));base=18000;assert(wageRound64()<600);assert(media64()>=700);div='B';assert(media64()>=330&&media64()<=450);assert.equal(visitor81({id:'liga'}),1950);assert(play(false).net>0);s.players=Array.from({length:120},()=>({skill:99,legend:true}));div='A';base=65000;assert(play(false).net>=100);assert(play(true).net>play(false).net);s.players=prior;
const a=matchFinance81({TV:100},{TV:950,Salarios:-wage},10000,10850-wage,2032,3,37,'Liga','5 × 2');assert.equal(a.net,850-wage);assert.equal(a.income,850);assert.equal(a.expense,wage);assert.equal(a.rows.length,2);
assert(html.includes('revenue:g.a===s.club?gross:visitor81(e)'));assert(html.includes('p.lastRound>=s.round'));assert(html.includes('s._lastFinance81=matchFinance81'));
console.log({wage,home,away,projected:(home+away)*19});
