-- Staged only; deploy after round completion with matching APK.
begin;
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
commit;
