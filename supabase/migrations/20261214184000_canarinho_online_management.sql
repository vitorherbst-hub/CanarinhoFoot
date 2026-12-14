
-- Staged after notifications. Do not deploy before consolidated release.
create table canarinho_online.finance_entries(id bigint generated always as identity primary key,league uuid not null references canarinho_online.leagues on delete cascade,club int not null,kind text not null,amount int not null,balance int not null,created_at timestamptz not null default clock_timestamp());
create index finance_entries_club on canarinho_online.finance_entries(league,club,id desc);
create table canarinho_online.transfer_history(id bigint generated always as identity primary key,league uuid not null references canarinho_online.leagues on delete cascade,buyer int not null,seller int not null,athlete uuid not null,player_name text not null,price int not null,created_at timestamptz not null default clock_timestamp());
create index transfer_history_league on canarinho_online.transfer_history(league,id desc);
create table canarinho_online.bug_reports(id bigint generated always as identity primary key,league uuid not null references canarinho_online.leagues on delete cascade,reporter uuid not null references auth.users(id) on delete cascade,club int not null,category text not null check(category in ('bug','suggestion','balance')),description text not null check(length(description) between 10 and 1500),sector text not null,season int not null,round int not null,created_at timestamptz not null default clock_timestamp());
create index bug_reports_league on canarinho_online.bug_reports(league,id desc);
create table canarinho_online.round_audit(id bigint generated always as identity primary key,league uuid not null references canarinho_online.leagues on delete cascade,season int not null,round int not null,action text not null,created_at timestamptz not null default clock_timestamp());
create index round_audit_league on canarinho_online.round_audit(league,id desc);
alter table canarinho_online.finance_entries enable row level security;
alter table canarinho_online.transfer_history enable row level security;
alter table canarinho_online.bug_reports enable row level security;
alter table canarinho_online.round_audit enable row level security;
revoke all on canarinho_online.finance_entries,canarinho_online.transfer_history,canarinho_online.bug_reports,canarinho_online.round_audit from public,anon,authenticated;
-- Do not fabricate transactions before activation: opening balance only.
insert into canarinho_online.finance_entries(league,club,kind,amount,balance) select league,club,'opening',cash,cash from canarinho_online.teams;
create function canarinho_online.finance_capture() returns trigger language plpgsql set search_path='' as $$
declare k text;delta int;
begin
 if tg_op='INSERT' then insert into canarinho_online.finance_entries(league,club,kind,amount,balance) values(new.league,new.club,'opening',new.cash,new.cash);return new;end if;
 delta:=new.cash-old.cash;if delta=0 then return new;end if;
 k:=coalesce(nullif(current_setting('canarinho.finance_kind',true),''),'adjustment');
 if k='transfer' then k:=case when delta<0 then 'purchase' else 'sale' end;end if;
 insert into canarinho_online.finance_entries(league,club,kind,amount,balance) values(new.league,new.club,k,delta,new.cash);return new;
end;$$;
create trigger online_finance_capture after insert or update of cash on canarinho_online.teams for each row execute function canarinho_online.finance_capture();
create function canarinho_online.audit_round_start() returns trigger language plpgsql set search_path='' as $$ begin insert into canarinho_online.round_audit(league,season,round,action) values(new.league,new.season,new.round,'started');return new;end;$$;
create trigger online_audit_round_start after insert on canarinho_online.live_rounds for each row execute function canarinho_online.audit_round_start();
create function canarinho_online.audit_round_finish() returns trigger language plpgsql set search_path='' as $$
begin
 if old.state='running' and (new.round<>old.round or new.season<>old.season or new.state='finished') then insert into canarinho_online.round_audit(league,season,round,action) values(old.id,old.season,old.round,'finished');end if;return new;
