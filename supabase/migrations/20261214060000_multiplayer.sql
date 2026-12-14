begin;
create schema if not exists canarinho_mp;
revoke all on schema canarinho_mp from public,anon,authenticated;
grant usage on schema canarinho_mp to authenticated;
create table canarinho_mp.profiles(
 uid uuid primary key references auth.users(id) on delete cascade,
 alias text not null check(char_length(alias) between 2 and 24),
 ranked boolean not null default false
);
create table canarinho_mp.leagues(
 id uuid primary key default gen_random_uuid(),
 host uuid not null references auth.users(id) on delete cascade,
 name text not null check(char_length(name) between 3 and 40),
 code text not null unique default upper(substr(replace(gen_random_uuid()::text,'-',''),1,12)),
 state text not null default 'lobby' check(state in ('lobby','running','finished')),
 capacity int not null check(capacity between 2 and 20),
 round int not null default 0,
 total int not null default 0,
 created_at timestamptz not null default now()
);
create table canarinho_mp.members(
 league uuid not null references canarinho_mp.leagues(id) on delete cascade,
 uid uuid not null references auth.users(id) on delete cascade,
 club int not null check(club between 0 and 19),
 tactic text not null default 'balanced' check(tactic in ('balanced','attack','defense','counter')),
 ready boolean not null default false,
 points int not null default 0, played int not null default 0, wins int not null default 0,
 draws int not null default 0, losses int not null default 0, gf int not null default 0, ga int not null default 0,
 primary key(league,uid),unique(league,club)
);
create index members_uid_idx on canarinho_mp.members(uid);
create table canarinho_mp.matches(
 league uuid not null references canarinho_mp.leagues(id) on delete cascade,
 round int not null, home int not null, away int not null,
 hg int, ag int,
 primary key(league,round,home,away),
 check(home<>away),check((hg is null)=(ag is null))
);
alter table canarinho_mp.profiles enable row level security;
alter table canarinho_mp.leagues enable row level security;
alter table canarinho_mp.members enable row level security;
alter table canarinho_mp.matches enable row level security;
revoke all on all tables in schema canarinho_mp from public,anon,authenticated;

-- Private, narrowly scoped entrypoint: every action checks authenticated ownership or membership.
create or replace function canarinho_mp.run(p_action text,p_data jsonb)
returns jsonb language plpgsql security definer set search_path='' as $$
declare
 u uuid:=auth.uid(); lid uuid; l canarinho_mp.leagues%rowtype; me canarinho_mp.members%rowtype;
 nm text; alias_name text; cap int; c int; t text; cnt int; n int; r int; j int;
 arrangement int[]; a int; b int; tmp int; fx record; ht text; at text;
 hp double precision; ap double precision; hscore int; ascore int; k int; expected int;
