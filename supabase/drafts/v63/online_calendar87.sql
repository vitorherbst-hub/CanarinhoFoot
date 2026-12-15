-- DRAFT: apply on staging after reconciling v63 parity migrations.
begin;
create table if not exists canarinho_online.match_lineups87 (
 league uuid not null references canarinho_online.leagues(id) on delete cascade,
 season integer not null, round integer not null, club integer not null,
 athletes jsonb not null check(jsonb_typeof(athletes)='array'),
 primary key(league,season,round,club)
);
alter table canarinho_online.match_lineups87 enable row level security;
revoke all on canarinho_online.match_lineups87 from public,anon,authenticated;
create or replace function canarinho_online.capture_match_lineups87()
returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into canarinho_online.match_lineups87(league,season,round,club,athletes)
 select new.league,new.season,new.round,t.club,
 coalesce((select jsonb_agg(jsonb_build_object('id',p.athlete_id,'name',p.name,'pos',p.pos,'skill',p.skill) order by array_position(t.lineup,p.num))
 from canarinho_online.players p where p.league=t.league and p.club=t.club and p.num=any(t.lineup)
 and (p.ends is null or p.ends<=new.started-interval '30 min')),'[]'::jsonb)
 from canarinho_online.teams t where t.league=new.league on conflict do nothing;
 return new;
end $$;
revoke all on function canarinho_online.capture_match_lineups87() from public,anon,authenticated;
drop trigger if exists capture_match_lineups87 on canarinho_online.live_rounds;
create trigger capture_match_lineups87 after insert on canarinho_online.live_rounds for each row execute function canarinho_online.capture_match_lineups87();
create or replace function canarinho_online.report_line87(lid uuid,sn int,rn int,home_club int,team int,score int,against int)
returns jsonb language sql stable set search_path='' as $$
 select coalesce((select jsonb_agg(jsonb_build_array(jsonb_build_array(a->>'name',a->>'pos',
 round(greatest(4::numeric,least(10::numeric,6+((a->>'skill')::numeric-75)*.025+case when score>against then .6 when score<against then -.35 else 0 end+n.goals*.95+case when a->>'pos' in ('GOL','DEF') and against=0 then .45 else 0 end)),1),90,n.goals),true) order by ord)
 from canarinho_online.match_lineups87 snap
 cross join lateral jsonb_array_elements(snap.athletes) with ordinality as j(a,ord)
 cross join lateral (select count(*)::int as goals from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=home_club and e.club=team and e.athlete=(a->>'id')::uuid and e.kind='goal') n
 where snap.league=lid and snap.season=sn and snap.round=rn and snap.club=team),'[]'::jsonb)
$$;
revoke all on function canarinho_online.report_line87(uuid,int,int,int,int,int,int) from public,anon,authenticated;
create or replace function canarinho_online.calendar_report87(d jsonb)
returns jsonb language plpgsql stable security definer set search_path='' as $$
declare u uuid:=auth.uid(); lid uuid; sn int; rn int; l canarinho_online.leagues%rowtype; games jsonb;
begin
 if u is null or d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 lid:=(d->>'id')::uuid; sn:=(d->>'season')::int; rn:=(d->>'round')::int;
 select * into l from canarinho_online.leagues where id=lid;
 if not found or not exists(select 1 from canarinho_online.teams t where t.league=lid and t.uid=u) then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 if sn is null or rn is null or sn not between 1 and l.season or rn not between 1 and 38 then return jsonb_build_object('ok',false,'message','Rodada inválida.');end if;
 select coalesce(jsonb_agg(jsonb_build_object('a',f.home,'b',f.away,'x',f.hg,'y',f.ag,'comp','Brasileirão · Temporada '||sn||' · Rodada '||rn,
 'detail',case when f.hg is null or f.ag is null then null else jsonb_build_object(
 'goals',(select coalesce(jsonb_agg(jsonb_build_array(case when e.club=f.home then 0 else 1 end,e.minute,e.player_name) order by e.minute,e.id),'[]'::jsonb) from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=f.home and e.kind='goal'),
 'home',canarinho_online.report_line87(lid,sn,rn,f.home,f.home,f.hg,f.ag),
 'away',canarinho_online.report_line87(lid,sn,rn,f.home,f.away,f.ag,f.hg),
 'subs',null,'venue',null,'attendance',null,'gross',null,
 'stats',case when exists(select 1 from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=f.home) then (select jsonb_build_object('chances',jsonb_build_array(count(*) filter(where e.club=f.home and e.kind in ('goal','save','chance')),count(*) filter(where e.club=f.away and e.kind in ('goal','save','chance'))),'target',jsonb_build_array(count(*) filter(where e.club=f.home and e.kind in ('goal','save')),count(*) filter(where e.club=f.away and e.kind in ('goal','save')))) from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.home=f.home) else '{}'::jsonb end
 ) end) order by f.home),'[]'::jsonb) into games
 from canarinho_online.matches f where f.league=lid and f.season=sn and f.round=rn;
 return jsonb_build_object('ok',true,'season',sn,'round',rn,'games',games);
exception when invalid_text_representation or numeric_value_out_of_range then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end $$;
revoke all on function canarinho_online.calendar_report87(jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.calendar_report87(jsonb) to authenticated;
do $$
declare src text; needle text:='select case when '; insert_ text:='select case when p_action = ''beta_calendar87'' then canarinho_online.calendar_report87(p_data) when ';
begin
 select pg_get_functiondef('public.canarinho_multiplayer(text,jsonb)'::regprocedure) into src;
 if position('beta_calendar87' in src)>0 then return;end if;
 if length(src)-length(replace(src,needle,''))<>length(needle) then raise exception 'Dispatcher mudou; integrar rota manualmente';end if;
 execute replace(src,needle,insert_);
end $$;
commit;
