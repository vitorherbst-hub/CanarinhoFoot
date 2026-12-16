-- V97 OPTIONAL DRAFT: staging only, after roster96_staging and collective97_staging.
-- Enable ONLY a disposable synthetic league by inserting its id into chemistry97_enabled.
-- Not executed. No production migration. Disable by deleting the opt-in row in staging.
BEGIN;
SET LOCAL lock_timeout='5s';
DO $$ BEGIN
 IF current_setting('canarinho.staging_v97',true) IS DISTINCT FROM 'yes' THEN RAISE EXCEPTION 'V97 somente staging autorizado'; END IF;
 IF to_regclass('canarinho_online.collective97') IS NULL THEN RAISE EXCEPTION 'Executar primeiro os drafts V96 e coletivo V97'; END IF;
 IF md5(pg_get_functiondef('canarinho_online.power(uuid,integer,timestamp with time zone)'::regprocedure)) <> 'ac689b57c5733bde013ca67f49b52b08' OR md5(pg_get_functiondef('canarinho_online.complete_training(uuid,timestamp with time zone)'::regprocedure)) <> '60a0e74c41998df458612bc25c01e0b8' OR md5(pg_get_functiondef('canarinho_online.simulate_due()'::regprocedure)) <> '2575cdb0321400e4d1e95543a7eb7d6e' THEN RAISE EXCEPTION 'Motor divergente: revisar fingerprints'; END IF;
END $$;
LOCK TABLE canarinho_online.leagues IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN IF EXISTS(SELECT 1 FROM canarinho_online.leagues l JOIN canarinho_online.live_rounds r ON r.league=l.id AND r.season=l.season AND r.round=l.round WHERE l.state='running') THEN RAISE EXCEPTION 'Rodada ao vivo'; END IF; END $$;
CREATE TABLE canarinho_online.chemistry97_enabled(league uuid PRIMARY KEY REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE);
CREATE TABLE canarinho_online.chemistry97(league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE, club int NOT NULL, score int NOT NULL CHECK(score BETWEEN 0 AND 100), roster uuid[] NOT NULL, last_xi uuid[] NOT NULL DEFAULT '{}', last_season int, last_round int, PRIMARY KEY(league,club));
ALTER TABLE canarinho_online.chemistry97_enabled ENABLE ROW LEVEL SECURITY;
ALTER TABLE canarinho_online.chemistry97 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON canarinho_online.chemistry97_enabled,canarinho_online.chemistry97 FROM PUBLIC,anon,authenticated;
ALTER TABLE canarinho_online.players ADD COLUMN morale97 integer NOT NULL DEFAULT 70 CHECK(morale97 BETWEEN 0 AND 100);
ALTER TABLE canarinho_online.collective97 DROP CONSTRAINT collective97_kind_check, DROP CONSTRAINT collective97_cost_check;
ALTER TABLE canarinho_online.collective97 ADD CHECK((kind='recovery' AND cost=110) OR (kind='light' AND cost=75) OR (kind='medium' AND cost=150) OR (kind='intense' AND cost=250));
CREATE FUNCTION canarinho_online.chemistry97_roster(lid uuid, c int) RETURNS uuid[] LANGUAGE sql STABLE SET search_path='' AS $$ SELECT coalesce(array_agg(athlete_id ORDER BY athlete_id),'{}'::uuid[]) FROM canarinho_online.players WHERE league=lid AND club=c $$;
CREATE FUNCTION canarinho_online.chemistry97_xi(lid uuid, c int) RETURNS uuid[] LANGUAGE sql STABLE SET search_path='' AS $$ SELECT coalesce(array_agg(p.athlete_id ORDER BY p.athlete_id),'{}'::uuid[]) FROM canarinho_online.players p JOIN canarinho_online.teams t USING(league,club) WHERE p.league=lid AND p.club=c AND p.num=ANY(t.lineup) $$;
CREATE FUNCTION canarinho_online.chemistry97_view(lid uuid, c int) RETURNS jsonb LANGUAGE plpgsql STABLE SET search_path='' AS $$
DECLARE st canarinho_online.chemistry97%rowtype; rr uuid[]; xi uuid[]; base int:=60; added int:=0; removed int:=0; changes int:=0; effective int;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM canarinho_online.chemistry97_enabled WHERE league=lid) THEN RETURN NULL; END IF;
 rr:=canarinho_online.chemistry97_roster(lid,c); xi:=canarinho_online.chemistry97_xi(lid,c);
 SELECT * INTO st FROM canarinho_online.chemistry97 WHERE league=lid AND club=c;
 IF FOUND THEN
  SELECT count(*) INTO added FROM unnest(rr) u(id) WHERE NOT(id=ANY(st.roster));
  SELECT count(*) INTO removed FROM unnest(st.roster) u(id) WHERE NOT(id=ANY(rr));
  base:=greatest(0,st.score-least(15,added*2+removed));
  IF cardinality(st.last_xi)=11 AND cardinality(xi)=11 THEN SELECT count(*) INTO changes FROM unnest(xi) u(id) WHERE NOT(id=ANY(st.last_xi)); END IF;
 END IF;
 effective:=greatest(0,base-least(8,changes));
 RETURN jsonb_build_object('enabled',true,'base',base,'effective',effective,'changes',changes);
