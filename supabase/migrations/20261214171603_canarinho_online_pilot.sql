
create extension if not exists pg_cron;
create schema canarinho_online;
revoke all on schema canarinho_online from public,anon,authenticated;
grant usage on schema canarinho_online to authenticated;
create table canarinho_online.leagues(
 id uuid primary key default gen_random_uuid(),host uuid not null references auth.users(id),name text not null check(length(name) between 3 and 40),
 code text unique not null default upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)),state text not null default 'lobby' check(state in ('lobby','running','finished')),
 season int not null default 1,round int not null default 1,due timestamptz,created_at timestamptz default now()
);
create table canarinho_online.teams(
 league uuid references canarinho_online.leagues(id) on delete cascade,club int check(club between 0 and 19),uid uuid references auth.users(id),
 tactic text not null default 'balanced' check(tactic in ('balanced','attack','defense','counter')),lineup int[] not null default array[1,3,4,5,6,9,10,11,12,15,16],
 cash int not null default 8000,primary key(league,club),unique(league,uid)
);
create table canarinho_online.players(
 league uuid,club int,num int check(num between 1 and 22),name text not null,pos text not null,skill int not null check(skill between 45 and 95),potential int not null check(potential between 45 and 95),xp int not null default 0,fit int not null default 100 check(fit between 0 and 100),
 training text,ends timestamptz,primary key(league,club,num),foreign key(league,club) references canarinho_online.teams on delete cascade
);
create table canarinho_online.matches(
 league uuid references canarinho_online.leagues on delete cascade,season int,round int,home int,away int,hg int,ag int,
 primary key(league,season,round,home),unique(league,season,round,away),check(home<>away),check((hg is null)=(ag is null))
);
alter table canarinho_online.leagues enable row level security;
alter table canarinho_online.teams enable row level security;
alter table canarinho_online.players enable row level security;
alter table canarinho_online.matches enable row level security;
revoke all on all tables in schema canarinho_online from public,anon,authenticated;
create function canarinho_online.complete_training(lid uuid, at_time timestamptz) returns void language sql set search_path='' as $$
 update canarinho_online.players p set
 fit=case when training='recovery' then least(100,fit+20) else fit end,
 skill=least(potential,skill+case when training<>'recovery' then (xp+case training when 'intensive' then 2 else 1 end)/5 else 0 end),
 xp=case when training='recovery' then xp else (xp+case training when 'intensive' then 2 else 1 end)%5 end,training=null,ends=null
 where league=lid and ends<=at_time;
$$;
create function canarinho_online.make_fixtures(lid uuid,sn int) returns void language plpgsql set search_path='' as $$
declare a int[]:=array(select generate_series(0,19));r int;j int;x int;y int;tmp int;
begin
 for r in 1..19 loop
  for j in 1..10 loop
   x:=a[j];y:=a[21-j];if (r+j)%2=0 then tmp:=x;x:=y;y:=tmp;end if;
   insert into canarinho_online.matches(league,season,round,home,away) values(lid,sn,r,x,y),(lid,sn,r+19,y,x);
  end loop;
  a:=array_prepend(a[1],array_prepend(a[20],a[2:19]));
 end loop;
end;$$;
create function canarinho_online.power(lid uuid,team int,cutoff timestamptz) returns numeric language sql stable set search_path='' as $$
 select coalesce(sum(p.skill*(0.7+p.fit*0.003))/11,65) from canarinho_online.players p join canarinho_online.teams t using(league,club)
 where p.league=lid and p.club=team and p.num=any(t.lineup) and (p.ends is null or p.ends<=cutoff);
$$;
create function canarinho_online.simulate_due() returns int language plpgsql set search_path='' as $$
declare l canarinho_online.leagues%rowtype; f record; ht text;at text;h numeric;a numeric;hp numeric;ap numeric;hg int;ag int;k int;done int:=0;
begin
 for l in select * from canarinho_online.leagues where state='running' and due<=clock_timestamp() order by due for update skip locked loop
  perform canarinho_online.complete_training(l.id,l.due-interval '30 min');
  for f in select * from canarinho_online.matches where league=l.id and season=l.season and round=l.round and hg is null loop
   select tactic into ht from canarinho_online.teams where league=l.id and club=f.home;
   select tactic into at from canarinho_online.teams where league=l.id and club=f.away;
   h:=canarinho_online.power(l.id,f.home,l.due-interval '30 min');a:=canarinho_online.power(l.id,f.away,l.due-interval '30 min');
   hp:=greatest(.06,least(.55,.24+(h-a)/180+case ht when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when at='attack' then .06 else -.015 end else 0 end-case at when 'defense' then .04 else 0 end));
   ap:=greatest(.06,least(.55,.21+(a-h)/180+case at when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when ht='attack' then .06 else -.015 end else 0 end-case ht when 'defense' then .04 else 0 end));
   hg:=0;ag:=0;for k in 1..6 loop if random()<hp then hg:=hg+1;end if;if random()<ap then ag:=ag+1;end if;end loop;
   update canarinho_online.matches m set hg=simulate_due.hg,ag=simulate_due.ag where m.league=l.id and m.season=l.season and m.round=l.round and m.home=f.home;
   update canarinho_online.teams set cash=cash+case when club=f.home then 350 else 200 end+case when (club=f.home and hg>ag) or (club=f.away and ag>hg) then 120 else 0 end-180 where league=l.id and club in(f.home,f.away);
  end loop;
  update canarinho_online.players p set fit=greatest(25,fit-case when p.num=any(t.lineup) then 5 else -0 end) from canarinho_online.teams t where p.league=l.id and p.league=t.league and p.club=t.club and (p.ends is null or p.ends<=l.due-interval '30 min');
  update canarinho_online.players set fit=least(100,fit+7) where league=l.id and (ends is null or ends<=l.due-interval '30 min');
  if l.round=38 and l.season=2 then update canarinho_online.leagues set state='finished',due=null where id=l.id;
  elsif l.round=38 then perform canarinho_online.make_fixtures(l.id,2);update canarinho_online.leagues set season=2,round=1,due=l.due+interval '1 day' where id=l.id;
  else update canarinho_online.leagues set round=l.round+1,due=l.due+interval '1 day' where id=l.id;end if;
  done:=done+1;
 end loop;
 return done;
