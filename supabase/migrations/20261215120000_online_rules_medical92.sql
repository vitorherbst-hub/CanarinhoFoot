
SET LOCAL lock_timeout='5s';
DO $$ BEGIN IF EXISTS(SELECT 1 FROM canarinho_online.leagues l JOIN canarinho_online.live_rounds r ON r.league=l.id AND r.season=l.season AND r.round=l.round WHERE l.state='running') THEN RAISE EXCEPTION 'Rodada ao vivo'; END IF; END $$;
ALTER TABLE canarinho_online.players ADD COLUMN injury_games92 int NOT NULL DEFAULT 0 CHECK(injury_games92 BETWEEN 0 AND 30), ADD COLUMN injury_type92 text, ADD COLUMN injury_initial92 int NOT NULL DEFAULT 0, ADD COLUMN injury_loss92 int NOT NULL DEFAULT 0, ADD COLUMN injury_cost92 int NOT NULL DEFAULT 0, ADD COLUMN injury_count92 int NOT NULL DEFAULT 0, ADD COLUMN return_risk92 int NOT NULL DEFAULT 0;
ALTER TABLE canarinho_online.teams ADD COLUMN medical_level92 int NOT NULL DEFAULT 1 CHECK(medical_level92 BETWEEN 1 AND 5), ADD COLUMN medical_total92 bigint NOT NULL DEFAULT 0;
CREATE TABLE canarinho_online.medical_incidents92(league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE, season int NOT NULL, round int NOT NULL, club int NOT NULL, home int NOT NULL, athlete uuid NOT NULL, name text NOT NULL, minute int NOT NULL, type text NOT NULL, games int NOT NULL, loss int NOT NULL, cost int NOT NULL, substitute uuid, substitute_name text, PRIMARY KEY(league,season,round,athlete));
CREATE TABLE canarinho_online.medical_minutes92(league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE,season int NOT NULL,round int NOT NULL,club int NOT NULL,athlete uuid NOT NULL,name text NOT NULL,pos text NOT NULL,skill int NOT NULL,enter_minute int NOT NULL,exit_minute int NOT NULL,PRIMARY KEY(league,season,round,athlete));
CREATE TABLE canarinho_online.medical_settled92(league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE,season int NOT NULL,round int NOT NULL,PRIMARY KEY(league,season,round));
ALTER TABLE canarinho_online.medical_incidents92 ENABLE ROW LEVEL SECURITY;
ALTER TABLE canarinho_online.medical_minutes92 ENABLE ROW LEVEL SECURITY;
ALTER TABLE canarinho_online.medical_settled92 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON canarinho_online.medical_incidents92,canarinho_online.medical_minutes92,canarinho_online.medical_settled92 FROM public,anon,authenticated;
ALTER TABLE canarinho_online.events DROP CONSTRAINT events_kind_check;
ALTER TABLE canarinho_online.events ADD CONSTRAINT events_kind_check CHECK(kind IN('goal','chance','save','yellow','second_yellow','red','injury'));
CREATE OR REPLACE FUNCTION canarinho_online.settle_cards88(lid uuid,sn int,rn int)
RETURNS void LANGUAGE sql SET search_path='' AS $$
 WITH discipline AS (
  SELECT p.athlete_id,p.yellow88,p.ban88,
   count(e.id) FILTER(WHERE e.kind='yellow')::int AS cautions,
   coalesce(bool_or(e.kind='second_yellow'),false) AS second,
   coalesce(bool_or(e.kind='red'),false) AS direct
  FROM canarinho_online.players p LEFT JOIN canarinho_online.events e
   ON e.league=p.league AND e.athlete=p.athlete_id AND e.season=sn AND e.round=rn AND e.kind IN ('yellow','second_yellow','red')
  WHERE p.league=lid AND EXISTS(SELECT 1 FROM canarinho_online.matches m WHERE m.league=lid AND m.season=sn AND m.round=rn AND m.hg IS NOT NULL AND p.club IN(m.home,m.away))
  GROUP BY p.athlete_id,p.yellow88,p.ban88
 ), totals AS (SELECT *,yellow88+CASE WHEN second THEN 0 ELSE cautions END AS total_yellow FROM discipline)
 UPDATE canarinho_online.players p SET yellow88=CASE WHEN rn=38 THEN 0 ELSE t.total_yellow%3 END,
 ban88=CASE WHEN rn=38 THEN 0 ELSE least(2,greatest(0,t.ban88-1)+t.total_yellow/3+CASE WHEN t.second OR t.direct THEN 1 ELSE 0 END) END
 FROM totals t WHERE p.league=lid AND p.athlete_id=t.athlete_id;
