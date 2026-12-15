
set local lock_timeout='5s';
alter table canarinho_online.players add column if not exists age integer;
alter table canarinho_online.players add column if not exists legend boolean not null default false;
alter table canarinho_online.players add column if not exists legend_end90 integer;
alter table canarinho_online.players add column if not exists legacy_training90 boolean not null default false;
-- Identical initial age distribution for every existing/new 22-player squad; rotation by club.
create or replace function canarinho_online.initial_age90(c int,n int) returns int language sql immutable set search_path='' as $$
 select (array[18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,16,17,23,26,28])[1+mod(n*5+c*3,22)]
$$;
update canarinho_online.players set age=canarinho_online.initial_age90(club,num),legacy_training90=(ends is not null) where age is null;
alter table canarinho_online.players alter column age set not null;
alter table canarinho_online.players alter column age set default 26;
alter table canarinho_online.players add constraint players_age90_check check(age between 16 and 50);
alter table canarinho_online.players drop constraint players_skill_check,drop constraint players_potential_check;
alter table canarinho_online.players add constraint players_skill_check check(skill between 45 and 99),add constraint players_potential_check check(potential between 45 and 99);
create table if not exists canarinho_online.retired90(
 league uuid not null references canarinho_online.leagues(id) on delete cascade, athlete uuid not null, club int not null, name text not null,pos text not null,age int not null,skill int not null,legend boolean not null,season int not null,reason text not null,goals int not null,primary key(league,athlete)
);
create table if not exists canarinho_online.legend_claim90(
 league uuid not null references canarinho_online.leagues(id) on delete cascade,legend_id int not null,athlete uuid not null,season int not null,primary key(league,legend_id)
);
create table if not exists canarinho_online.age_corrections90(
 league uuid not null references canarinho_online.leagues(id) on delete cascade,season int not null,round int not null,athlete uuid not null,club int not null,age int not null,old_credit numeric not null,new_credit numeric not null,delta numeric not null,old_progress numeric not null,new_progress numeric not null,old_skill int not null,new_skill int not null,primary key(league,season,round,athlete)
);
alter table canarinho_online.retired90 enable row level security;
alter table canarinho_online.legend_claim90 enable row level security;
alter table canarinho_online.age_corrections90 enable row level security;
revoke all on canarinho_online.retired90,canarinho_online.legend_claim90,canarinho_online.age_corrections90 from public,anon,authenticated;
create or replace function canarinho_online.xp_need90(sk int) returns int language sql immutable set search_path='' as $$
 select case when sk<80 then 100 when sk<90 then 150 when sk<95 then 200 else 300 end
$$;
create or replace function canarinho_online.match_base90(a int,leg boolean) returns numeric language sql immutable set search_path='' as $$
 select case when leg then case when a>=30 then .5 else 2 end when a<=21 then 8 when a<=24 then 6 when a<=29 then 4 when a<=33 then 2 when a<=36 then 1 else .5 end
$$;
create or replace function canarinho_online.train_base90(a int,leg boolean) returns int language sql immutable set search_path='' as $$
 select case when leg then 20 when a<=21 then 70 when a<=24 then 65 when a<=29 then 60 when a<=33 then 45 when a<=36 then 30 else 20 end
$$;
create or replace function canarinho_online.apply_xp90(lid uuid,aid uuid,points numeric)
returns void language plpgsql set search_path='' as $$
declare p canarinho_online.players%rowtype; total numeric; sk int; need int;
begin
 select * into p from canarinho_online.players where league=lid and athlete_id=aid for update;
 if not found or points=0 then return;end if;
 if p.skill>=p.potential and points>=0 then return;end if;
 sk:=p.skill;need:=canarinho_online.xp_need90(sk);total:=round(p.xp*need/5,3)+points;
 while total>=need and sk<p.potential loop total:=total-need;sk:=sk+1;need:=canarinho_online.xp_need90(sk);end loop;
 while total<0 and sk>45 loop sk:=sk-1;need:=canarinho_online.xp_need90(sk);total:=total+need;end loop;
 update canarinho_online.players set skill=sk,xp=case when sk>=p.potential then 0 else greatest(0,least(4.99999,round(total*5/need,5))) end where league=lid and athlete_id=aid;