end;$$;
create function canarinho_online.api(action text,d jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;t canarinho_online.teams%rowtype;c int;nm text;k text;duration interval;cost int;n int;xi int[];current_time_ timestamptz:=clock_timestamp();p canarinho_online.players%rowtype; sn int;
begin
 if u is null or not exists(select 1 from auth.users where id=u) then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 if d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Dados inválidos.');end if;
 if action='list' then return jsonb_build_object('ok',true,'leagues',coalesce((select jsonb_agg(jsonb_build_object('id',l2.id,'name',l2.name,'state',l2.state,'round',l2.round,'total',38,'season',l2.season,'club',t2.club,'host',l2.host=u)) from canarinho_online.leagues l2 join canarinho_online.teams t2 on t2.league=l2.id where t2.uid=u),'[]'::jsonb));end if;
 if action in ('create','join') then
  perform pg_advisory_xact_lock(hashtextextended(u::text,701));
  c:=(d->>'club')::int;if c is null or c not between 0 and 19 then return jsonb_build_object('ok',false,'message','Escolha um clube.');end if;
  if action='create' then
   nm:=trim(d->>'name');if nm is null or length(nm) not between 3 and 40 then return jsonb_build_object('ok',false,'message','Nome inválido.');end if;
   if exists(select 1 from canarinho_online.leagues where host=u and state<>'finished') then return jsonb_build_object('ok',false,'message','Você já organiza uma liga ativa.');end if;
   insert into canarinho_online.leagues(host,name) values(u,nm) returning id into lid;
   insert into canarinho_online.teams(league,club) select lid,i from generate_series(0,19) i;
   insert into canarinho_online.players(league,club,num,name,pos,skill,potential)
   select lid,i,j,'Atleta '||j,case when j<=2 then 'GOL' when j<=8 then 'DEF' when j<=14 then 'MEI' else 'ATA' end, 68+(j*7+i*3)%13,84+(j+i)%9 from generate_series(0,19) i cross join generate_series(1,22) j;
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
 if action='start' then
  if l.host<>u or l.state<>'lobby' or (select count(*) from canarinho_online.teams where league=lid and uid is not null)<2 then return jsonb_build_object('ok',false,'message','Somente o organizador, com pelo menos dois humanos, pode iniciar.');end if;
  perform canarinho_online.make_fixtures(lid,1);
  update canarinho_online.leagues set state='running',due=(((current_time_ at time zone 'America/Sao_Paulo')::date+1)+time '20:00') at time zone 'America/Sao_Paulo' where id=lid;
  return jsonb_build_object('ok',true);
 end if;
 if action='view' then
  perform canarinho_online.complete_training(lid,case when l.state='running' then least(current_time_,l.due-interval '30 min') else current_time_ end);
  return jsonb_build_object('ok',true,'league',jsonb_build_object('id',l.id,'name',l.name,'code',l.code,'state',l.state,'round',l.round,'total',38,'season',l.season,'capacity',4,'host',l.host=u,'club',t.club,'tactic',t.tactic,'lineup',t.lineup,'cash',t.cash,'due',l.due,'cutoff',l.due-interval '30 min','server_time',current_time_,'locked',l.state<>'running' or current_time_>=l.due-interval '30 min'),
  'members',(select jsonb_agg(to_jsonb(q) order by q.points desc,q.gf-q.ga desc,q.gf desc,q.club) from (select te.club,coalesce(pr.alias,case when te.uid is null then 'IA' else 'Treinador' end) alias,te.uid is not null human,count(f.hg)::int played,coalesce(sum(case when f.hg is null then 0 when (f.home=te.club and f.hg>f.ag) or (f.away=te.club and f.ag>f.hg) then 3 when f.hg=f.ag then 1 else 0 end),0) points,count(*) filter(where (f.home=te.club and f.hg>f.ag) or (f.away=te.club and f.ag>f.hg)) wins,count(*) filter(where f.hg=f.ag) draws,count(*) filter(where (f.home=te.club and f.hg<f.ag) or (f.away=te.club and f.ag<f.hg)) losses,coalesce(sum(case when f.home=te.club then f.hg else f.ag end),0) gf,coalesce(sum(case when f.home=te.club then f.ag else f.hg end),0) ga from canarinho_online.teams te left join canarinho_mp.profiles pr on pr.uid=te.uid left join canarinho_online.matches f on f.league=te.league and f.season=l.season and (f.home=te.club or f.away=te.club) where te.league=lid group by te.club,te.uid,pr.alias) q),
  'matches',coalesce((select jsonb_agg(to_jsonb(f) order by f.season,f.round,f.home) from canarinho_online.matches f where f.league=lid and ((f.season=l.season and f.round between greatest(1,l.round-2) and l.round+1) or (l.season=2 and l.round<=2 and f.season=1 and f.round=38))),'[]'::jsonb),
  'players',(select jsonb_agg(to_jsonb(p2)-'league'-'club' order by p2.num) from canarinho_online.players p2 where p2.league=lid and p2.club=t.club));
 end if;
 if action='leave' then
  if l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Liga já iniciada.');end if;
  if l.host=u then if (select count(*) from canarinho_online.teams where league=lid and uid is not null)>1 then return jsonb_build_object('ok',false,'message','Há outros treinadores na sala.');end if;delete from canarinho_online.leagues where id=lid;
  else update canarinho_online.teams set uid=null where league=lid and club=t.club;end if;
  return jsonb_build_object('ok',true);
 end if;
 if l.state<>'running' or current_time_>=l.due-interval '30 min' then return jsonb_build_object('ok',false,'message','Gestão bloqueada. Aguarde a rodada das 20h.');end if;
 if (d->>'round')::int is distinct from l.round or (d->>'season')::int is distinct from l.season then return jsonb_build_object('ok',false,'message','Rodada alterada. Atualize.');end if;
 perform canarinho_online.complete_training(lid,current_time_);
 if action='tactic' then
  k:=d->>'tactic';if k is null or k not in ('balanced','attack','defense','counter') then return jsonb_build_object('ok',false,'message','Tática inválida.');end if;
  select array_agg(x::int) into xi from jsonb_array_elements_text(d->'lineup') x;
  if coalesce(cardinality(xi),0)<>11 or (select count(distinct x) from unnest(xi) x)<>11 or (select count(*) from canarinho_online.players where league=lid and club=t.club and num=any(xi) and (ends is null or ends<=l.due-interval '30 min'))<>11 or (select count(*) from canarinho_online.players where league=lid and club=t.club and num=any(xi) and pos='GOL')<>1 then return jsonb_build_object('ok',false,'message','Escolha 11 atletas distintos, incluindo um goleiro, disponíveis até 19h30.');end if;
  update canarinho_online.teams set tactic=k,lineup=xi where league=lid and club=t.club;return jsonb_build_object('ok',true);
 elsif action='train' then
  n:=(d->>'player')::int;k:=d->>'kind';
  case k when 'recovery' then duration:=interval '30 min';cost:=35;when 'technical' then duration:=interval '1 hour';cost:=60;when 'tactical' then duration:=interval '2 hours';cost:=90;when 'intensive' then duration:=interval '4 hours';cost:=140;else return jsonb_build_object('ok',false,'message','Treino inválido.');end case;
  select * into p from canarinho_online.players where league=lid and club=t.club and num=n;
  if not found or p.ends is not null or (select count(*) from canarinho_online.players where league=lid and club=t.club and ends is not null)>=3 or t.cash<cost then return jsonb_build_object('ok',false,'message','Atleta indisponível, três vagas ocupadas ou caixa insuficiente.');end if;
  if n=any(t.lineup) and current_time_+duration>l.due-interval '30 min' then return jsonb_build_object('ok',false,'message','Esse titular não estará disponível no fechamento. Altere a escalação antes.');end if;
  update canarinho_online.players set training=k,ends=current_time_+duration where league=lid and club=t.club and num=n;
  update canarinho_online.teams set cash=cash-cost where league=lid and club=t.club;return jsonb_build_object('ok',true);
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range or check_violation or not_null_violation then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$$;
revoke all on all functions in schema canarinho_online from public,anon,authenticated;
grant execute on function canarinho_online.api(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb)
returns jsonb language sql security invoker set search_path='' as $$select case when left(p_action,5)='beta_' then canarinho_online.api(substr(p_action,6),p_data) else canarinho_mp.run(p_action,p_data) end$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
select cron.schedule('canarinho-online-pilot','*/5 * * * *','select canarinho_online.simulate_due()');