END $$;
CREATE FUNCTION canarinho_online.chemistry97_factor(lid uuid,c int) RETURNS numeric LANGUAGE sql STABLE SET search_path='' AS $$ SELECT CASE WHEN s<=30 THEN .90 WHEN s<=50 THEN .95 WHEN s<=70 THEN 1 WHEN s<=85 THEN 1.05 WHEN s<=100 THEN 1.10 ELSE 1 END FROM (SELECT (canarinho_online.chemistry97_view(lid,c)->>'effective')::int s) q $$;
CREATE FUNCTION canarinho_online.chemistry97_session(lid uuid,c int,sn int,rn int,plan text) RETURNS jsonb LANGUAGE plpgsql SET search_path='' AS $$
DECLARE state jsonb; cost_ int; gain_ int; score_ int; cash_ int;
BEGIN
 -- Called solely by the membership/league-locked API, after cutoff and round validation.
 state:=canarinho_online.chemistry97_view(lid,c);
 CASE plan WHEN 'light' THEN cost_:=75;gain_:=3; WHEN 'medium' THEN cost_:=150;gain_:=6; WHEN 'intense' THEN cost_:=250;gain_:=10; ELSE RETURN jsonb_build_object('ok',false,'message','Plano inválido.'); END CASE;
 IF state IS NULL THEN RETURN jsonb_build_object('ok',false,'message','Entrosamento indisponível.'); END IF;
 SELECT cash INTO cash_ FROM canarinho_online.teams WHERE league=lid AND club=c FOR UPDATE;
 score_:=(state->>'base')::int;
 IF cash_<cost_ OR score_>=100 OR EXISTS(SELECT 1 FROM canarinho_online.collective97 WHERE league=lid AND club=c AND season=sn AND round=rn) THEN RETURN jsonb_build_object('ok',false,'message','Sem caixa, entrosamento máximo ou sessão utilizada.'); END IF;
 INSERT INTO canarinho_online.collective97(league,club,season,round,kind,cost) VALUES(lid,c,sn,rn,plan,cost_);
 INSERT INTO canarinho_online.chemistry97(league,club,score,roster) VALUES(lid,c,least(100,score_+gain_),canarinho_online.chemistry97_roster(lid,c)) ON CONFLICT(league,club) DO UPDATE SET score=excluded.score,roster=excluded.roster;
 PERFORM set_config('canarinho.finance_kind','training',true);
 UPDATE canarinho_online.teams SET cash=cash-cost_ WHERE league=lid AND club=c;
 PERFORM set_config('canarinho.finance_kind','',true);
 RETURN jsonb_build_object('ok',true);