$$;
CREATE FUNCTION canarinho_online.medical_risk92(fit int,age int,legend boolean,inj_count int,return_risk int,pos text,level int) RETURNS numeric LANGUAGE sql IMMUTABLE SET search_path='' AS $$
 SELECT least(.009,.00248+greatest(0,90-greatest(25,least(100,fit)))*.00012+greatest(0,age-29)*.00012+CASE WHEN legend THEN .00065 ELSE 0 END+CASE WHEN inj_count>0 THEN .00055 ELSE 0 END+CASE WHEN return_risk>0 THEN .00075 ELSE 0 END)*(1-.04*(level-1))*CASE WHEN pos='GOL' THEN .7 ELSE 1 END
$$;
CREATE FUNCTION canarinho_online.medical_charge92(lid uuid,c int,amount int) RETURNS void LANGUAGE plpgsql SET search_path='' AS $$
DECLARE prior text:=coalesce(current_setting('canarinho.finance_kind',true),'');
BEGIN PERFORM set_config('canarinho.finance_kind','medical',true); UPDATE canarinho_online.teams SET cash=cash-amount,medical_total92=medical_total92+amount WHERE league=lid AND club=c; PERFORM set_config('canarinho.finance_kind',prior,true); END $$;
-- Generate discipline and injuries chronologically using the same active players, including substitutes.
CREATE FUNCTION canarinho_online.generate_medical92(lid uuid,sn int,rn int,home_club int,away_club int) RETURNS void LANGUAGE plpgsql SET search_path='' AS $$
DECLARE c int; level_ int; mi int; avg_risk numeric; athlete_row record; reserve_row record; r float; raw_games int; loss_ int; cost_ int; kind_ text; games_ int; windows_ int; last_window int; changes_ int; subid uuid; subname text; card_kind text; aid uuid; nm text; cutoff timestamptz;
BEGIN
 IF EXISTS(SELECT 1 FROM canarinho_online.matches f WHERE f.league=lid AND f.season=sn AND f.round=rn AND f.home=home_club AND f.cards_recorded88) THEN RETURN; END IF;
 SELECT started-interval '30 min' INTO cutoff FROM canarinho_online.live_rounds WHERE league=lid AND season=sn AND round=rn;
 FOREACH c IN ARRAY ARRAY[home_club,away_club] LOOP
  SELECT medical_level92 INTO level_ FROM canarinho_online.teams WHERE league=lid AND club=c;
  INSERT INTO canarinho_online.medical_minutes92
  SELECT lid,sn,rn,c,(j->>'id')::uuid,j->>'name',j->>'pos',(j->>'skill')::int,1,91
  FROM canarinho_online.match_lineups87 ml CROSS JOIN LATERAL jsonb_array_elements(ml.athletes) j WHERE ml.league=lid AND ml.season=sn AND ml.round=rn AND ml.club=c;
  windows_:=0;last_window:=-1;changes_:=0;
  FOR mi IN 1..90 LOOP
   IF (SELECT count(*) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi)<=7 THEN CONTINUE; END IF;
   r:=random();
   IF r<.0246 THEN
    SELECT x.athlete,x.name INTO aid,nm FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi ORDER BY -ln(greatest(random(),1e-12))/CASE x.pos WHEN 'GOL' THEN 1 WHEN 'DEF' THEN 3 ELSE 2 END LIMIT 1;
    IF FOUND THEN
     card_kind:=CASE WHEN r<.0016 THEN 'red' WHEN EXISTS(SELECT 1 FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.athlete=aid AND e.kind='yellow') THEN 'second_yellow' ELSE 'yellow' END;
     INSERT INTO canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) VALUES(lid,sn,rn,home_club,c,mi,card_kind,aid,nm);
     IF card_kind IN('red','second_yellow') THEN UPDATE canarinho_online.medical_minutes92 SET exit_minute=mi WHERE league=lid AND season=sn AND round=rn AND athlete=aid; END IF;
    END IF;
   END IF;
   IF mi>=90 OR (SELECT count(*) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi)<=7 THEN CONTINUE;END IF;
   SELECT avg(canarinho_online.medical_risk92(greatest(25,a.fit+canarinho_online.physical90(a.age,a.legend,a.pos,true,mi-x.enter_minute)),a.age,a.legend,a.injury_count92,a.return_risk92,a.pos,level_)) INTO avg_risk FROM canarinho_online.medical_minutes92 x JOIN canarinho_online.players a ON a.athlete_id=x.athlete WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi;
   IF random()>=coalesce(avg_risk,0) THEN CONTINUE; END IF;
   SELECT a.* INTO athlete_row FROM canarinho_online.medical_minutes92 x JOIN canarinho_online.players a ON a.athlete_id=x.athlete WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi ORDER BY -ln(greatest(random(),1e-12))/canarinho_online.medical_risk92(greatest(25,a.fit+canarinho_online.physical90(a.age,a.legend,a.pos,true,mi-x.enter_minute)),a.age,a.legend,a.injury_count92,a.return_risk92,a.pos,level_) LIMIT 1;
   IF NOT FOUND THEN CONTINUE; END IF;
   r:=random(); CASE WHEN r<.36 THEN kind_:='Pancada';raw_games:=1;loss_:=0;cost_:=15; WHEN r<.63 THEN kind_:='Contratura';raw_games:=1+floor(random()*2)::int;loss_:=0;cost_:=30; WHEN r<.81 THEN kind_:='Entorse';raw_games:=2+floor(random()*3)::int;loss_:=floor(random()*2)::int;cost_:=60; WHEN r<.965 THEN kind_:='Lesão muscular';raw_games:=3+floor(random()*4)::int;loss_:=floor(random()*3)::int;cost_:=120; WHEN r<.99 THEN kind_:='Fratura';raw_games:=8+floor(random()*9)::int;loss_:=1+floor(random()*3)::int;cost_:=250; ELSE kind_:='Ligamento';raw_games:=15+floor(random()*16)::int;loss_:=2+floor(random()*4)::int;cost_:=500; END CASE;
   games_:=greatest(1,ceil(raw_games*(1-.1*(level_-1)))::int); loss_:=least(loss_,athlete_row.skill-45);
   UPDATE canarinho_online.medical_minutes92 SET exit_minute=mi WHERE league=lid AND season=sn AND round=rn AND athlete=athlete_row.athlete_id;
   subid:=NULL;subname:=NULL;
   IF changes_<5 AND (mi=45 OR last_window=mi OR windows_<3) THEN
    SELECT a.* INTO reserve_row FROM canarinho_online.players a WHERE a.league=lid AND a.club=c AND a.injury_games92=0 AND a.ban88=0 AND (a.ends IS NULL OR a.ends<=cutoff) AND NOT EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.athlete=a.athlete_id) AND (athlete_row.pos<>'GOL' OR a.pos='GOL') ORDER BY (a.pos=athlete_row.pos) DESC,a.skill*a.fit DESC,a.num LIMIT 1;
    IF FOUND THEN subid:=reserve_row.athlete_id;subname:=reserve_row.name;INSERT INTO canarinho_online.medical_minutes92 VALUES(lid,sn,rn,c,subid,reserve_row.name,reserve_row.pos,reserve_row.skill,mi,91);changes_:=changes_+1;IF mi<>45 AND last_window<>mi THEN windows_:=windows_+1;last_window:=mi;END IF; END IF;
   END IF;
   INSERT INTO canarinho_online.medical_incidents92 VALUES(lid,sn,rn,c,home_club,athlete_row.athlete_id,athlete_row.name,mi,kind_,games_,loss_,cost_,subid,subname);
   INSERT INTO canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) VALUES(lid,sn,rn,home_club,c,mi,'injury',athlete_row.athlete_id,athlete_row.name);
  END LOOP;
 END LOOP;
 UPDATE canarinho_online.matches SET cards_recorded88=true WHERE league=lid AND season=sn AND round=rn AND home=home_club;
