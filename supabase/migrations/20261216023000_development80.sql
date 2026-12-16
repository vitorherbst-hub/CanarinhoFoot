-- V80: persistent rolling form in the private Online schema. Existing rows keep their attributes.
ALTER TABLE canarinho_online.players ADD COLUMN IF NOT EXISTS form_notes80 numeric[] NOT NULL DEFAULT '{}', ADD COLUMN IF NOT EXISTS form_round80 text, ADD COLUMN IF NOT EXISTS form_year80 integer, ADD COLUMN IF NOT EXISTS form_raises80 integer NOT NULL DEFAULT 0, ADD COLUMN IF NOT EXISTS form_since80 integer NOT NULL DEFAULT 5, ADD COLUMN IF NOT EXISTS last_training80 jsonb;
CREATE OR REPLACE FUNCTION canarinho_online.form_limit80(age integer,pos text) RETURNS integer LANGUAGE sql IMMUTABLE SET search_path TO '' AS $$ SELECT CASE WHEN age-CASE WHEN pos='GOL' THEN 2 ELSE 0 END<=23 THEN 3 WHEN age-CASE WHEN pos='GOL' THEN 2 ELSE 0 END<=28 THEN 2 WHEN age-CASE WHEN pos='GOL' THEN 2 ELSE 0 END<=37 THEN 1 ELSE 0 END $$;
CREATE OR REPLACE FUNCTION canarinho_online.record_form80(lid uuid, aid uuid, sn integer, rn integer, note numeric) RETURNS void LANGUAGE plpgsql SET search_path TO '' AS $$
DECLARE p canarinho_online.players%rowtype; notes numeric[]; a integer; threshold numeric; good integer; mean numeric; raises integer; since integer; cap integer; inc integer:=0;
BEGIN
 SELECT * INTO p FROM canarinho_online.players WHERE league=lid AND athlete_id=aid FOR UPDATE;
 IF NOT FOUND OR p.legend OR note IS NULL OR p.form_round80=sn::text||':'||rn::text THEN RETURN; END IF;
 notes:=array_append(p.form_notes80,note); IF cardinality(notes)>5 THEN notes:=notes[cardinality(notes)-4:cardinality(notes)]; END IF;
 raises:=CASE WHEN p.form_year80=sn THEN p.form_raises80 ELSE 0 END; since:=p.form_since80+1; a:=p.age-CASE WHEN p.pos='GOL' THEN 2 ELSE 0 END;
 threshold:=CASE WHEN a>=32 THEN 7.4 WHEN a>=29 THEN 7.1 WHEN p.pos IN ('GOL','DEF') THEN 6.8 ELSE 6.9 END;
 SELECT count(*) FILTER(WHERE n>=threshold),avg(n) INTO good,mean FROM unnest(notes) n;
 cap:=least(99,greatest(p.skill,p.potential));
 IF cardinality(notes)>=3 AND good>=3 AND mean>=threshold AND since>=5 AND raises<canarinho_online.form_limit80(p.age,p.pos) AND cap<99 AND cap-p.skill<=2 THEN inc:=1; raises:=raises+1; since:=0; END IF;
 UPDATE canarinho_online.players SET form_notes80=notes,form_round80=sn::text||':'||rn::text,form_year80=sn,form_raises80=raises,form_since80=since,potential=CASE WHEN inc=1 THEN cap+1 ELSE potential END WHERE league=lid AND athlete_id=aid;
