
-- STAGED: deploy with the consolidated release, after management and notifications.
create table canarinho_online.sponsor_catalog(id int primary key,name text not null,profile text not null,signing int not null,per_round int not null,win_bonus int not null);
insert into canarinho_online.sponsor_catalog values (1,'Aurivex Energia','Entrada forte',450,22,8),
(2,'Nuvora Tech','Receita recorrente',220,44,8),
(3,'Vértice Mobilidade','Equilibrado',320,32,20),
(4,'Bravion Alimentos','Por desempenho',200,20,54),
(5,'Solvexa Solar','Receita garantida',380,30,0),
(6,'Trivanto Logística','Bônus por vitória',250,25,40),
(7,'Monteluz Seguros','Entrada e desempenho',390,18,32),
(8,'Pulsara Esportes','Desempenho e exposição',180,28,48),
(9,'Orbevia Telecom','Cotas elevadas',240,42,10),
(10,'Venturis Indústria','Contrato estável',350,31,12);
create table canarinho_online.sponsor_contracts(
 league uuid not null references canarinho_online.leagues on delete cascade,club int not null,season int not null,
 slot text not null check(slot in ('master','back','sleeves','upper')),brand int not null references canarinho_online.sponsor_catalog(id),
 signing int not null,per_round int not null,win_bonus int not null,automatic boolean not null default false,created_at timestamptz not null default clock_timestamp(),
 primary key(league,club,season,slot),unique(league,club,season,brand));
create table canarinho_online.sponsor_payments(league uuid not null references canarinho_online.leagues on delete cascade,club int not null,season int not null,round int not null,amount int not null,created_at timestamptz not null default clock_timestamp(),primary key(league,club,season,round));
alter table canarinho_online.sponsor_catalog enable row level security;
alter table canarinho_online.sponsor_contracts enable row level security;
alter table canarinho_online.sponsor_payments enable row level security;
revoke all on canarinho_online.sponsor_catalog,canarinho_online.sponsor_contracts,canarinho_online.sponsor_payments from public,anon,authenticated;
create function canarinho_online.sponsor_sign(lid uuid,c int,sn int,rn int,choices int[],auto_ boolean) returns boolean language plpgsql set search_path='' as $$
declare i int;mult int;slot_ text;b canarinho_online.sponsor_catalog%rowtype;total int:=0;pay int;prior_kind text;
begin
 if cardinality(choices) is distinct from 4 or choices[1] is null or choices[1] not between 1 and 10 or exists(select 1 from unnest(choices) v where v is null or v not between 0 and 10) or (select count(*) from unnest(choices) v where v>0)<>(select count(distinct v) from unnest(choices) v where v>0) then return false;end if;
 if exists(select 1 from canarinho_online.sponsor_contracts where league=lid and club=c and season=sn) then return false;end if;
 for i in 1..4 loop
  if choices[i]=0 then continue;end if;
  select * into b from canarinho_online.sponsor_catalog where id=choices[i];
  if not found then raise exception 'Unknown sponsor';end if;
  mult:=(array[100,55,35,25])[i];slot_:=(array['master','back','sleeves','upper'])[i];
  pay:=round(b.signing*mult/100.0*greatest(0,39-rn)/38.0)::int;
  insert into canarinho_online.sponsor_contracts(league,club,season,slot,brand,signing,per_round,win_bonus,automatic) values(lid,c,sn,slot_,b.id,pay,round(b.per_round*mult/100.0)::int,round(b.win_bonus*mult/100.0)::int,auto_);
  total:=total+pay;
 end loop;
 prior_kind:=coalesce(current_setting('canarinho.finance_kind',true),'');
 perform set_config('canarinho.finance_kind','sponsor_signing',true);
 update canarinho_online.teams set cash=cash+total where league=lid and club=c;
 perform set_config('canarinho.finance_kind',prior_kind,true);
 perform canarinho_online.notify(lid,c,'sponsor','Patrocínios confirmados',case when auto_ then 'Contratos automáticos para não atrasar a rodada.' else 'Contratos da temporada assinados.' end,'Patrocínios');
 return true;