end $$;
create or replace function canarinho_online.grant_match_xp89(lid uuid,aid uuid,minutes int,goals int)
returns numeric language plpgsql set search_path='' as $$
declare p canarinho_online.players%rowtype; points numeric;
begin
 select * into p from canarinho_online.players where league=lid and athlete_id=aid for update;
 if not found or p.skill>=p.potential or minutes<=0 then return 0;end if;
 points:=round(canarinho_online.match_base90(p.age,p.legend)*least(90,minutes)::numeric/90+least(2,greatest(0,goals))*.5,2);
 perform canarinho_online.apply_xp90(lid,aid,points);return points;
end $$;
create or replace function canarinho_online.complete_training(lid uuid,at_time timestamptz)
returns void language plpgsql set search_path='' as $$
declare p canarinho_online.players%rowtype; points numeric;
begin
 for p in select * from canarinho_online.players where league=lid and ends<=at_time for update loop
 if p.training='recovery' then update canarinho_online.players set fit=least(100,fit+20) where athlete_id=p.athlete_id;
 else
 points:=case when p.legacy_training90 then canarinho_online.xp_need90(p.skill)*(case p.training when 'intensive' then 3 when 'tactical' then 2 else 1 end)/5.0 else canarinho_online.train_base90(p.age,p.legend)*(case when p.training='intensive' then 2 else 1 end) end;
 perform canarinho_online.apply_xp90(lid,p.athlete_id,points);
 end if;
 update canarinho_online.players set training=null,ends=null,legacy_training90=false where athlete_id=p.athlete_id;
 end loop;
end $$;
create or replace function canarinho_online.physical90(a int,leg boolean,pos text,played boolean,mins int)
returns int language sql immutable set search_path='' as $$
 with v as(select a+case when leg then 5 else 0 end n),
 k as(select case when n<=23 then 16 when n<=29 then 18 when n<=33 then 22 when n<=36 then 27 else 32 end loss,case when n<=23 then 5 when n<=29 then 4 when n<=36 then 3 else 2 end starter,case when n<=23 then 13 when n<=29 then 12 when n<=33 then 10 when n<=36 then 8 else 7 end bench from v)
 select case when played then (case when pos='GOL' then greatest(starter,3) else starter end)-round((case when pos='GOL' then round(loss*.75) else loss end)*greatest(0,least(90,mins))/90.0)::int else case when pos='GOL' then greatest(bench,9) else bench end end from k
$$;
create or replace function canarinho_online.settle_physical90(lid uuid,sn int,rn int,cutoff timestamptz)
returns void language sql set search_path='' as $$
 with xi as(select (j->>'id')::uuid aid,coalesce((select min(e.minute) from canarinho_online.events e where e.league=lid and e.season=sn and e.round=rn and e.athlete=(j->>'id')::uuid and e.kind in('red','second_yellow')),90) mins from canarinho_online.match_lineups87 ml cross join lateral jsonb_array_elements(ml.athletes) j where ml.league=lid and ml.season=sn and ml.round=rn)
 update canarinho_online.players p set fit=greatest(25,least(100,p.fit+canarinho_online.physical90(p.age,p.legend,p.pos,exists(select 1 from xi where aid=p.athlete_id),coalesce((select mins from xi where aid=p.athlete_id),0)))) where p.league=lid and (p.ends is null or p.ends<=cutoff)
$$;
create or replace function canarinho_online.legend_catalog90()
returns table(id int,name text,pos text,skill int) language sql immutable set search_path='' as $$
 values (1,'Rogério Ceni','GOL',92),(2,'Marcos','GOL',91),(3,'Dida','GOL',91),(4,'Cafu','DEF',94),(5,'Roberto Carlos','DEF',94),(6,'Lúcio','DEF',91),(7,'Júnior','DEF',91),(8,'Aldair','DEF',90),(9,'Zico','MEI',97),(10,'Sócrates','MEI',93),(11,'Rivaldo','MEI',95),(12,'Ronaldinho Gaúcho','MEI',97),(13,'Kaká','MEI',94),(14,'Djalminha','MEI',90),(15,'Juninho Pernambucano','MEI',91),(16,'Alex','MEI',92),(17,'Pelé','ATA',99),(18,'Romário','ATA',97),(19,'Ronaldo Fenômeno','ATA',98),(20,'Garrincha','ATA',97),(21,'Adriano Imperador','ATA',93),(22,'Edmundo','ATA',91),(23,'Bebeto','ATA',92),(24,'Careca','ATA',92)