end;$$;
create trigger online_audit_round_finish after update of round,season,state on canarinho_online.leagues for each row execute function canarinho_online.audit_round_finish();
CREATE OR REPLACE FUNCTION canarinho_online.transfer_player(lid uuid, b integer, s integer, aid uuid, amount integer)
 RETURNS boolean
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare p canarinho_online.players%rowtype;slot int;
begin
 select * into p from canarinho_online.players where league=lid and club=s and athlete_id=aid;
 if not found or p.ends is not null or b=s or amount<100 or (select cash from canarinho_online.teams where league=lid and club=b)<amount or (select count(*) from canarinho_online.players where league=lid and club=s)<=18 or (select count(*) from canarinho_online.players where league=lid and club=s and pos=p.pos)<=(case when p.pos='GOL' then 1 else 4 end) or (select count(*) from canarinho_online.players where league=lid and club=b)>=30 then return false;end if;
 select i into slot from generate_series(1,40) i where not exists(select 1 from canarinho_online.players where league=lid and club=b and num=i) order by i limit 1;
 if slot is null then return false;end if;
 update canarinho_online.players set club=b,num=slot where athlete_id=aid and league=lid;
 perform set_config('canarinho.finance_kind','transfer',true);
 update canarinho_online.teams set cash=cash+case when club=b then -amount else amount end,lineup=case when club=s then array_remove(lineup,p.num) else lineup end where league=lid and club in(b,s);
 perform set_config('canarinho.finance_kind','',true);
 insert into canarinho_online.transfer_history(league,buyer,seller,athlete,player_name,price) values(lid,b,s,aid,p.name,amount);
 update canarinho_online.offers set status='cancelled' where league=lid and athlete=aid and status='pending';
 perform canarinho_online.notify(lid,b,'buy','Contratação concluída',p.name||' chegou ao clube por R$ '||(amount*1000::bigint)::text||'.','Mercado');
 perform canarinho_online.notify(lid,s,'sell','Venda concluída',p.name||' foi transferido por R$ '||(amount*1000::bigint)::text||'.','Mercado');
 return true;