end;$$;
create function canarinho_online.sponsor_settle() returns trigger language plpgsql set search_path='' as $$
declare c int;payment int;won boolean;prior_kind text;
begin
 if old.hg is not null or new.hg is null or new.ag is null then return new;end if;
 foreach c in array array[new.home,new.away] loop
  if not exists(select 1 from canarinho_online.sponsor_contracts where league=new.league and club=c and season=new.season) then
   if exists(select 1 from canarinho_online.teams where league=new.league and club=c and uid is not null) then
    -- Human coach must sign personally. Close the round with zero sponsorship revenue;
    -- a later contract never reopens these payments.
    insert into canarinho_online.sponsor_payments(league,club,season,round,amount)
    values(new.league,c,new.season,new.round,0) on conflict do nothing;
    if found then
     perform canarinho_online.notify(new.league,c,'sponsor_missed','Rodada sem patrocínio','Rodada '||new.round||': você não recebeu cotas nem bônus de patrocinadores. Assine antes do próximo fechamento.','Patrocínios');
    end if;
    continue;
   else
    -- AI-owned clubs manage their own commercial contracts.
    perform canarinho_online.sponsor_sign(new.league,c,new.season,new.round,array[3,5,9,10],true);
   end if;
  end if;
  won:=(c=new.home and new.hg>new.ag) or (c=new.away and new.ag>new.hg);
  select coalesce(sum(per_round+case when won then win_bonus else 0 end),0)::int into payment from canarinho_online.sponsor_contracts where league=new.league and club=c and season=new.season;
  insert into canarinho_online.sponsor_payments(league,club,season,round,amount) values(new.league,c,new.season,new.round,payment) on conflict do nothing;
  if found then
   prior_kind:=coalesce(current_setting('canarinho.finance_kind',true),'');
   perform set_config('canarinho.finance_kind','sponsor_round',true);
   update canarinho_online.teams set cash=cash+payment where league=new.league and club=c;
   perform set_config('canarinho.finance_kind',prior_kind,true);
  end if;
 end loop;
 return new;
end;$$;
create trigger online_sponsor_settle after update of hg,ag on canarinho_online.matches for each row execute function canarinho_online.sponsor_settle();
create function canarinho_online.sponsor_api(act text,d jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;t canarinho_online.teams%rowtype;choices int[];
begin
 if u is null or d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 lid:=(d->>'id')::uuid;select * into l from canarinho_online.leagues where id=lid for update;
 if not found then return jsonb_build_object('ok',false,'message','Liga não encontrada.');end if;
 select * into t from canarinho_online.teams where league=lid and uid=u;
 if not found then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 if act='sponsor_sign' then
  if l.state<>'running' or l.paused_at is not null or clock_timestamp()>=l.due-interval '30 min' or (d->>'season')::int is distinct from l.season or (d->>'round')::int is distinct from l.round then return jsonb_build_object('ok',false,'message','Contratos indisponíveis neste momento. Atualize a liga.');end if;
  if jsonb_typeof(d->'choices') is distinct from 'array' then return jsonb_build_object('ok',false,'message','Escolha o patrocínio master.');end if;
  select array_agg(x::int order by ord) into choices from jsonb_array_elements_text(d->'choices') with ordinality as a(x,ord);
  if not canarinho_online.sponsor_sign(lid,t.club,l.season,l.round,choices,false) then return jsonb_build_object('ok',false,'message','Contrato já confirmado ou seleção inválida.');end if;
 elsif act<>'sponsor_view' then return jsonb_build_object('ok',false,'message','Ação inválida.');end if;
 return jsonb_build_object('ok',true,'season',l.season,'round',l.round,'missed_rounds',(select count(*) from canarinho_online.sponsor_payments where league=lid and club=t.club and season=l.season and amount=0),'locked',l.state<>'running' or l.paused_at is not null or clock_timestamp()>=l.due-interval '30 min','contracts',coalesce((select jsonb_agg(jsonb_build_object('slot',c.slot,'brand',c.brand,'name',b.name,'profile',b.profile,'signing',c.signing,'per_round',c.per_round,'win_bonus',c.win_bonus,'automatic',c.automatic) order by case c.slot when 'master' then 1 when 'back' then 2 when 'sleeves' then 3 else 4 end) from canarinho_online.sponsor_contracts c join canarinho_online.sponsor_catalog b on b.id=c.brand where c.league=lid and c.club=t.club and c.season=l.season),'[]'::jsonb));
exception when invalid_text_representation or numeric_value_out_of_range then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$$;
revoke all on function canarinho_online.sponsor_sign(uuid,int,int,int,int[],boolean),canarinho_online.sponsor_settle(),canarinho_online.sponsor_api(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.sponsor_api(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb) returns jsonb language sql security invoker set search_path='' as $$
 select case when p_action in ('beta_sponsor_view','beta_sponsor_sign') then canarinho_online.sponsor_api(substr(p_action,6),p_data) when p_action in ('beta_finance_history','beta_transfer_history','beta_report_bug','beta_admin_log','beta_daily_summary') then canarinho_online.management_api(substr(p_action,6),p_data) when p_action in ('beta_notifications','beta_notification_read','beta_notifications_read') then canarinho_online.notification_api(substr(p_action,6),p_data) when left(p_action,5)='beta_' then canarinho_online.api(substr(p_action,6),p_data) else canarinho_mp.run(p_action,p_data) end
$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
