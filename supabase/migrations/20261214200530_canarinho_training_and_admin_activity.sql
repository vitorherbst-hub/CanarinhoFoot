-- Training clarity: stage with the corresponding Android UI. Do not deploy separately.
-- Preserve existing durations, charges, league state, and active camps; new XP rules apply at completion.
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
  if k='recovery' and p.fit>=100 then return jsonb_build_object('ok',false,'message','O físico do atleta já está em 100%. Nenhuma cobrança realizada.');end if;
  if k<>'recovery' and p.skill>=p.potential then return jsonb_build_object('ok',false,'message','O atleta já atingiu seu potencial máximo. Nenhuma cobrança realizada.');end if;
  if n=any(t.lineup) and current_time_+duration>l.due-interval '30 min' then return jsonb_build_object('ok',false,'message','Esse titular não estará disponível no fechamento. Altere a escalação antes.');end if;
  update canarinho_online.players set training=k,ends=current_time_+duration where league=lid and club=t.club and num=n;
  perform set_config('canarinho.finance_kind','training',true);
  update canarinho_online.teams set cash=cash-cost where league=lid and club=t.club;perform set_config('canarinho.finance_kind','',true);return jsonb_build_object('ok',true);
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range or check_violation or not_null_violation then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$function$;

CREATE OR REPLACE FUNCTION canarinho_online.complete_training(lid uuid, at_time timestamp with time zone)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
 update canarinho_online.players p set
 fit=case when training='recovery' then least(100,fit+20) else fit end,
 skill=least(potential,skill+case when training<>'recovery' then (xp+case training when 'intensive' then 3 when 'tactical' then 2 else 1 end)/5 else 0 end),
 xp=case when training='recovery' then xp else (xp+case training when 'intensive' then 3 when 'tactical' then 2 else 1 end)%5 end,training=null,ends=null
 where league=lid and ends<=at_time;
$function$;

-- Release v57: user authorized pre-round update; no league reset.
create table canarinho_online.activity_daily (
 league uuid not null references canarinho_online.leagues(id) on delete cascade,
 uid uuid not null, day date not null, last_seen timestamptz not null,
 visits integer not null default 1 check(visits>=1),
 seconds_active integer not null default 0 check(seconds_active>=0),
 primary key(league,uid,day)
);
create table canarinho_online.lineup_confirmations (
 id bigint generated always as identity primary key,
 league uuid not null references canarinho_online.leagues(id) on delete cascade,
 club integer not null, season integer not null, round integer not null,
 created_at timestamptz not null default clock_timestamp()
);
create index lineup_confirmations_league_time on canarinho_online.lineup_confirmations(league,created_at desc);
alter table canarinho_online.activity_daily enable row level security;
alter table canarinho_online.lineup_confirmations enable row level security;
revoke all on canarinho_online.activity_daily,canarinho_online.lineup_confirmations from public,anon,authenticated;
create function canarinho_online.capture_lineup_confirmation() returns trigger
language plpgsql set search_path='' as $$
begin
 if auth.uid() is not null and new.uid=auth.uid()
 and new.prepared_season is not null and new.prepared_round is not null
 and exists(select 1 from canarinho_online.leagues l where l.id=new.league and l.season=new.prepared_season and l.round=new.prepared_round and l.state='running') then
  insert into canarinho_online.lineup_confirmations(league,club,season,round) values(new.league,new.club,new.prepared_season,new.prepared_round);
 end if;
 return new;
end;$$;
create trigger online_activity_lineup after update of prepared_season,prepared_round on canarinho_online.teams
for each row execute function canarinho_online.capture_lineup_confirmation();
revoke all on function canarinho_online.capture_lineup_confirmation() from public,anon,authenticated;
create function canarinho_online.activity_api(act text,d jsonb) returns jsonb
language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;
 now_ timestamptz:=clock_timestamp();today date:=(now_ at time zone 'America/Sao_Paulo')::date;