end;$function$;
CREATE OR REPLACE FUNCTION canarinho_online.api(action text, d jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;t canarinho_online.teams%rowtype;c int;nm text;k text;duration interval;cost int;n int;xi int[];current_time_ timestamptz:=clock_timestamp();p canarinho_online.players%rowtype; sn int; o canarinho_online.offers%rowtype; aid uuid; amount int;
begin
 if u is null or not exists(select 1 from auth.users where id=u) then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 if d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Dados inválidos.');end if;
 if action='list' then return jsonb_build_object('ok',true,'leagues',coalesce((select jsonb_agg(jsonb_build_object('id',l2.id,'name',l2.name,'state',l2.state,'round',l2.round,'total',38,'season',l2.season,'club',t2.club,'host',l2.host=u,'paused',l2.paused_at is not null)) from canarinho_online.leagues l2 join canarinho_online.teams t2 on t2.league=l2.id where t2.uid=u),'[]'::jsonb));end if;
 if action in ('create','join') then
  perform pg_advisory_xact_lock(hashtextextended(u::text,701));
  c:=(d->>'club')::int;if c is null or c not between 0 and 19 then return jsonb_build_object('ok',false,'message','Escolha um clube.');end if;
  if action='create' then
   nm:=trim(d->>'name');if nm is null or length(nm) not between 3 and 40 then return jsonb_build_object('ok',false,'message','Nome inválido.');end if;
   select id into lid from canarinho_online.leagues where host=u and state<>'finished' order by created_at desc limit 1;
   if found then return jsonb_build_object('ok',true,'id',lid,'existing',true);end if;
   insert into canarinho_online.leagues(host,name) values(u,nm) returning id into lid;
   insert into canarinho_online.teams(league,club) select lid,i from generate_series(0,19) i;
   insert into canarinho_online.players(league,club,num,name,pos,skill,potential)
   select lid,i,j,canarinho_online.fictional_name(i,j),case when j<=2 then 'GOL' when j<=8 then 'DEF' when j<=14 then 'MEI' else 'ATA' end, 68+(j*7+i*3)%13,84+(j+i)%9 from generate_series(0,19) i cross join generate_series(1,22) j;
  else
   select * into l from canarinho_online.leagues where code=upper(trim(d->>'code')) for update;
   if not found or l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Convite inválido ou liga iniciada.');end if;
   lid:=l.id;
   if exists(select 1 from canarinho_online.teams where league=lid and uid=u) then return jsonb_build_object('ok',true,'id',lid);end if;
   if (select count(*) from canarinho_online.teams where league=lid and uid is not null)>=4 then return jsonb_build_object('ok',false,'message','Quatro vagas humanas ocupadas.');end if;
  end if;
  update canarinho_online.teams set uid=u where league=lid and club=c and uid is null;
  if not found then return jsonb_build_object('ok',false,'message','Clube ocupado.');end if;
  return jsonb_build_object('ok',true,'id',lid);
 end if;
 lid:=(d->>'id')::uuid;select * into l from canarinho_online.leagues where id=lid for update;
 if not found then return jsonb_build_object('ok',false,'message','Liga não encontrada.');end if;
 select * into t from canarinho_online.teams where league=lid and uid=u;
 if not found then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 current_time_:=clock_timestamp();
 if action in ('pause','resume') then
  if l.host<>u or l.state<>'running' then return jsonb_build_object('ok',false,'message','Somente o administrador pode pausar ou retomar uma liga em andamento.');end if;
  if action='pause' then
   if exists(select 1 from canarinho_online.live_rounds where league=lid and season=l.season and round=l.round) then return jsonb_build_object('ok',false,'message','Rodada ao vivo: pause após o encerramento.');end if;
   if l.paused_at is null then
    perform canarinho_online.complete_training(lid,least(current_time_,l.due-interval '30 min'));
    update canarinho_online.leagues set paused_at=current_time_ where id=lid;
    insert into canarinho_online.admin_events(league,actor,action,created_at) values(lid,u,'pause',current_time_);
   end if;
  elsif l.paused_at is not null then
   update canarinho_online.players set ends=ends+(current_time_-l.paused_at) where league=lid and ends is not null;
   update canarinho_online.teams set stadium_end=stadium_end+(current_time_-l.paused_at) where league=lid and stadium_end is not null;
   update canarinho_online.leagues set paused_at=null,due=greatest(l.due,(((current_time_ at time zone 'America/Sao_Paulo')::date+case when (current_time_ at time zone 'America/Sao_Paulo')::time<time '19:00' then 0 else 1 end)+time '20:00') at time zone 'America/Sao_Paulo') where id=lid;
   insert into canarinho_online.admin_events(league,actor,action,created_at) values(lid,u,'resume',current_time_);
  end if;
  return jsonb_build_object('ok',true);
 end if;
 if action='start' then
  if l.host<>u or l.state<>'lobby' or (select count(*) from canarinho_online.teams where league=lid and uid is not null)<2 then return jsonb_build_object('ok',false,'message','Somente o organizador, com pelo menos dois humanos, pode iniciar.');end if;
  perform canarinho_online.make_fixtures(lid,1);
  update canarinho_online.leagues set state='running',due=(((current_time_ at time zone 'America/Sao_Paulo')::date+case when (current_time_ at time zone 'America/Sao_Paulo')::time<time '19:00' then 0 else 1 end)+time '20:00') at time zone 'America/Sao_Paulo' where id=lid;
  return jsonb_build_object('ok',true);
 end if;
 if l.paused_at is null then
  update canarinho_online.teams set seats=seats+stadium_add,stadium_end=null,stadium_add=0 where league=lid and stadium_end<=case when l.state='running' then least(current_time_,l.due-interval '30 min') else current_time_ end;
  select * into t from canarinho_online.teams where league=lid and uid=u;
 end if;
 if action='view' then
  if l.paused_at is null then perform canarinho_online.complete_training(lid,case when l.state='running' then least(current_time_,l.due-interval '30 min') else current_time_ end);end if;
  return jsonb_build_object('ok',true,'league',jsonb_build_object('id',l.id,'name',l.name,'code',l.code,'state',l.state,'round',l.round,'total',38,'season',l.season,'capacity',4,'host',l.host=u,'club',t.club,'tactic',t.tactic,'lineup',t.lineup,'cash',t.cash,'prepared',coalesce(t.prepared_season=l.season and t.prepared_round=l.round,false),'seats',t.seats,'ticket',t.ticket,'stadium_end',t.stadium_end,'stadium_add',t.stadium_add,'due',l.due,'cutoff',l.due-interval '30 min','server_time',current_time_,'paused',l.paused_at is not null,'paused_at',l.paused_at,'locked',l.state<>'running' or l.paused_at is not null or current_time_>=l.due-interval '30 min'),
  'members',(select jsonb_agg(to_jsonb(q) order by q.points desc,q.gf-q.ga desc,q.gf desc,q.club) from (select te.club,coalesce(pr.alias,case when te.uid is null then 'IA' else 'Treinador' end) alias,te.uid is not null human,count(f.hg)::int played,coalesce(sum(case when f.hg is null then 0 when (f.home=te.club and f.hg>f.ag) or (f.away=te.club and f.ag>f.hg) then 3 when f.hg=f.ag then 1 else 0 end),0) points,count(*) filter(where (f.home=te.club and f.hg>f.ag) or (f.away=te.club and f.ag>f.hg)) wins,count(*) filter(where f.hg=f.ag) draws,count(*) filter(where (f.home=te.club and f.hg<f.ag) or (f.away=te.club and f.ag<f.hg)) losses,coalesce(sum(case when f.home=te.club then f.hg else f.ag end),0) gf,coalesce(sum(case when f.home=te.club then f.ag else f.hg end),0) ga from canarinho_online.teams te left join canarinho_mp.profiles pr on pr.uid=te.uid left join canarinho_online.matches f on f.league=te.league and f.season=l.season and (f.home=te.club or f.away=te.club) where te.league=lid group by te.club,te.uid,pr.alias) q),
  'matches',coalesce((select jsonb_agg(to_jsonb(f) order by f.season,f.round,f.home) from canarinho_online.matches f where f.league=lid and ((f.season=l.season and f.round between greatest(1,l.round-2) and l.round+1) or (l.season=2 and l.round<=2 and f.season=1 and f.round=38))),'[]'::jsonb),
  'players',(select jsonb_agg(to_jsonb(p2)-'league'-'club' order by p2.num) from canarinho_online.players p2 where p2.league=lid and p2.club=t.club),
  'scorers',coalesce((select jsonb_agg(to_jsonb(q) order by q.goals desc,q.name) from (select e.athlete,e.player_name name,count(*) goals from canarinho_online.events e join canarinho_online.matches m using(league,season,round,home) where e.league=lid and e.season=l.season and e.kind='goal' and m.hg is not null group by e.athlete,e.player_name order by goals desc limit 50) q),'[]'::jsonb),
  'live', (select jsonb_build_object('started',lr.started,'minute',least(90,greatest(0,floor(extract(epoch from current_time_-lr.started)/20)::int)), 'events',coalesce((select jsonb_agg(to_jsonb(e)-'league' order by e.minute,e.id) from canarinho_online.events e where e.league=lid and e.season=l.season and e.round=l.round and e.minute<=least(90,greatest(0,floor(extract(epoch from current_time_-lr.started)/20)::int))),'[]'::jsonb)) from canarinho_online.live_rounds lr where lr.league=lid and lr.season=l.season and lr.round=l.round and l.state='running'),
  'market',coalesce((select jsonb_agg(to_jsonb(q)) from (select p2.athlete_id,p2.club,p2.name,p2.pos,p2.skill,p2.potential,p2.ends,te.uid is not null human,greatest(100,p2.skill*p2.skill/10) price from canarinho_online.players p2 join canarinho_online.teams te using(league,club) where p2.league=lid and p2.club<>t.club order by p2.club,p2.num) q),'[]'::jsonb),
  'offers',coalesce((select jsonb_agg(to_jsonb(o2)||jsonb_build_object('name',p2.name) order by o2.created_at desc) from canarinho_online.offers o2 left join canarinho_online.players p2 on p2.athlete_id=o2.athlete where o2.league=lid and (o2.buyer=t.club or o2.seller=t.club) and o2.status='pending'),'[]'::jsonb));
 end if;
 if action='leave' then
  if l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Liga já iniciada.');end if;
  if l.host=u then if (select count(*) from canarinho_online.teams where league=lid and uid is not null)>1 then return jsonb_build_object('ok',false,'message','Há outros treinadores na sala.');end if;delete from canarinho_online.leagues where id=lid;
  else update canarinho_online.teams set uid=null where league=lid and club=t.club;end if;
  return jsonb_build_object('ok',true);
 end if;
 if l.paused_at is not null then return jsonb_build_object('ok',false,'message','Liga pausada pelo administrador.');end if;
 if l.state<>'running' or current_time_>=l.due-interval '30 min' then return jsonb_build_object('ok',false,'message','Gestão bloqueada. Aguarde a rodada das 20h.');end if;
 if (d->>'round')::int is distinct from l.round or (d->>'season')::int is distinct from l.season then return jsonb_build_object('ok',false,'message','Rodada alterada. Atualize.');end if;
 perform canarinho_online.complete_training(lid,current_time_);
 if action='stadium' then
  if t.stadium_end is not null then return jsonb_build_object('ok',false,'message','Obra em andamento.');end if;
  if t.cash<900 or t.seats>=80000 then return jsonb_build_object('ok',false,'message','Caixa insuficiente ou capacidade máxima.');end if;
  perform set_config('canarinho.finance_kind','stadium',true);
  update canarinho_online.teams set cash=cash-900,stadium_add=least(2500,80000-seats),stadium_end=current_time_+interval '24 hours' where league=lid and club=t.club;
  perform set_config('canarinho.finance_kind','',true);
  return jsonb_build_object('ok',true);
 elsif action='ticket' then
  n:=(d->>'ticket')::int;if n is null or n not in(10,20,30,40,50) then return jsonb_build_object('ok',false,'message','Preço inválido.');end if;
  update canarinho_online.teams set ticket=n where league=lid and club=t.club;return jsonb_build_object('ok',true);
 elsif action='offer' then
  aid:=(d->>'athlete')::uuid;amount:=(d->>'price')::int;
  select * into p from canarinho_online.players where league=lid and athlete_id=aid;
  if not found or p.club=t.club or p.ends is not null or amount is null or amount not between 100 and 100000 or t.cash<amount then return jsonb_build_object('ok',false,'message','Proposta inválida ou caixa insuficiente.');end if;
  if (select uid is null from canarinho_online.teams where league=lid and club=p.club) then
   if amount<greatest(100,p.skill*p.skill/10) or not canarinho_online.transfer_player(lid,t.club,p.club,aid,amount) then return jsonb_build_object('ok',false,'message','IA recusou: valor ou elenco indisponível.');end if;
  else
   if exists(select 1 from canarinho_online.offers where league=lid and buyer=t.club and athlete=aid and status='pending') then return jsonb_build_object('ok',false,'message','Já existe proposta pendente.');end if;
   insert into canarinho_online.offers(league,buyer,seller,athlete,price) values(lid,t.club,p.club,aid,amount);
  end if;return jsonb_build_object('ok',true);
 elsif action='offer_reply' then
  select * into o from canarinho_online.offers where league=lid and id=(d->>'offer')::uuid and status='pending';
  if not found or (o.seller<>t.club and o.buyer<>t.club) then return jsonb_build_object('ok',false,'message','Proposta indisponível.');end if;
  k:=d->>'decision';
  if k='accept' and o.seller=t.club then
   if not canarinho_online.transfer_player(lid,o.buyer,o.seller,o.athlete,o.price) then return jsonb_build_object('ok',false,'message','Transferência indisponível: caixa, treino ou tamanho do elenco.');end if;
   update canarinho_online.offers set status='accepted' where id=o.id;
  elsif k='reject' and o.seller=t.club then update canarinho_online.offers set status='rejected' where id=o.id;
  elsif k='cancel' and o.buyer=t.club then update canarinho_online.offers set status='cancelled' where id=o.id;
  else return jsonb_build_object('ok',false,'message','Operação não autorizada.');end if;
  return jsonb_build_object('ok',true);
 elsif action='tactic' then
  k:=d->>'tactic';if k is null or k not in ('balanced','attack','defense','counter') then return jsonb_build_object('ok',false,'message','Tática inválida.');end if;
  select array_agg(x::int) into xi from jsonb_array_elements_text(d->'lineup') x;
  if coalesce(cardinality(xi),0)<>11 or (select count(distinct x) from unnest(xi) x)<>11 or (select count(*) from canarinho_online.players where league=lid and club=t.club and num=any(xi) and (ends is null or ends<=l.due-interval '30 min'))<>11 or (select count(*) from canarinho_online.players where league=lid and club=t.club and num=any(xi) and pos='GOL')<>1 then return jsonb_build_object('ok',false,'message','Escolha 11 atletas distintos, incluindo um goleiro, disponíveis até 19h30.');end if;
  update canarinho_online.teams set tactic=k,lineup=xi,prepared_season=l.season,prepared_round=l.round where league=lid and club=t.club;return jsonb_build_object('ok',true);
 elsif action='train' then
  n:=(d->>'player')::int;k:=d->>'kind';
  case k when 'recovery' then duration:=interval '30 min';cost:=35;when 'technical' then duration:=interval '1 hour';cost:=60;when 'tactical' then duration:=interval '2 hours';cost:=90;when 'intensive' then duration:=interval '4 hours';cost:=140;else return jsonb_build_object('ok',false,'message','Treino inválido.');end case;
  select * into p from canarinho_online.players where league=lid and club=t.club and num=n;
  if not found or p.ends is not null or (select count(*) from canarinho_online.players where league=lid and club=t.club and ends is not null)>=3 or t.cash<cost then return jsonb_build_object('ok',false,'message','Atleta indisponível, três vagas ocupadas ou caixa insuficiente.');end if;
  if n=any(t.lineup) and current_time_+duration>l.due-interval '30 min' then return jsonb_build_object('ok',false,'message','Esse titular não estará disponível no fechamento. Altere a escalação antes.');end if;
  update canarinho_online.players set training=k,ends=current_time_+duration where league=lid and club=t.club and num=n;
  perform set_config('canarinho.finance_kind','training',true);
  update canarinho_online.teams set cash=cash-cost where league=lid and club=t.club;perform set_config('canarinho.finance_kind','',true);return jsonb_build_object('ok',true);
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range or check_violation or not_null_violation then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$function$
;
CREATE OR REPLACE FUNCTION canarinho_online.simulate_due()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare l canarinho_online.leagues%rowtype; f record; ht text;at text;h numeric;a numeric;hp numeric;ap numeric;v_hg int;v_ag int;k int;done int:=0;pr record;mi int;side int;prob numeric;ev text;
begin
 for l in select * from canarinho_online.leagues where state='running' and paused_at is null and due<=clock_timestamp() order by due for update skip locked loop
  perform canarinho_online.complete_training(l.id,l.due-interval '30 min');
  update canarinho_online.teams set seats=seats+stadium_add,stadium_end=null,stadium_add=0 where league=l.id and stadium_end<=l.due-interval '30 min';
  if not exists(select 1 from canarinho_online.live_rounds where league=l.id and season=l.season and round=l.round) then
   perform canarinho_online.auto_lineup(l.id,l.due-interval '30 min');
   insert into canarinho_online.live_rounds values(l.id,l.season,l.round,l.due);
  for f in select * from canarinho_online.matches m where m.league=l.id and m.season=l.season and m.round=l.round and m.hg is null loop
   select tactic into ht from canarinho_online.teams where league=l.id and club=f.home;
   select tactic into at from canarinho_online.teams where league=l.id and club=f.away;
   h:=canarinho_online.power(l.id,f.home,l.due-interval '30 min');a:=canarinho_online.power(l.id,f.away,l.due-interval '30 min');
   hp:=greatest(.06,least(.55,.24+(h-a)/180+case ht when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when at='attack' then .06 else -.015 end else 0 end-case at when 'defense' then .04 else 0 end));
   ap:=greatest(.06,least(.55,.21+(a-h)/180+case at when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when ht='attack' then .06 else -.015 end else 0 end-case ht when 'defense' then .04 else 0 end));
   for side in 0..1 loop
    prob:=case side when 0 then hp else ap end;
    for k in 1..6 loop
     mi:=least(90,1+(k-1)*15+floor(random()*15)::int);
     ev:=case when random()<prob then 'goal' when random()<.55 then 'save' else 'chance' end;
     select p.athlete_id,p.name into pr from canarinho_online.players p join canarinho_online.teams t using(league,club) where p.league=l.id and p.club=case side when 0 then f.home else f.away end and p.num=any(t.lineup) and p.pos<>'GOL' order by random()*case p.pos when 'ATA' then 2.5 when 'MEI' then 1.4 else .6 end desc limit 1;
     if found then insert into canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) values(l.id,l.season,l.round,f.home,case side when 0 then f.home else f.away end,mi,ev,pr.athlete_id,pr.name);end if;
    end loop;
   end loop;
  end loop;
  end if;
  if clock_timestamp()<l.due+interval '30 min' then continue;end if;
  for f in select * from canarinho_online.matches m where m.league=l.id and m.season=l.season and m.round=l.round and m.hg is null loop
   select count(*) filter(where club=f.home),count(*) filter(where club=f.away) into v_hg,v_ag from canarinho_online.events where league=l.id and season=l.season and round=l.round and home=f.home and kind='goal';
   update canarinho_online.matches m set hg=v_hg,ag=v_ag where m.league=l.id and m.season=l.season and m.round=l.round and m.home=f.home;
   perform set_config('canarinho.finance_kind','match_income',true);
   update canarinho_online.teams set cash=cash+case when club=f.home then greatest(150,round(seats*least(.85,1.1-ticket*.012)*ticket/1000.0)::int) else 200 end where league=l.id and club in(f.home,f.away);
   perform set_config('canarinho.finance_kind','win_bonus',true);
   update canarinho_online.teams set cash=cash+120 where league=l.id and ((club=f.home and v_hg>v_ag) or (club=f.away and v_ag>v_hg));
   perform set_config('canarinho.finance_kind','match_expense',true);
   update canarinho_online.teams set cash=cash-180 where league=l.id and club in(f.home,f.away);
   perform set_config('canarinho.finance_kind','',true);
  end loop;
  update canarinho_online.players p set fit=greatest(25,p.fit-case when p.num=any(t.lineup) then 5 else 0 end) from canarinho_online.teams t where p.league=l.id and p.league=t.league and p.club=t.club and (p.ends is null or p.ends<=l.due-interval '30 min');
  update canarinho_online.players set fit=least(100,fit+7) where league=l.id and (ends is null or ends<=l.due-interval '30 min');
  if l.round=38 and l.season=2 then update canarinho_online.leagues set state='finished',due=null where id=l.id;
  elsif l.round=38 then perform canarinho_online.make_fixtures(l.id,2);update canarinho_online.leagues set season=2,round=1,due=l.due+interval '1 day' where id=l.id;
  else update canarinho_online.leagues set round=l.round+1,due=l.due+interval '1 day' where id=l.id;end if;
  done:=done+1;
 end loop;
 return done;