END $$;
CREATE FUNCTION canarinho_online.chemistry97_settle() RETURNS trigger LANGUAGE plpgsql SET search_path='' AS $$
DECLARE c int; st jsonb; score_ int; changes int; won boolean; drew boolean; xi uuid[];
BEGIN
 IF NEW.hg IS NULL OR NEW.ag IS NULL OR (OLD.hg IS NOT NULL AND OLD.ag IS NOT NULL) OR NOT EXISTS(SELECT 1 FROM canarinho_online.chemistry97_enabled WHERE league=NEW.league) THEN RETURN NEW; END IF;
 FOREACH c IN ARRAY ARRAY[NEW.home,NEW.away] LOOP
  IF EXISTS(SELECT 1 FROM canarinho_online.chemistry97 z WHERE z.league=NEW.league AND z.club=c AND (z.last_season,z.last_round)>=(NEW.season,NEW.round)) THEN CONTINUE; END IF;
  st:=canarinho_online.chemistry97_view(NEW.league,c); xi:=canarinho_online.chemistry97_xi(NEW.league,c); changes:=(st->>'changes')::int;
  score_:=least(100,(st->>'base')::int+CASE WHEN cardinality(xi)<>11 THEN 0 WHEN changes<=1 THEN 3 WHEN changes<=5 THEN 2 ELSE 1 END);
  INSERT INTO canarinho_online.chemistry97(league,club,score,roster,last_xi,last_season,last_round) VALUES(NEW.league,c,score_,canarinho_online.chemistry97_roster(NEW.league,c),xi,NEW.season,NEW.round) ON CONFLICT(league,club) DO UPDATE SET score=excluded.score,roster=excluded.roster,last_xi=excluded.last_xi,last_season=excluded.last_season,last_round=excluded.last_round;
  drew:=NEW.hg=NEW.ag;won:=(c=NEW.home AND NEW.hg>NEW.ag) OR (c=NEW.away AND NEW.ag>NEW.hg);
  UPDATE canarinho_online.players p SET morale97=greatest(20,least(100,p.morale97+CASE WHEN won THEN 4 WHEN drew THEN 0 ELSE -3 END)) WHERE p.league=NEW.league AND p.club=c AND EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 mm WHERE mm.league=NEW.league AND mm.season=NEW.season AND mm.round=NEW.round AND mm.club=c AND mm.athlete=p.athlete_id AND mm.exit_minute>mm.enter_minute);
 END LOOP;
 RETURN NEW;
END $$;
CREATE TRIGGER chemistry97_settle AFTER UPDATE OF hg,ag ON canarinho_online.matches FOR EACH ROW EXECUTE FUNCTION canarinho_online.chemistry97_settle();
CREATE FUNCTION pg_temp.patch_chem97(src text,old text,new text) RETURNS text LANGUAGE plpgsql AS $$ BEGIN IF length(src)-length(replace(src,old,''))<>length(old) THEN RAISE EXCEPTION 'Ancora V97 divergente: %',old; END IF; RETURN replace(src,old,new); END $$;
DO $$ DECLARE src text; BEGIN
 src:=pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure);
 src:=pg_temp.patch_chem97(src,$a$'roster96',true,'collective97'$a$,$b$'roster96',true,'chemistry97',canarinho_online.chemistry97_view(lid,t.club),'collective97'$b$);
 src:=pg_temp.patch_chem97(src,$a$elsif action='collective97' then$a$,$b$elsif action='collective97' then
  IF d->>'kind' IN ('light','medium','intense') THEN
   IF clock_timestamp()>=l.due-interval '30 min' THEN RETURN jsonb_build_object('ok',false,'message','Prazo encerrado.'); END IF;
   RETURN canarinho_online.chemistry97_session(lid,t.club,l.season,l.round,d->>'kind');
  END IF;$b$);
 EXECUTE src;
 src:=pg_get_functiondef('canarinho_online.power(uuid,integer,timestamp with time zone)'::regprocedure);
 src:=pg_temp.patch_chem97(src,$a$select coalesce(sum(p.skill*(0.7+p.fit*0.003))/11,65)$a$,$b$select coalesce(sum(p.skill*(0.7+p.fit*0.003)*CASE WHEN EXISTS(SELECT 1 FROM canarinho_online.chemistry97_enabled WHERE league=lid) THEN (.94+.06*p.morale97/70.0) ELSE 1 END)/11,65)*canarinho_online.chemistry97_factor(lid,team)$b$);
 EXECUTE src;
 src:=pg_get_functiondef('canarinho_online.complete_training(uuid,timestamp with time zone)'::regprocedure);
 src:=pg_temp.patch_chem97(src,$a$SELECT skill,fit,xp INTO result_skill,result_fit,result_xp FROM canarinho_online.players WHERE athlete_id=p.athlete_id;$a$,$b$IF p.training='tactical' AND EXISTS(SELECT 1 FROM canarinho_online.chemistry97_enabled WHERE league=lid) THEN UPDATE canarinho_online.players SET morale97=least(100,morale97+8) WHERE athlete_id=p.athlete_id; END IF;
  SELECT skill,fit,xp INTO result_skill,result_fit,result_xp FROM canarinho_online.players WHERE athlete_id=p.athlete_id;$b$);
 EXECUTE src;
END $$;
REVOKE ALL ON FUNCTION canarinho_online.chemistry97_roster(uuid,int),canarinho_online.chemistry97_xi(uuid,int),canarinho_online.chemistry97_view(uuid,int),canarinho_online.chemistry97_factor(uuid,int),canarinho_online.chemistry97_session(uuid,int,int,int,text),canarinho_online.chemistry97_settle() FROM PUBLIC,anon,authenticated;
COMMIT;