END $$;
CREATE FUNCTION canarinho_online.medical_factor92(lid uuid,sn int,rn int,home_club int,c int,mi int) RETURNS numeric LANGUAGE sql STABLE SET search_path='' AS $$
 SELECT CASE WHEN EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c) THEN greatest(7,(SELECT count(*) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi))::numeric/11 ELSE canarinho_online.red_factor88(lid,sn,rn,home_club,c,mi) END
$$;
CREATE OR REPLACE FUNCTION canarinho_online.round_match_xp89(lid uuid,sn int,rn int) RETURNS void LANGUAGE plpgsql SET search_path='' AS $$
DECLARE a record; p canarinho_online.players%rowtype; points numeric;
BEGIN
 FOR a IN SELECT x.*,greatest(0,x.exit_minute-x.enter_minute) mins,EXISTS(SELECT 1 FROM canarinho_online.medical_incidents92 z WHERE z.league=lid AND z.season=sn AND z.round=rn AND z.athlete=x.athlete) hurt,(SELECT count(*) FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.athlete=x.athlete AND e.kind='goal') goals FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn LOOP
  SELECT * INTO p FROM canarinho_online.players WHERE athlete_id=a.athlete;
  IF FOUND AND a.mins>0 THEN points:=round((canarinho_online.match_base90(p.age,p.legend)*a.mins/90.0+least(2,a.goals)*.5)*CASE WHEN a.hurt THEN .5 ELSE 1 END,2);PERFORM canarinho_online.apply_xp90(lid,a.athlete,points);END IF;
 END LOOP;
