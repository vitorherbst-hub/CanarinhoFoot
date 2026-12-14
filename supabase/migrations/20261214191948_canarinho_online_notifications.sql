
-- Applied to production in the consolidated 7.2 release.
create table canarinho_online.notifications(
 id bigint generated always as identity primary key,league uuid not null references canarinho_online.leagues on delete cascade,
 recipient uuid not null references auth.users(id) on delete cascade,kind text not null,title text not null,body text not null,sector text not null,
 created_at timestamptz not null default clock_timestamp(),read_at timestamptz);
create index notifications_recipient on canarinho_online.notifications(league,recipient,id desc);
alter table canarinho_online.notifications enable row level security;
revoke all on canarinho_online.notifications from public,anon,authenticated;
create function canarinho_online.notify(lid uuid,c int,k text,ttl text,msg text,sec text) returns void language sql set search_path='' as $$
 insert into canarinho_online.notifications(league,recipient,kind,title,body,sector)
 select lid,t.uid,k,ttl,msg,sec from canarinho_online.teams t where t.league=lid and t.club=c and t.uid is not null;
$$;
create function canarinho_online.training_notice() returns trigger language plpgsql set search_path='' as $$
begin
 if old.training is not null and old.ends is not null and new.training is null and new.ends is null then
  perform canarinho_online.notify(new.league,new.club,'training','Treinamento concluído',new.name||' terminou o treino. '||case when new.skill>old.skill then '+'||(new.skill-old.skill)||' de habilidade.' when new.fit>old.fit then '+'||(new.fit-old.fit)||' de físico.' else 'Experiência atual: '||new.xp||'/5.' end,'Treino');
 end if;return new;
end;$$;
create trigger online_training_notice after update of training,ends on canarinho_online.players for each row execute function canarinho_online.training_notice();
create function canarinho_online.stadium_notice() returns trigger language plpgsql set search_path='' as $$
begin
 if old.stadium_end is not null and new.stadium_end is null and new.seats>old.seats then
  perform canarinho_online.notify(new.league,new.club,'stadium','Ampliação concluída','Mais '||(new.seats-old.seats)||' lugares. Capacidade atual: '||new.seats||' lugares.','Estádio');
 end if;return new;
end;$$;
create trigger online_stadium_notice after update of stadium_end,seats on canarinho_online.teams for each row execute function canarinho_online.stadium_notice();
create function canarinho_online.offer_notice() returns trigger language plpgsql set search_path='' as $$
declare nm text;
begin
 select name into nm from canarinho_online.players where league=new.league and athlete_id=new.athlete;
 if tg_op='INSERT' then
  if new.status='pending' then perform canarinho_online.notify(new.league,new.seller,'offer','Nova proposta recebida',coalesce(nm,'Jogador')||' recebeu uma proposta de R$ '||(new.price*1000::bigint)::text||'.','Mercado');end if;
 elsif old.status='pending' and new.status='rejected' then
  perform canarinho_online.notify(new.league,new.buyer,'offer_rejected','Proposta recusada','A proposta por '||coalesce(nm,'jogador')||' foi recusada.','Mercado');
 end if;return new;
end;$$;
create trigger online_offer_notice after insert or update of status on canarinho_online.offers for each row execute function canarinho_online.offer_notice();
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
 update canarinho_online.teams set cash=cash+case when club=b then -amount else amount end,lineup=case when club=s then array_remove(lineup,p.num) else lineup end where league=lid and club in(b,s);
 update canarinho_online.offers set status='cancelled' where league=lid and athlete=aid and status='pending';
 perform canarinho_online.notify(lid,b,'buy','Contratação concluída',p.name||' chegou ao clube por R$ '||(amount*1000::bigint)::text||'.','Mercado');
 perform canarinho_online.notify(lid,s,'sell','Venda concluída',p.name||' foi transferido por R$ '||(amount*1000::bigint)::text||'.','Mercado');
 return true;
end;$function$
;
create function canarinho_online.notification_api(act text,d jsonb) returns jsonb language plpgsql security definer set search_path='' as $$
declare u uuid:=auth.uid();lid uuid;l canarinho_online.leagues%rowtype;until_ timestamptz;max_id bigint;
begin
 if u is null or not exists(select 1 from auth.users where id=u) or d is null or jsonb_typeof(d)<>'object' then return jsonb_build_object('ok',false,'message','Entre na conta.');end if;
 lid:=(d->>'id')::uuid;select * into l from canarinho_online.leagues where id=lid for update;
 if not found or not exists(select 1 from canarinho_online.teams where league=lid and uid=u) then return jsonb_build_object('ok',false,'message','Você não participa desta liga.');end if;
 if act='notifications' then
  if l.state='running' and l.paused_at is null then
   until_:=least(clock_timestamp(),l.due-interval '30 min');
   perform canarinho_online.complete_training(lid,until_);
   update canarinho_online.teams set seats=seats+stadium_add,stadium_end=null,stadium_add=0 where league=lid and stadium_end<=until_;
  end if;
 elsif act='notification_read' then
  max_id:=(d->>'notice')::bigint;update canarinho_online.notifications set read_at=clock_timestamp() where league=lid and recipient=u and id=max_id and read_at is null;
 elsif act='notifications_read' then
  max_id:=(d->>'through')::bigint;update canarinho_online.notifications set read_at=clock_timestamp() where league=lid and recipient=u and id<=max_id and read_at is null;
 else return jsonb_build_object('ok',false,'message','Ação inválida.');end if;
 return jsonb_build_object('ok',true,'unread',(select count(*) from canarinho_online.notifications where league=lid and recipient=u and read_at is null),'latest',coalesce((select max(id)::text from canarinho_online.notifications where league=lid and recipient=u),'0'),'notifications',coalesce((select jsonb_agg(to_jsonb(q) order by q.id::bigint desc) from (select id::text,kind,title,body,sector,created_at,read_at from canarinho_online.notifications where league=lid and recipient=u order by id desc limit 100) q),'[]'::jsonb));
exception when invalid_text_representation or numeric_value_out_of_range then return jsonb_build_object('ok',false,'message','Dados inválidos.');
end;$$;
revoke all on function canarinho_online.notify(uuid,int,text,text,text,text),canarinho_online.training_notice(),canarinho_online.stadium_notice(),canarinho_online.offer_notice(),canarinho_online.transfer_player(uuid,int,int,uuid,int),canarinho_online.notification_api(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.notification_api(text,jsonb) to authenticated;
create or replace function public.canarinho_multiplayer(p_action text,p_data jsonb) returns jsonb language sql security invoker set search_path='' as $$
 select case when p_action in ('beta_notifications','beta_notification_read','beta_notifications_read') then canarinho_online.notification_api(substr(p_action,6),p_data) when left(p_action,5)='beta_' then canarinho_online.api(substr(p_action,6),p_data) else canarinho_mp.run(p_action,p_data) end
$$;
revoke all on function public.canarinho_multiplayer(text,jsonb) from public,anon,authenticated;
grant execute on function public.canarinho_multiplayer(text,jsonb) to authenticated;