end;$function$
;
create function canarinho_online.management_api(act text,d jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;t canarinho_online.teams%rowtype;txt text;cat text;sec text;since_ timestamptz:=clock_timestamp()-interval '24 hours';income bigint;expense bigint;prev_rank int;now_rank int;
begin
 if u is null or d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 lid:=(d->>'id')::uuid;select * into l from canarinho_online.leagues where id=lid;
 if not found then return jsonb_build_object('ok',false,'message','Liga não encontrada.');end if;
 select * into t from canarinho_online.teams where league=lid and uid=u;
 if not found then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 if act='report_bug' then
  txt:=trim(coalesce(d->>'description',''));cat:=d->>'category';sec:=left(coalesce(d->>'sector','Início'),40);
  if length(txt)<10 or length(txt)>1500 or cat is null or cat not in ('bug','suggestion','balance') then return jsonb_build_object('ok',false,'message','Descreva o relato (10 a 1500 caracteres).');end if;
  perform pg_advisory_xact_lock(hashtextextended(u::text,751));
  if (select count(*) from canarinho_online.bug_reports where reporter=u and created_at>clock_timestamp()-interval '1 hour')>=10 then return jsonb_build_object('ok',false,'message','Limite de relatos por hora.');end if;
  insert into canarinho_online.bug_reports(league,reporter,club,category,description,sector,season,round) values(lid,u,t.club,cat,txt,sec,l.season,l.round);return jsonb_build_object('ok',true);
 elsif act='finance_history' then
  return jsonb_build_object('ok',true,'balance',t.cash,'entries',coalesce((select jsonb_agg(to_jsonb(q) order by q.id desc) from (select id,kind,amount,balance,created_at from canarinho_online.finance_entries where league=lid and club=t.club order by id desc limit 100) q),'[]'::jsonb));
 elsif act='transfer_history' then
  return jsonb_build_object('ok',true,'transfers',coalesce((select jsonb_agg(to_jsonb(q) order by q.id desc) from (select id,buyer,seller,player_name,price,created_at from canarinho_online.transfer_history where league=lid order by id desc limit 100) q),'[]'::jsonb));
 elsif act='admin_log' then
  if l.host<>u then return jsonb_build_object('ok',false,'message','Acesso exclusivo do administrador.');end if;
  return jsonb_build_object('ok',true,'round',l.round,'season',l.season,'state',l.state,'paused',l.paused_at is not null,'due',l.due,'rounds',coalesce((select jsonb_agg(to_jsonb(q) order by q.id desc) from (select id,season,round,action,created_at from canarinho_online.round_audit where league=lid order by id desc limit 50) q),'[]'::jsonb),'admin',coalesce((select jsonb_agg(to_jsonb(q) order by q.id desc) from (select id,action,created_at from canarinho_online.admin_events where league=lid order by id desc limit 50) q),'[]'::jsonb),'reports',coalesce((select jsonb_agg(to_jsonb(q) order by q.id desc) from (select id,club,category,description,sector,season,round,created_at from canarinho_online.bug_reports where league=lid order by id desc limit 100) q),'[]'::jsonb));
 elsif act='daily_summary' then
  select coalesce(sum(amount) filter(where amount>0),0),coalesce(-sum(amount) filter(where amount<0),0) into income,expense from canarinho_online.finance_entries where league=lid and club=t.club and kind<>'opening' and created_at>=since_;
  -- Compute positions from confirmed results only, with the same tiebreakers as the standings.
  with cuts as(select false prior union all select true), rankings as (
   select cut.prior,te.club,row_number() over(partition by cut.prior order by coalesce(sum(case when m.hg is null then 0 when (m.home=te.club and m.hg>m.ag) or (m.away=te.club and m.ag>m.hg) then 3 when m.hg=m.ag then 1 else 0 end),0) desc,coalesce(sum(case when m.home=te.club then m.hg-m.ag else m.ag-m.hg end),0) desc,coalesce(sum(case when m.home=te.club then m.hg else m.ag end),0) desc,te.club) rank
   from cuts cut cross join canarinho_online.teams te left join (select m0.*,lr.started from canarinho_online.matches m0 left join canarinho_online.live_rounds lr using(league,season,round) where m0.league=lid and m0.season=l.season and m0.hg is not null) m on (m.home=te.club or m.away=te.club) and (not cut.prior or m.started is null or m.started+interval '30 minutes'<since_) where te.league=lid group by cut.prior,te.club)
  select max(rank) filter(where prior),max(rank) filter(where not prior) into prev_rank,now_rank from rankings where club=t.club;
  return jsonb_build_object('ok',true,'income',income,'expense',expense,'balance',t.cash,'rank',now_rank,'previous_rank',prev_rank,'since',since_,'tracked_since',(select min(created_at) from canarinho_online.finance_entries where league=lid and club=t.club),'next_match',(select to_jsonb(q) from (select home,away,season,round from canarinho_online.matches where league=lid and season=l.season and round=l.round and (home=t.club or away=t.club) and hg is null limit 1) q),'last_match',(select to_jsonb(q) from (select home,away,hg,ag,season,round from canarinho_online.matches where league=lid and hg is not null and (home=t.club or away=t.club) order by season desc,round desc limit 1) q),'training_count',(select count(*) from canarinho_online.notifications where league=lid and recipient=u and kind='training' and created_at>=since_),'offers_count',(select count(*) from canarinho_online.offers where league=lid and seller=t.club and created_at>=since_),'new_notices',(select count(*) from canarinho_online.notifications where league=lid and recipient=u and read_at is null));
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$$;
revoke all on function canarinho_online.finance_capture(),canarinho_online.audit_round_start(),canarinho_online.audit_round_finish(),canarinho_online.management_api(text,jsonb),canarinho_online.transfer_player(uuid,int,int,uuid,int),canarinho_online.simulate_due(),canarinho_online.api(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.management_api(text,jsonb),canarinho_online.api(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb) returns jsonb language sql security invoker set search_path='' as $$
 select case when p_action in ('beta_finance_history','beta_transfer_history','beta_report_bug','beta_admin_log','beta_daily_summary') then canarinho_online.management_api(substr(p_action,6),p_data) when p_action in ('beta_notifications','beta_notification_read','beta_notifications_read') then canarinho_online.notification_api(substr(p_action,6),p_data) when left(p_action,5)='beta_' then canarinho_online.api(substr(p_action,6),p_data) else canarinho_mp.run(p_action,p_data) end
$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
