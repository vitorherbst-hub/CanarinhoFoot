const assert=require('node:assert/strict');
function activityDuration79(seconds){const n=Math.max(0,Math.floor(Number(seconds)||0));return Math.floor(n/60)+' min '+String(n%60).padStart(2,'0')+' s'}
function activityDate79(value){if(!value)return 'Sem registro';const d=new Date(value);return Number.isFinite(d.getTime())?d.toLocaleString('pt-BR',{timeZone:'America/Sao_Paulo',day:'2-digit',month:'2-digit',hour:'2-digit',minute:'2-digit'}):'Sem registro'}
function activityLabel79(k){return ({training:'Contratou treinamento',training_done:'Treinamento concluído',stadium:'Iniciou obra no estádio',buy:'Comprou jogador',sell:'Vendeu jogador',sponsor:'Confirmou patrocínio',lineup:'Confirmou escalação',report:'Enviou relato'})[k]||'Atividade'}

assert.equal(activityDuration79(65),'1 min 05 s');
assert.equal(activityDate79(null),'Sem registro');
assert.equal(activityLabel79('lineup'),'Confirmou escalação');
assert.equal(activityLabel79('<script>'),'Atividade');
