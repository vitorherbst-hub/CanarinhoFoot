-- DRAFT: apply after online_calendar87.sql, after validating all function anchors in staging.
begin;
alter table canarinho_online.players add column if not exists yellow88 integer not null default 0 check(yellow88 between 0 and 2);
alter table canarinho_online.players add column if not exists ban88 integer not null default 0 check(ban88 between 0 and 2);
alter table canarinho_online.matches add column if not exists cards_recorded88 boolean not null default false;
do $$
declare rule text;
begin
 select pg_get_expr(conbin,conrelid) into rule from pg_constraint where conrelid='canarinho_online.events'::regclass and conname='events_kind_check';
 if rule is null then raise exception 'events_kind_check ausente; revisar integração';end if;
 if position('second_yellow' in rule)=0 then
  alter table canarinho_online.events drop constraint events_kind_check;
  execute 'alter table canarinho_online.events add constraint events_kind_check check (('||rule||') or kind in (''yellow'',''second_yellow'',''red''))';
 end if;
end $$;
create or replace function canarinho_online.simulate_cards88(lid uuid,sn int,rn int,home_club int,away_club int)
returns void language plpgsql set search_path='' as $$
declare side_club int; mi int; r double precision; aid uuid; nm text; k text;
begin
 if exists(select 1 from canarinho_online.matches f where f.league=lid and f.season=sn and f.round=rn and f.home=home_club and f.cards_recorded88) then return;end if;
 foreach side_club in array array[home_club,away_club] loop
  for mi in 1..90 loop
   r:=random();if r>=.0246 then continue;end if;
   if (select count(*) from canarinho_online.match_lineups87 ml cross join lateral jsonb_array_elements(ml.athletes) a where ml.league=lid and ml.season=sn and ml.round=rn and ml.club=side_club and not exists(select 1 from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.athlete=(a->>'id')::uuid and e.kind in ('red','second_yellow')))<=7 then continue;end if;
   select (a->>'id')::uuid,a->>'name' into aid,nm from canarinho_online.match_lineups87 ml cross join lateral jsonb_array_elements(ml.athletes) a
    where ml.league=lid and ml.season=sn and ml.round=rn and ml.club=side_club and not exists(select 1 from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.athlete=(a->>'id')::uuid and e.kind in ('red','second_yellow'))
    order by -ln(greatest(random(),1e-12))/case a->>'pos' when 'GOL' then 1 when 'DEF' then 3 else 2 end limit 1;
   if not found then continue;end if;
   k:=case when r<.0016 then 'red' when exists(select 1 from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.athlete=aid and e.kind='yellow') then 'second_yellow' else 'yellow' end;
   insert into canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) values(lid,sn,rn,home_club,side_club,mi,k,aid,nm);
  end loop;
 end loop;
 update canarinho_online.matches set cards_recorded88=true where league=lid and season=sn and round=rn and home=home_club;
end $$;
revoke all on function canarinho_online.simulate_cards88(uuid,int,int,int,int) from public,anon,authenticated;
create or replace function canarinho_online.red_factor88(lid uuid,sn int,rn int,home_club int,team int,mi int)
returns numeric language sql stable set search_path='' as $$
 select greatest(7,11-count(*))::numeric/11 from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.club=team and e.minute<=mi and e.kind in ('red','second_yellow')
$$;
revoke all on function canarinho_online.red_factor88(uuid,int,int,int,int,int) from public,anon,authenticated;
create or replace function canarinho_online.settle_cards88(lid uuid,sn int,rn int)
returns void language sql set search_path='' as $$
 with discipline as (
  select p.athlete_id,p.yellow88,p.ban88,count(e.id) filter(where e.kind='yellow')::int as cautions,
   coalesce(bool_or(e.kind='second_yellow'),false) as second,coalesce(bool_or(e.kind='red'),false) as direct
  from canarinho_online.players p left join canarinho_online.events e on e.league=p.league and e.athlete=p.athlete_id and e.season=sn and e.round=rn and e.kind in ('yellow','second_yellow','red')
  where p.league=lid group by p.athlete_id,p.yellow88,p.ban88
 ), totals as (select *,yellow88+case when second then 0 else cautions end as total_yellow from discipline)
 update canarinho_online.players p set yellow88=case when rn=38 then 0 else t.total_yellow%3 end,
 ban88=greatest(0,t.ban88-1,case when t.total_yellow>=3 then 1 else 0 end,case when t.second then 1 else 0 end,case when t.direct then 2 else 0 end)
 from totals t where p.league=lid and p.athlete_id=t.athlete_id