begin
 if u is null or d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 lid:=(d->>'id')::uuid;
 select * into l from canarinho_online.leagues where id=lid;
 if not found or not exists(select 1 from canarinho_online.teams t where t.league=lid and t.uid=u) then return jsonb_build_object('ok',false,'message','Liga indisponível.');end if;
 if act='heartbeat' then
  insert into canarinho_online.activity_daily as a(league,uid,day,last_seen) values(lid,u,today,now_)
  on conflict(league,uid,day) do update set
   visits=a.visits+case when excluded.last_seen-a.last_seen>interval '90 seconds' then 1 else 0 end,
   seconds_active=a.seconds_active+case when excluded.last_seen-a.last_seen<=interval '75 seconds' then least(30,greatest(0,floor(extract(epoch from excluded.last_seen-a.last_seen))::int)) else 0 end,
   last_seen=excluded.last_seen
  where excluded.last_seen-a.last_seen>=interval '15 seconds';
  delete from canarinho_online.activity_daily where league=lid and uid=u and day<today-90;
  return jsonb_build_object('ok',true);
 elsif act='admin_activity' then
  if l.host<>u then return jsonb_build_object('ok',false,'message','Acesso exclusivo do administrador.');end if;
  return jsonb_build_object('ok',true,'server_time',now_,'season',l.season,'round',l.round,
   'coaches',coalesce((select jsonb_agg(to_jsonb(q) order by q.club) from (
    select t.club,coalesce(pr.alias,'Treinador') alias,
    coalesce(t.prepared_season=l.season and t.prepared_round=l.round,false) prepared,
    (select max(a.last_seen) from canarinho_online.activity_daily a where a.league=lid and a.uid=t.uid) last_seen,
    coalesce((select max(a.last_seen)>=now_-interval '90 seconds' from canarinho_online.activity_daily a where a.league=lid and a.uid=t.uid),false) present,
    coalesce((select a.visits from canarinho_online.activity_daily a where a.league=lid and a.uid=t.uid and a.day=today),0) visits_today,
    coalesce((select a.seconds_active from canarinho_online.activity_daily a where a.league=lid and a.uid=t.uid and a.day=today),0) seconds_today,
    (select count(*) from canarinho_online.players p where p.league=lid and p.club=t.club and p.ends is not null) active_training,
    (select count(*) from canarinho_online.finance_entries f where f.league=lid and f.club=t.club and f.kind='training') training_total,
    (select count(*) from canarinho_online.transfer_history h where h.league=lid and h.buyer=t.club) buys,
    (select count(*) from canarinho_online.transfer_history h where h.league=lid and h.seller=t.club) sales,
    (select count(*) from canarinho_online.sponsor_contracts s where s.league=lid and s.club=t.club and s.season=l.season and not s.automatic) sponsors,
    (t.stadium_end is not null) stadium_in_progress,
    (select count(*) from canarinho_online.finance_entries f where f.league=lid and f.club=t.club and f.kind='stadium') stadium_projects,
    (select count(*) from canarinho_online.bug_reports b where b.league=lid and b.reporter=t.uid) reports,
    (select count(*) from canarinho_online.notifications n where n.league=lid and n.recipient=t.uid and n.read_at is not null) notices_read,
    coalesce((select jsonb_agg(jsonb_build_object('day',a.day,'visits',a.visits,'seconds',a.seconds_active) order by a.day desc) from canarinho_online.activity_daily a where a.league=lid and a.uid=t.uid and a.day>=today-6),'[]'::jsonb) recent_days
    from canarinho_online.teams t left join canarinho_mp.profiles pr on pr.uid=t.uid where t.league=lid and t.uid is not null
   ) q),'[]'::jsonb),
   'activity',coalesce((select jsonb_agg(to_jsonb(x) order by x.created_at desc) from (
    select e.club,e.kind,e.created_at from (
     select f.club,f.kind,f.created_at from canarinho_online.finance_entries f where f.league=lid and f.kind in ('training','stadium')
     union all select h.buyer,'buy',h.created_at from canarinho_online.transfer_history h where h.league=lid
     union all select h.seller,'sell',h.created_at from canarinho_online.transfer_history h where h.league=lid
     union all select s.club,'sponsor',min(s.created_at) from canarinho_online.sponsor_contracts s where s.league=lid and not s.automatic group by s.club,s.season
     union all select c.club,'lineup',c.created_at from canarinho_online.lineup_confirmations c where c.league=lid
     union all select b.club,'report',b.created_at from canarinho_online.bug_reports b where b.league=lid
     union all select t.club,'training_done',n.created_at from canarinho_online.notifications n join canarinho_online.teams t on t.league=n.league and t.uid=n.recipient where n.league=lid and n.kind='training'
    ) e join canarinho_online.teams t on t.league=lid and t.club=e.club and t.uid is not null
    order by e.created_at desc limit 60
   ) x),'[]'::jsonb));
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$$;
revoke all on function canarinho_online.activity_api(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.activity_api(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb) returns jsonb language sql security invoker set search_path='' as $$
 select case when p_action in ('beta_heartbeat','beta_admin_activity') then canarinho_online.activity_api(substr(p_action,6),p_data)
 when p_action in ('beta_sponsor_view','beta_sponsor_sign') then canarinho_online.sponsor_api(substr(p_action,6),p_data)
 when p_action in ('beta_finance_history','beta_transfer_history','beta_report_bug','beta_admin_log','beta_daily_summary') then canarinho_online.management_api(substr(p_action,6),p_data)
 when p_action in ('beta_notifications','beta_notification_read','beta_notifications_read') then canarinho_online.notification_api(substr(p_action,6),p_data)
 when left(p_action,5)='beta_' then canarinho_online.api(substr(p_action,6),p_data) else canarinho_mp.run(p_action,p_data) end
$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