$$;
create or replace function canarinho_online.legend_market90(lid uuid)
returns jsonb language sql stable set search_path='' as $$
 select coalesce(jsonb_agg(jsonb_build_object('id',c.id,'name',c.name,'pos',c.pos,'skill',c.skill,'age',25+c.id%2,'seasons',3+c.id%2,'price',round((250+2.5*power(c.skill-50,2)+75*power(c.skill-80,2))*1.35)::int) order by c.id),'[]'::jsonb)
 from canarinho_online.legend_catalog90() c where not exists(select 1 from canarinho_online.legend_claim90 k where k.league=lid and k.legend_id=c.id)
$$;
create or replace function canarinho_online.buy_legend90(lid uuid,c int,sn int,lid90 int)
returns boolean language plpgsql set search_path='' as $$
declare leg record; slot int; price int; aid uuid;
begin
 select * into leg from canarinho_online.legend_catalog90() where id=lid90;
 if not found or exists(select 1 from canarinho_online.legend_claim90 where league=lid and legend_id=lid90) then return false;end if;
 price:=round((250+2.5*power(leg.skill-50,2)+75*power(leg.skill-80,2))*1.35)::int;
 if (select cash from canarinho_online.teams where league=lid and club=c)<price or (select count(*) from canarinho_online.players where league=lid and club=c)>=30 then return false;end if;
 select i into slot from generate_series(1,40) i where not exists(select 1 from canarinho_online.players where league=lid and club=c and num=i) order by i limit 1;
 if slot is null then return false;end if;
 insert into canarinho_online.players(league,club,num,name,pos,skill,potential,age,legend,legend_end90) values(lid,c,slot,leg.name,leg.pos,leg.skill,least(99,leg.skill+1),25+lid90%2,true,sn+3+lid90%2) returning athlete_id into aid;
 insert into canarinho_online.legend_claim90 values(lid,lid90,aid,sn);
 perform set_config('canarinho.finance_kind','purchase',true);update canarinho_online.teams set cash=cash-price where league=lid and club=c;perform set_config('canarinho.finance_kind','',true);
 perform canarinho_online.notify(lid,c,'buy','Lenda contratada',leg.name||' chegou ao clube.','Mercado');return true;
end $$;
create or replace function canarinho_online.retire90(lid uuid,aid uuid,sn int,why text)
returns boolean language plpgsql set search_path='' as $$
declare p canarinho_online.players%rowtype; g int;
begin
 select * into p from canarinho_online.players where league=lid and athlete_id=aid for update;
 if not found then return false;end if;
 select count(*)::int into g from canarinho_online.events where league=lid and athlete=aid and kind='goal';
 insert into canarinho_online.retired90 values(lid,aid,p.club,p.name,p.pos,p.age,p.skill,p.legend,sn,why,g) on conflict do nothing;
 if not found then return false;end if;
 update canarinho_online.offers set status='cancelled' where league=lid and athlete=aid and status='pending';
 delete from canarinho_online.players where league=lid and athlete_id=aid;
 -- One youth replacement per retirement preserves squad size and position.
 insert into canarinho_online.players(league,club,num,name,pos,skill,potential,age) values(lid,p.club,p.num,canarinho_online.fictional_name(p.club,p.num)||' (Base T'||sn||')',p.pos,55+mod(p.num*7+sn*3,14),77+mod(p.num+sn,15),18);
 update canarinho_online.teams set lineup=array_remove(lineup,p.num),prepared_season=null,prepared_round=null where league=lid and club=p.club;
 perform canarinho_online.notify(lid,p.club,'retirement','Aposentadoria',p.name||' encerrou a carreira; reposição da base disponível.','Elenco');return true;