END $$;
CREATE OR REPLACE FUNCTION canarinho_online.settle_physical90(lid uuid,sn int,rn int,cutoff timestamptz) RETURNS void LANGUAGE sql SET search_path='' AS $$
 UPDATE canarinho_online.players p SET fit=greatest(25,least(CASE WHEN injury_games92>0 THEN 60 ELSE 100 END,p.fit+canarinho_online.physical90(p.age,p.legend,p.pos,EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.athlete=p.athlete_id),coalesce((SELECT greatest(0,x.exit_minute-x.enter_minute) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.athlete=p.athlete_id),0)))) WHERE p.league=lid AND (p.ends IS NULL OR p.ends<=cutoff)
$$;
CREATE FUNCTION canarinho_online.settle_medical92(lid uuid,sn int,rn int) RETURNS void LANGUAGE plpgsql SET search_path='' AS $$
DECLARE c record; z record;
BEGIN
 INSERT INTO canarinho_online.medical_settled92 VALUES(lid,sn,rn) ON CONFLICT DO NOTHING;IF NOT FOUND THEN RETURN;END IF;
 UPDATE canarinho_online.players p SET injury_games92=greatest(0,injury_games92-1),return_risk92=CASE WHEN injury_games92=1 THEN 3 WHEN injury_games92=0 THEN greatest(0,return_risk92-1) ELSE 0 END WHERE p.league=lid;
 FOR c IN SELECT club,medical_level92 FROM canarinho_online.teams WHERE league=lid LOOP PERFORM canarinho_online.medical_charge92(lid,c.club,(ARRAY[5,12,25,45,70])[c.medical_level92]);END LOOP;
 FOR z IN SELECT * FROM canarinho_online.medical_incidents92 WHERE league=lid AND season=sn AND round=rn LOOP
 UPDATE canarinho_online.players SET injury_games92=z.games,injury_initial92=z.games,injury_type92=z.type,injury_loss92=least(z.loss,skill-45),injury_cost92=z.cost,injury_count92=injury_count92+1,return_risk92=0,skill=greatest(45,skill-z.loss),fit=least(fit,60) WHERE league=lid AND athlete_id=z.athlete;
 PERFORM canarinho_online.medical_charge92(lid,z.club,z.cost);PERFORM canarinho_online.notify(lid,z.club,'injury','Lesão',z.name||' — '||z.type||': '||z.games||' jogo(s) fora.','Médico');
 END LOOP;
