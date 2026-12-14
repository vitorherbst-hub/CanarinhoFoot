CREATE OR REPLACE FUNCTION canarinho_online.api(action text, d jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  update canarinho_online.leagues set state='running',due=(((current_time_ at time zone 'America/Sao_Paulo')::date+case when (current_time_ at time zone 'America/Sao_Paulo')::time<time '19:00' then 0 else 1 end)+time '20:00') at time zone 'America/Sao_Paulo' where id=lid;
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
end;$function$
;
revoke all on function canarinho_online.api(text,jsonb) from public,anon,authenticated;
grant execute on function canarinho_online.api(text,jsonb) to authenticated;
