CREATE OR REPLACE FUNCTION canarinho_online.medical_risk92(fit int,age int,legend boolean,inj_count int,return_risk int,pos text,level int) RETURNS numeric LANGUAGE sql IMMUTABLE SET search_path='' AS $$
 SELECT least(.00405,.001116+greatest(0,90-greatest(25,least(100,fit)))*.000054+greatest(0,age-29)*.000054+CASE WHEN legend THEN .0002925 ELSE 0 END+CASE WHEN inj_count>0 THEN .000099 ELSE 0 END+CASE WHEN return_risk>0 THEN .000135 ELSE 0 END)*(1-.04*(level-1))*CASE WHEN pos='GOL' THEN .7 ELSE 1 END
$$;
CREATE OR REPLACE FUNCTION canarinho_online.generate_medical92(lid uuid,sn int,rn int,home_club int,away_club int) RETURNS void LANGUAGE plpgsql SET search_path='' AS $$
DECLARE c int; level_ int; mi int; avg_risk numeric; athlete_row record; reserve_row record; r float; raw_games int; loss_ int; cost_ int; kind_ text; games_ int; windows_ int; last_window int; changes_ int; subid uuid; subname text; card_kind text; aid uuid; nm text; cutoff timestamptz; reds_ int; injuries_ int;
BEGIN
 IF EXISTS(SELECT 1 FROM canarinho_online.matches f WHERE f.league=lid AND f.season=sn AND f.round=rn AND f.home=home_club AND f.cards_recorded88) THEN RETURN; END IF;
 SELECT started-interval '30 min' INTO cutoff FROM canarinho_online.live_rounds WHERE league=lid AND season=sn AND round=rn;
 FOREACH c IN ARRAY ARRAY[home_club,away_club] LOOP
  SELECT medical_level92 INTO level_ FROM canarinho_online.teams WHERE league=lid AND club=c;
  INSERT INTO canarinho_online.medical_minutes92
  SELECT lid,sn,rn,c,(j->>'id')::uuid,j->>'name',j->>'pos',(j->>'skill')::int,1,91
  FROM canarinho_online.match_lineups87 ml CROSS JOIN LATERAL jsonb_array_elements(ml.athletes) j WHERE ml.league=lid AND ml.season=sn AND ml.round=rn AND ml.club=c;
  windows_:=0;last_window:=-1;changes_:=0;reds_:=0;injuries_:=0;
  FOR mi IN 1..90 LOOP
   IF (SELECT count(*) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi)<=7 THEN CONTINUE; END IF;
   r:=random();
   IF r<.01888 THEN
    SELECT x.athlete,x.name INTO aid,nm FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi ORDER BY -ln(greatest(random(),1e-12))/CASE x.pos WHEN 'GOL' THEN 1 WHEN 'DEF' THEN 3 ELSE 2 END LIMIT 1;
    IF FOUND THEN
     card_kind:=CASE WHEN r<.00048 THEN 'red' WHEN EXISTS(SELECT 1 FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.athlete=aid AND e.kind='yellow') THEN 'second_yellow' ELSE 'yellow' END;
     IF card_kind='yellow' OR random() < (CASE WHEN reds_>0 THEN .25 ELSE 1 END)*(CASE WHEN card_kind='second_yellow' THEN .35 ELSE 1 END) THEN
     INSERT INTO canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) VALUES(lid,sn,rn,home_club,c,mi,card_kind,aid,nm);
     IF card_kind IN('red','second_yellow') THEN reds_:=reds_+1; UPDATE canarinho_online.medical_minutes92 SET exit_minute=mi WHERE league=lid AND season=sn AND round=rn AND athlete=aid; END IF;
     END IF;
    END IF;
   END IF;
   IF mi>=90 OR (SELECT count(*) FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi)<=7 THEN CONTINUE;END IF;
   SELECT avg(canarinho_online.medical_risk92(greatest(25,a.fit+canarinho_online.physical90(a.age,a.legend,a.pos,true,mi-x.enter_minute)),a.age,a.legend,a.injury_count92,a.return_risk92,a.pos,level_)) INTO avg_risk FROM canarinho_online.medical_minutes92 x JOIN canarinho_online.players a ON a.athlete_id=x.athlete WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi;
   IF injuries_>=2 OR random()>=coalesce(avg_risk,0)*(CASE WHEN injuries_>0 THEN .25 ELSE 1 END) THEN CONTINUE; END IF;
   SELECT a.* INTO athlete_row FROM canarinho_online.medical_minutes92 x JOIN canarinho_online.players a ON a.athlete_id=x.athlete WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.club=c AND x.enter_minute<=mi AND x.exit_minute>mi ORDER BY -ln(greatest(random(),1e-12))/canarinho_online.medical_risk92(greatest(25,a.fit+canarinho_online.physical90(a.age,a.legend,a.pos,true,mi-x.enter_minute)),a.age,a.legend,a.injury_count92,a.return_risk92,a.pos,level_) LIMIT 1;
   IF NOT FOUND THEN CONTINUE; END IF;
   r:=random(); CASE WHEN r<.55 THEN kind_:='Pancada';raw_games:=1;loss_:=0;cost_:=15; WHEN r<.80 THEN kind_:='Contratura';raw_games:=1+floor(random()*2)::int;loss_:=0;cost_:=30; WHEN r<.93 THEN kind_:='Entorse';raw_games:=2+floor(random()*2)::int;loss_:=floor(random()*2)::int;cost_:=60; WHEN r<.99 THEN kind_:='Lesão muscular';raw_games:=3+floor(random()*3)::int;loss_:=floor(random()*3)::int;cost_:=120; WHEN r<.998 THEN kind_:='Fratura';raw_games:=6+floor(random()*5)::int;loss_:=1+floor(random()*3)::int;cost_:=250; ELSE kind_:='Ligamento';raw_games:=12+floor(random()*9)::int;loss_:=2+floor(random()*4)::int;cost_:=500; END CASE;
   games_:=greatest(1,ceil(raw_games*(1-.1*(level_-1)))::int); loss_:=least(loss_,athlete_row.skill-45);
   UPDATE canarinho_online.medical_minutes92 SET exit_minute=mi WHERE league=lid AND season=sn AND round=rn AND athlete=athlete_row.athlete_id;
   subid:=NULL;subname:=NULL;
   IF changes_<5 AND (mi=45 OR last_window=mi OR windows_<3) THEN
    SELECT a.* INTO reserve_row FROM canarinho_online.players a WHERE a.league=lid AND a.club=c AND a.injury_games92=0 AND a.ban88=0 AND (a.ends IS NULL OR a.ends<=cutoff) AND NOT EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.athlete=a.athlete_id) AND (athlete_row.pos<>'GOL' OR a.pos='GOL') ORDER BY (a.pos=athlete_row.pos) DESC,a.skill*a.fit DESC,a.num LIMIT 1;
    IF FOUND THEN subid:=reserve_row.athlete_id;subname:=reserve_row.name;INSERT INTO canarinho_online.medical_minutes92 VALUES(lid,sn,rn,c,subid,reserve_row.name,reserve_row.pos,reserve_row.skill,mi,91);changes_:=changes_+1;IF mi<>45 AND last_window<>mi THEN windows_:=windows_+1;last_window:=mi;END IF; END IF;
   END IF;
   injuries_:=injuries_+1;
   INSERT INTO canarinho_online.medical_incidents92 VALUES(lid,sn,rn,c,home_club,athlete_row.athlete_id,athlete_row.name,mi,kind_,games_,loss_,cost_,subid,subname);
   INSERT INTO canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) VALUES(lid,sn,rn,home_club,c,mi,'injury',athlete_row.athlete_id,athlete_row.name);
  END LOOP;
 END LOOP;
 UPDATE canarinho_online.matches SET cards_recorded88=true WHERE league=lid AND season=sn AND round=rn AND home=home_club;
END $$;