END $$;
CREATE FUNCTION pg_temp.patch92(src text,a text,b text,n int DEFAULT 1) RETURNS text LANGUAGE plpgsql AS $$BEGIN IF (length(src)-length(replace(src,a,'')))/length(a)<>n THEN RAISE EXCEPTION 'Âncora mudou: %',a;END IF;RETURN replace(src,a,b);END$$;
DO $$DECLARE src text;BEGIN
 SELECT pg_get_functiondef('canarinho_online.auto_lineup(uuid,timestamptz)'::regprocedure) INTO src;src:=pg_temp.patch92(src,'p.ban88=0 and','p.injury_games92=0 and p.ban88=0 and',3);EXECUTE src;
 SELECT pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure) INTO src;
 src:=pg_temp.patch92(src,'order by q.points desc,q.gf-q.ga desc,q.gf desc,q.club','order by q.points desc,q.wins desc,q.gf-q.ga desc,q.gf desc,q.club');
 src:=pg_temp.patch92(src,'and ban88=0 and','and injury_games92=0 and ban88=0 and');
 src:=pg_temp.patch92(src,'''legend_market90'',canarinho_online.legend_market90(lid)', '''medical92'',jsonb_build_object(''level'',t.medical_level92,''total'',t.medical_total92),''legend_market90'',canarinho_online.legend_market90(lid)');
 src:=pg_temp.patch92(src,'p2.legend_end90,p2.ends','p2.legend_end90,p2.injury_games92,p2.ends');
 src:=pg_temp.patch92(src,'if not found or p.ends is not null or (select count(*)','if not found or p.injury_games92>0 or p.ends is not null or (select count(*)');
 src:=pg_temp.patch92(src,'elsif action=''buy_legend90'' then','elsif action=''medical_upgrade92'' then
 if t.medical_level92>=5 or t.cash<(array[500,1500,3000,6000])[t.medical_level92] then return jsonb_build_object(''ok'',false,''message'',''Nível máximo ou caixa insuficiente.'');end if;
 perform canarinho_online.medical_charge92(lid,t.club,(array[500,1500,3000,6000])[t.medical_level92]);update canarinho_online.teams set medical_level92=medical_level92+1 where league=lid and club=t.club;return jsonb_build_object(''ok'',true);
 elsif action=''buy_legend90'' then');EXECUTE src;
 SELECT pg_get_functiondef('canarinho_online.simulate_due()'::regprocedure) INTO src;
 src:=pg_temp.patch92(src,'perform canarinho_online.simulate_cards88(l.id,l.season,l.round,f.home,f.away);','perform canarinho_online.generate_medical92(l.id,l.season,l.round,f.home,f.away);');
 src:=pg_temp.patch92(src,'canarinho_online.red_factor88(l.id,l.season,l.round,f.home,','canarinho_online.medical_factor92(l.id,l.season,l.round,f.home,',2);
 src:=pg_temp.patch92(src,'p.num=any(t.lineup) and p.pos<>''GOL''','exists(select 1 from canarinho_online.medical_minutes92 mm where mm.league=l.id and mm.season=l.season and mm.round=l.round and mm.athlete=p.athlete_id and mm.enter_minute<=mi and mm.exit_minute>mi) and p.pos<>''GOL''');
 src:=pg_temp.patch92(src,'perform canarinho_online.settle_cards88(l.id,l.season,l.round);','perform canarinho_online.settle_cards88(l.id,l.season,l.round); perform canarinho_online.settle_medical92(l.id,l.season,l.round);');EXECUTE src;
 SELECT pg_get_functiondef('canarinho_online.age_season90(uuid,int)'::regprocedure) INTO src;src:=pg_temp.patch92(src,'age=age+1,fit=100','age=age+1,fit=case when injury_games92>0 then fit else 100 end');EXECUTE src;
 SELECT pg_get_functiondef('canarinho_online.calendar_report87(jsonb)'::regprocedure) INTO src;
 src:=pg_temp.patch92(src,'''subs'',null,''venue''','''injuries'',case when f.cards_recorded88 then (select coalesce(jsonb_agg(jsonb_build_array(case when z.club=f.home then 0 else 1 end,z.minute,z.name,z.type,z.games,z.loss,z.cost) order by z.minute),''[]''::jsonb) from canarinho_online.medical_incidents92 z where z.league=lid and z.season=sn and z.round=rn and z.home=f.home) else null end,''subs'',(select coalesce(jsonb_agg(jsonb_build_array(case when z.club=f.home then 0 else 1 end,z.minute,z.name,z.substitute_name) order by z.minute),''[]''::jsonb) from canarinho_online.medical_incidents92 z where z.league=lid and z.season=sn and z.round=rn and z.home=f.home and z.substitute is not null),''venue''');EXECUTE src;
END $$;
-- Historical report uses recorded minute intervals, including entrants. Fall back to legacy snapshots.
ALTER FUNCTION canarinho_online.report_line87(uuid,int,int,int,int,int,int) RENAME TO report_line_legacy92;
CREATE FUNCTION canarinho_online.report_line87(lid uuid,sn int,rn int,home_club int,team int,score int,against int)
RETURNS jsonb LANGUAGE sql STABLE SET search_path='' AS $$
 SELECT CASE WHEN EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=team)
 THEN (SELECT coalesce(jsonb_agg(jsonb_build_array(jsonb_build_array(x.name,x.pos,round(greatest(4::numeric,least(10::numeric,6+(x.skill-75)*.025+case when score>against then .6 when score<against then -.35 else 0 end+n.goals*.95+case when x.pos IN('GOL','DEF') AND against=0 then .45 else 0 end)),1),greatest(0,x.exit_minute-x.enter_minute),n.goals),x.enter_minute=1) ORDER BY x.enter_minute,x.pos,x.name),'[]'::jsonb) FROM canarinho_online.medical_minutes92 x CROSS JOIN LATERAL (SELECT count(*)::int goals FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.home=home_club AND e.club=team AND e.athlete=x.athlete AND e.kind='goal') n WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=team)
 ELSE canarinho_online.report_line_legacy92(lid,sn,rn,home_club,team,score,against) END
$$;
REVOKE ALL ON FUNCTION canarinho_online.settle_cards88(uuid,int,int),canarinho_online.medical_risk92(int,int,boolean,int,int,text,int),canarinho_online.medical_charge92(uuid,int,int),canarinho_online.generate_medical92(uuid,int,int,int,int),canarinho_online.medical_factor92(uuid,int,int,int,int,int),canarinho_online.settle_medical92(uuid,int,int),canarinho_online.report_line87(uuid,int,int,int,int,int,int),canarinho_online.report_line_legacy92(uuid,int,int,int,int,int,int) FROM public,anon,authenticated;