begin
 if u is null or not exists(select 1 from auth.users where id=u) then return jsonb_build_object('ok',false,'message','Entre na sua conta.');end if;
 if p_data is null or jsonb_typeof(p_data)<>'object' then return jsonb_build_object('ok',false,'message','Dados inválidos.');end if;
 if p_action='profile' then
  if p_data ? 'alias' then
   alias_name:=trim(p_data->>'alias');
   if alias_name is null or char_length(alias_name) not between 2 and 24 then return jsonb_build_object('ok',false,'message','Apelido: 2 a 24 caracteres.');end if;
   insert into canarinho_mp.profiles(uid,alias,ranked) values(u,alias_name,coalesce((p_data->>'ranked')::boolean,false))
   on conflict(uid) do update set alias=excluded.alias,ranked=excluded.ranked;
  end if;
  return jsonb_build_object('ok',true,'profile',(select jsonb_build_object('alias',p.alias,'ranked',p.ranked) from canarinho_mp.profiles p where p.uid=u));
 end if;
 if p_action='list' then
  return jsonb_build_object('ok',true,'leagues',coalesce((select jsonb_agg(jsonb_build_object('id',q.id,'name',q.name,'state',q.state,'round',q.round,'total',q.total,'club',q.club,'host',q.host=u) order by q.created_at desc) from (select le.*,m.club from canarinho_mp.leagues le join canarinho_mp.members m on m.league=le.id where m.uid=u order by le.created_at desc limit 30) q),'[]'::jsonb));
 end if;
 if p_action='ranking' then
  return jsonb_build_object('ok',true,'ranking',coalesce((select jsonb_agg(to_jsonb(q) order by q.titles desc,q.points desc,q.wins desc,q.alias) from (
   select p.alias,coalesce(sum(m.points),0) points,coalesce(sum(m.wins),0) wins,coalesce(sum(m.played),0) played,
   count(*) filter(where le.state='finished' and not exists(select 1 from canarinho_mp.members rival where rival.league=m.league and (rival.points,rival.gf-rival.ga,rival.gf,-rival.club)>(m.points,m.gf-m.ga,m.gf,-m.club))) titles
   from canarinho_mp.profiles p join canarinho_mp.members m on m.uid=p.uid join canarinho_mp.leagues le on le.id=m.league
   where p.ranked and m.played>0 group by p.uid,p.alias order by titles desc,points desc,wins desc,p.alias limit 100
  ) q),'[]'::jsonb));
 end if;
 if p_action in ('create','join') then
  perform pg_advisory_xact_lock(hashtextextended(u::text,600));
  if not exists(select 1 from canarinho_mp.profiles where uid=u) then return jsonb_build_object('ok',false,'message','Crie seu apelido no perfil primeiro.');end if;
  c:=(p_data->>'club')::int;
  if c is null or c not between 0 and 19 then return jsonb_build_object('ok',false,'message','Escolha um clube.');end if;
  if (select count(*) from canarinho_mp.members m join canarinho_mp.leagues le on le.id=m.league where m.uid=u and le.state<>'finished')>=10 then return jsonb_build_object('ok',false,'message','Limite de 10 ligas ativas por conta.');end if;
  if p_action='create' then
   nm:=trim(p_data->>'name');cap:=(p_data->>'capacity')::int;
   if nm is null or char_length(nm) not between 3 and 40 or cap is null or cap not between 2 and 20 then return jsonb_build_object('ok',false,'message','Nome ou número de clubes inválido.');end if;
   insert into canarinho_mp.leagues(host,name,capacity) values(u,nm,cap) returning id into lid;
   insert into canarinho_mp.members(league,uid,club) values(lid,u,c);
  else
   select * into l from canarinho_mp.leagues where code=upper(trim(p_data->>'code')) for update;
   if not found then return jsonb_build_object('ok',false,'message','Convite não encontrado.');end if;
   lid:=l.id;
   if exists(select 1 from canarinho_mp.members where league=lid and uid=u) then return jsonb_build_object('ok',true,'id',lid);end if;
   if l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Esta liga já começou.');end if;
   if (select count(*) from canarinho_mp.members where league=lid)>=l.capacity then return jsonb_build_object('ok',false,'message','Liga cheia.');end if;
   if exists(select 1 from canarinho_mp.members where league=lid and club=c) then return jsonb_build_object('ok',false,'message','Este clube já foi escolhido. Tente outro.');end if;
   insert into canarinho_mp.members(league,uid,club) values(lid,u,c);
  end if;
  return jsonb_build_object('ok',true,'id',lid);
 end if;
 if p_action not in ('view','leave','start','tactic','advance') then return jsonb_build_object('ok',false,'message','Ação inválida.');end if;
 lid:=(p_data->>'id')::uuid;
 select * into l from canarinho_mp.leagues where id=lid for update;
 if not found then return jsonb_build_object('ok',false,'message','Liga não encontrada.');end if;
 select * into me from canarinho_mp.members where league=lid and uid=u;
 if not found then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 if p_action='view' then
  return jsonb_build_object('ok',true,'league',jsonb_build_object('id',l.id,'name',l.name,'code',l.code,'state',l.state,'round',l.round,'total',l.total,'capacity',l.capacity,'host',l.host=u,'club',me.club,'tactic',me.tactic,'ready',me.ready),
  'members',coalesce((select jsonb_agg(jsonb_build_object('club',m.club,'alias',p.alias,'ready',m.ready,'points',m.points,'played',m.played,'wins',m.wins,'draws',m.draws,'losses',m.losses,'gf',m.gf,'ga',m.ga) order by m.points desc,(m.gf-m.ga) desc,m.gf desc,m.club) from canarinho_mp.members m join canarinho_mp.profiles p on p.uid=m.uid where m.league=lid),'[]'::jsonb),
  'matches',coalesce((select jsonb_agg(to_jsonb(q) order by q.round,q.home) from (select f.round,f.home,f.away,f.hg,f.ag from canarinho_mp.matches f where f.league=lid and f.round between greatest(1,l.round-2) and l.round+1 order by f.round,f.home) q),'[]'::jsonb));
 end if;
 if p_action='leave' then
  if l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Não é possível sair após o início.');end if;
  if l.host=u then
   if (select count(*) from canarinho_mp.members where league=lid)>1 then return jsonb_build_object('ok',false,'message','O organizador só pode encerrar uma sala vazia.');end if;
   delete from canarinho_mp.leagues where id=lid;
  else delete from canarinho_mp.members where league=lid and uid=u;end if;
  return jsonb_build_object('ok',true);
 end if;
 if p_action='start' then
  if l.host<>u or l.state<>'lobby' then return jsonb_build_object('ok',false,'message','Somente o organizador pode iniciar uma sala aberta.');end if;
  select array_agg(club order by club),count(*) into arrangement,cnt from canarinho_mp.members where league=lid;
  if cnt<2 then return jsonb_build_object('ok',false,'message','Convide pelo menos mais um treinador.');end if;
  if cnt%2=1 then arrangement:=array_append(arrangement,-1);end if;
  n:=array_length(arrangement,1);
  for r in 1..(n-1) loop
   for j in 1..(n/2) loop
    a:=arrangement[j];b:=arrangement[n-j+1];
    if a>=0 and b>=0 then
     if (r+j)%2=0 then tmp:=a;a:=b;b:=tmp;end if;
     insert into canarinho_mp.matches(league,round,home,away) values(lid,r,a,b),(lid,r+n-1,b,a);
    end if;
   end loop;
   arrangement:=array_prepend(arrangement[1],array_prepend(arrangement[n],arrangement[2:n-1]));
  end loop;
  update canarinho_mp.leagues set state='running',round=1,total=2*(n-1) where id=lid;
  return jsonb_build_object('ok',true);
 end if;
 if l.state<>'running' then return jsonb_build_object('ok',false,'message','Liga não está em andamento.');end if;
 expected:=(p_data->>'round')::int;
 if expected is distinct from l.round then return jsonb_build_object('ok',false,'message','A rodada mudou. Atualize a tela.');end if;
 if p_action='tactic' then
  t:=p_data->>'tactic';
  if t is null or t not in ('balanced','attack','defense','counter') then return jsonb_build_object('ok',false,'message','Tática inválida.');end if;
  update canarinho_mp.members set tactic=t,ready=coalesce((p_data->>'ready')::boolean,false) where league=lid and uid=u;
  return jsonb_build_object('ok',true);
 end if;
 if p_action='advance' then
  if l.host<>u then return jsonb_build_object('ok',false,'message','Apenas o organizador pode avançar.');end if;
  if exists(select 1 from canarinho_mp.members where league=lid and not ready) then return jsonb_build_object('ok',false,'message','Aguarde todos confirmarem suas táticas.');end if;
  for fx in select * from canarinho_mp.matches where league=lid and round=l.round and hg is null loop
   select tactic into ht from canarinho_mp.members where league=lid and club=fx.home;
   select tactic into at from canarinho_mp.members where league=lid and club=fx.away;
   hp:=0.25+case ht when 'attack' then 0.08 when 'defense' then -0.06 when 'counter' then case when at='attack' then 0.12 else -0.02 end else 0 end-case at when 'defense' then 0.08 when 'attack' then -0.03 else 0 end;
   ap:=0.22+case at when 'attack' then 0.08 when 'defense' then -0.06 when 'counter' then case when ht='attack' then 0.12 else -0.02 end else 0 end-case ht when 'defense' then 0.08 when 'attack' then -0.03 else 0 end;
   hscore:=0;ascore:=0;
   for k in 1..6 loop
    if random()<greatest(0.07,least(0.65,hp)) then hscore:=hscore+1;end if;
    if random()<greatest(0.07,least(0.65,ap)) then ascore:=ascore+1;end if;
   end loop;
   update canarinho_mp.matches set hg=hscore,ag=ascore where league=lid and round=l.round and home=fx.home and away=fx.away;
   update canarinho_mp.members set played=played+1,points=points+case when hscore>ascore then 3 when hscore=ascore then 1 else 0 end,wins=wins+(hscore>ascore)::int,draws=draws+(hscore=ascore)::int,losses=losses+(hscore<ascore)::int,gf=gf+hscore,ga=ga+ascore where league=lid and club=fx.home;
   update canarinho_mp.members set played=played+1,points=points+case when ascore>hscore then 3 when ascore=hscore then 1 else 0 end,wins=wins+(ascore>hscore)::int,draws=draws+(ascore=hscore)::int,losses=losses+(ascore<hscore)::int,gf=gf+ascore,ga=ga+hscore where league=lid and club=fx.away;
  end loop;
  update canarinho_mp.members set ready=false where league=lid;
  update canarinho_mp.leagues set state=case when l.round=l.total then 'finished' else 'running' end,round=least(l.round+1,l.total) where id=lid;
  return jsonb_build_object('ok',true);
 end if;
 return jsonb_build_object('ok',false,'message','Ação inválida.');
exception when invalid_text_representation or numeric_value_out_of_range or check_violation or not_null_violation then
 return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;
$$;
revoke all on function canarinho_mp.run(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_mp.run(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb)
returns jsonb language sql security invoker set search_path='' as $$select canarinho_mp.run(p_action,p_data)$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
commit;