end $$;
create or replace function canarinho_online.age_season90(lid uuid,sn int)
returns void language plpgsql set search_path='' as $$
declare p record; a int; chance numeric;
begin
 update canarinho_online.players set age=age+1,fit=100,yellow88=0,skill=least(skill,greatest(48,skill-case when legend and age+1>=29 then 2 when legend and age+1>=27 then 1 when not legend and age+1>=34 then 1 else 0 end)) where league=lid;
 for p in select * from canarinho_online.players where league=lid order by club,num loop
 a:=p.age-case when p.pos='GOL' then 2 else 0 end;chance:=case when a>=41 then .75 when a>=38 then .35 when a>=35 then .12 else 0 end;
 if p.legend and p.legend_end90<=sn then perform canarinho_online.retire90(lid,p.athlete_id,sn,'Fim do ciclo da lenda');
 elsif a>=45 or random()<chance then perform canarinho_online.retire90(lid,p.athlete_id,sn,'Aposentadoria natural');end if;
 end loop;
end $$;
revoke all on function canarinho_online.initial_age90(int,int),canarinho_online.xp_need90(int),canarinho_online.match_base90(int,boolean),canarinho_online.train_base90(int,boolean),canarinho_online.apply_xp90(uuid,uuid,numeric),canarinho_online.physical90(int,boolean,text,boolean,int),canarinho_online.settle_physical90(uuid,int,int,timestamptz),canarinho_online.legend_catalog90(),canarinho_online.legend_market90(uuid),canarinho_online.buy_legend90(uuid,int,int,int),canarinho_online.retire90(uuid,uuid,int,text),canarinho_online.age_season90(uuid,int) from public,anon,authenticated;
do $$
declare src text; a text; b text; i int; j int;
begin
 select pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure) into src;
 a:='insert into canarinho_online.players(league,club,num,name,pos,skill,potential)';if position(a in src)=0 then raise exception 'create roster anchor';end if;
 src:=replace(src,a,'insert into canarinho_online.players(league,club,num,name,pos,skill,potential,age)');
 a:='84+(j+i)%9 from generate_series';if position(a in src)=0 then raise exception 'initial age anchor';end if;
 src:=replace(src,a,'84+(j+i)%9,canarinho_online.initial_age90(i,j) from generate_series');
 a:='p2.skill,p2.potential,p2.ends,te.uid';if position(a in src)=0 then raise exception 'market anchor';end if;
 src:=replace(src,a,'p2.skill,p2.potential,p2.age,p2.legend,p2.legend_end90,p2.ends,te.uid');
 a:='''players'',(select jsonb_agg';if position(a in src)=0 then raise exception 'view anchor';end if;
 src:=replace(src,a,'''legend_market90'',canarinho_online.legend_market90(lid),''retired90'',coalesce((select jsonb_agg(to_jsonb(rr)-''league'' order by rr.season desc,rr.name) from canarinho_online.retired90 rr where rr.league=lid and rr.club=t.club),''[]''::jsonb), ''players'',(select jsonb_agg');
 a:='elsif action=''offer'' then';if position(a in src)=0 then raise exception 'action anchor';end if;
 src:=replace(src,a,'elsif action=''buy_legend90'' then
 if not canarinho_online.buy_legend90(lid,t.club,l.season,(d->>''legend'')::int) then return jsonb_build_object(''ok'',false,''message'',''Lenda indisponível, elenco cheio ou caixa insuficiente.'');end if;return jsonb_build_object(''ok'',true);
 elsif action=''retire90'' then
 select * into p from canarinho_online.players where league=lid and club=t.club and athlete_id=(d->>''athlete'')::uuid;
 if not found or p.ends is not null or (p.age<32 and (not p.legend or p.legend_end90-l.season>1)) then return jsonb_build_object(''ok'',false,''message'',''Atleta não elegível para aposentadoria.'');end if;
 if not canarinho_online.retire90(lid,p.athlete_id,l.season,''Decisão do treinador'') then return jsonb_build_object(''ok'',false,''message'',''Atleta indisponível.'');end if;return jsonb_build_object(''ok'',true);
 '||a);
 a:='(l.season=2 and l.round<=2 and f.season=1 and f.round=38)';if position(a in src)=0 then raise exception 'calendar season anchor';end if;
 src:=replace(src,a,'(l.season>1 and l.round<=2 and f.season=l.season-1 and f.round=38)');
 execute src;
 select pg_get_functiondef('canarinho_online.simulate_due()'::regprocedure) into src;
 a:='update canarinho_online.players p set fit=greatest(25,p.fit-case when p.num=any(t.lineup)';b:='perform canarinho_online.round_match_xp89';
 i:=position(a in src);j:=position(b in src);if i=0 or j<=i then raise exception 'physical anchor';end if;
 src:=substring(src from 1 for i-1)||'perform canarinho_online.settle_physical90(l.id,l.season,l.round,l.due-interval ''30 min''); '||substring(src from j);
 a:='if l.round=38 and l.season=2 then update canarinho_online.leagues set state=''finished'',due=null where id=l.id;';b:='elsif l.round=38 then perform canarinho_online.make_fixtures(l.id,2);update canarinho_online.leagues set season=2,round=1';
 if position(a in src)=0 or position(b in src)=0 then raise exception 'season anchor';end if;
 src:=replace(replace(src,a,''),b,'if l.round=38 then perform canarinho_online.age_season90(l.id,l.season+1);perform canarinho_online.make_fixtures(l.id,l.season+1);update canarinho_online.leagues set season=l.season+1,round=1');
 execute src;
 select pg_get_functiondef('canarinho_online.capture_match_lineups87()'::regprocedure) into src;
 a:='''skill'',p.skill)';if position(a in src)=0 then raise exception 'snapshot anchor';end if;src:=replace(src,a,'''skill'',p.skill,''age'',p.age,''legend'',p.legend)');
 execute src;
end $$;
-- Recalculate only previously awarded round-1 match XP. Existing credits and training remain in place.
do $$
declare r record; old_player canarinho_online.players%rowtype; new_player canarinho_online.players%rowtype; delta90 numeric; prior90 numeric; corrected90 numeric;
begin
 for r in select c.league,c.season,c.round,c.club,(j->>'athlete')::uuid aid,(j->>'credited_xp')::numeric prior from canarinho_online.round_corrections89 c cross join lateral jsonb_array_elements(c.players) j where not exists(select 1 from canarinho_online.age_corrections90 z where z.league=c.league and z.season=c.season and z.round=c.round and z.athlete=(j->>'athlete')::uuid) loop
 select * into old_player from canarinho_online.players where league=r.league and athlete_id=r.aid for update;
 if not found then raise exception 'Historical athlete missing';end if;
 prior90:=r.prior; corrected90:=prior90-4+canarinho_online.match_base90(old_player.age,old_player.legend);delta90:=corrected90-prior90;
 perform canarinho_online.apply_xp90(r.league,r.aid,delta90);
 select * into new_player from canarinho_online.players where athlete_id=r.aid;
 insert into canarinho_online.age_corrections90 values(r.league,r.season,r.round,r.aid,r.club,old_player.age,prior90,corrected90,delta90,old_player.xp,new_player.xp,old_player.skill,new_player.skill);
 end loop;
end $$;

create or replace function canarinho_online.finance_rule89(lid uuid,c int,is_home boolean,won boolean,gate int)
returns jsonb language sql stable set search_path='' as $$
 with w as (
 select round(coalesce(sum(round((10+greatest(0,p.skill-50)+.025*power(greatest(0,p.skill-50),2)+.075*power(greatest(0,p.skill-85),2))*case when p.legend then 1.15 else 1 end)),0)*12/38)::int wage
 from canarinho_online.players p where p.league=lid and p.club=c
 ), support as (select wage,greatest(0,wage+75+455-722+100-1950) extra from w),
 items as(select case when is_home then greatest(gate,2700+extra) else 1950+extra end income,
 case when won then 45 else 0 end bonus,case when is_home then 205 else 455 end expense,722 tv,wage,75 admin from support)
 select to_jsonb(items)||jsonb_build_object('net',income+bonus+tv-expense-wage-admin) from items;
$$;