END $$;
REVOKE ALL ON FUNCTION canarinho_online.record_form80(uuid,uuid,integer,integer,numeric) FROM PUBLIC,anon,authenticated;
REVOKE ALL ON FUNCTION canarinho_online.form_limit80(integer,text) FROM PUBLIC,anon,authenticated;
CREATE OR REPLACE FUNCTION canarinho_online.round_match_xp89(lid uuid, sn integer, rn integer) RETURNS void LANGUAGE plpgsql SET search_path TO '' AS $$
DECLARE a record; p canarinho_online.players%rowtype; points numeric; scored integer; conceded integer; note numeric;
BEGIN
 FOR a IN SELECT x.*,greatest(0,x.exit_minute-x.enter_minute) mins,EXISTS(SELECT 1 FROM canarinho_online.medical_incidents92 z WHERE z.league=lid AND z.season=sn AND z.round=rn AND z.athlete=x.athlete) hurt,(SELECT count(*) FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.athlete=x.athlete AND e.kind='goal') goals FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn LOOP
  SELECT * INTO p FROM canarinho_online.players WHERE athlete_id=a.athlete;
  IF FOUND AND a.mins>0 THEN
   IF a.mins>=45 THEN
    SELECT CASE WHEN home=a.club THEN hg ELSE ag END,CASE WHEN home=a.club THEN ag ELSE hg END INTO scored,conceded FROM canarinho_online.matches WHERE league=lid AND season=sn AND round=rn AND (home=a.club OR away=a.club) LIMIT 1;
    IF scored IS NOT NULL AND conceded IS NOT NULL THEN note:=round(greatest(4::numeric,least(10::numeric,6+(a.skill-75)*.025+case when scored>conceded then .6 when scored<conceded then -.35 else 0 end+a.goals*.95+case when a.pos IN('GOL','DEF') AND conceded=0 then .45 else 0 end)),1);PERFORM canarinho_online.record_form80(lid,a.athlete,sn,rn,note); END IF;
   END IF;
   points:=round((canarinho_online.match_base90(p.age,p.legend)*a.mins/90.0+least(2,a.goals)*.5)*CASE WHEN a.hurt THEN .5 ELSE 1 END,2);PERFORM canarinho_online.apply_xp90(lid,a.athlete,points);
  END IF;
 END LOOP;
END $$;
CREATE OR REPLACE FUNCTION canarinho_online.complete_training(lid uuid, at_time timestamp with time zone) RETURNS void LANGUAGE plpgsql SET search_path TO '' AS $$
DECLARE p canarinho_online.players%rowtype; points numeric; result_skill integer; result_fit integer; result_xp numeric;
BEGIN
 FOR p IN SELECT * FROM canarinho_online.players WHERE league=lid AND ends<=at_time FOR UPDATE LOOP
  points:=0;
  IF p.training='recovery' THEN UPDATE canarinho_online.players SET fit=least(100,fit+20) WHERE athlete_id=p.athlete_id;
  ELSE points:=case when p.legacy_training90 then canarinho_online.xp_need90(p.skill)*(case p.training when 'intensive' then 3 when 'tactical' then 2 else 1 end)/5.0 else canarinho_online.train_base90(p.age,p.legend)*(case when p.training='intensive' then 2 else 1 end) end;PERFORM canarinho_online.apply_xp90(lid,p.athlete_id,points); END IF;
  SELECT skill,fit,xp INTO result_skill,result_fit,result_xp FROM canarinho_online.players WHERE athlete_id=p.athlete_id;
  UPDATE canarinho_online.players SET last_training80=jsonb_build_object('kind',p.training,'points',points,'skill_before',p.skill,'skill_after',result_skill,'fit_before',p.fit,'fit_after',result_fit,'xp_after',result_xp),training=null,ends=null,legacy_training90=false WHERE athlete_id=p.athlete_id;
 END LOOP;
END $$;
-- Change only the ordinary age decline expression, preserving retirement and legend behavior.
DO $migration$
DECLARE src text; old text:='when not legend and age+1>=34 then 1 else 0 end'; new text:='when not legend and age+1-(case when pos=''GOL'' then 2 else 0 end)>=36 then 2 when not legend and age+1-(case when pos=''GOL'' then 2 else 0 end)>=32 then 1 else 0 end';
BEGIN src:=pg_get_functiondef('canarinho_online.age_season90(uuid,integer)'::regprocedure);IF strpos(src,new)>0 THEN RETURN; END IF;IF (length(src)-length(replace(src,old,'')))<>length(old) THEN RAISE EXCEPTION 'Unexpected age_season90 body'; END IF;EXECUTE replace(src,old,new);END $migration$;