$$;
revoke all on function canarinho_online.settle_cards88(uuid,int,int) from public,anon,authenticated;
create or replace function pg_temp.patch88(src text,needle text,repl text,expected int default 1)
returns text language plpgsql as $$
begin
 if (length(src)-length(replace(src,needle,'')))/length(needle)<>expected then raise exception 'Âncora incompatível: %',needle;end if;
 return replace(src,needle,repl);
end $$;
do $$
declare src text;
begin
 select pg_get_functiondef('canarinho_online.auto_lineup(uuid,timestamptz)'::regprocedure) into src;
 src:=pg_temp.patch88(src,'and (p.ends is null or p.ends<=cutoff)','and p.ban88=0 and (p.ends is null or p.ends<=cutoff)',3);execute src;
 select pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure) into src;
 src:=pg_temp.patch88(src,'and (ends is null or ends<=l.due-interval ''30 min''))<>11','and ban88=0 and (ends is null or ends<=l.due-interval ''30 min''))<>11');execute src;
 select pg_get_functiondef('canarinho_online.simulate_due()'::regprocedure) into src;
 src:=pg_temp.patch88(src,'h:=canarinho_online.power(l.id,f.home,l.due-interval ''30 min'');','perform canarinho_online.simulate_cards88(l.id,l.season,l.round,f.home,f.away); h:=canarinho_online.power(l.id,f.home,l.due-interval ''30 min'');');
 src:=pg_temp.patch88(src,'mi:=least(90,1+(k-1)*15+floor(random()*15)::int);','mi:=least(90,1+(k-1)*15+floor(random()*15)::int); prob:=greatest(.01,least(.75,(case side when 0 then hp else ap end)*canarinho_online.red_factor88(l.id,l.season,l.round,f.home,case side when 0 then f.home else f.away end,mi)/canarinho_online.red_factor88(l.id,l.season,l.round,f.home,case side when 0 then f.away else f.home end,mi)));');
 src:=pg_temp.patch88(src,'and p.pos<>''GOL'' order by','and p.pos<>''GOL'' and not exists(select 1 from canarinho_online.events e where e.league=l.id and e.season=l.season and e.round=l.round and e.home=f.home and e.athlete=p.athlete_id and e.minute<=mi and e.kind in (''red'',''second_yellow'')) order by');
 src:=pg_temp.patch88(src,'if l.round=38 and l.season=2 then','perform canarinho_online.settle_cards88(l.id,l.season,l.round); if l.round=38 and l.season=2 then');execute src;
 select pg_get_functiondef('canarinho_online.calendar_report87(jsonb)'::regprocedure) into src;
 src:=pg_temp.patch88(src,'''home'',canarinho_online.report_line87', '''cards'',case when f.cards_recorded88 then (select coalesce(jsonb_agg(jsonb_build_array(case when e.club=f.home then 0 else 1 end,e.minute,e.player_name,e.kind) order by e.minute,e.id),''[]''::jsonb) from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=f.home and e.kind in (''yellow'',''second_yellow'',''red'')) else null end, ''home'',canarinho_online.report_line87');execute src;
 select pg_get_functiondef('canarinho_online.report_line87(uuid,int,int,int,int,int,int)'::regprocedure) into src;
 src:=pg_temp.patch88(src,'),90,n.goals)', '),coalesce((select min(e.minute) from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.club=team and e.athlete=(a->>''id'')::uuid and e.kind in (''red'',''second_yellow'')),90),n.goals)');execute src;
end $$;
commit;
