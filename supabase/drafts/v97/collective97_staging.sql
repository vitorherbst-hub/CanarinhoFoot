-- DRAFT ONLY: isolated staging after V96, never production. Not executed.
BEGIN;
SET LOCAL lock_timeout='5s';
DO $$ BEGIN
 IF current_setting('canarinho.staging_v97',true) IS DISTINCT FROM 'yes' THEN RAISE EXCEPTION 'V97 somente staging autorizado'; END IF;
 IF to_regclass('canarinho_online.bench87') IS NULL OR strpos(pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure),$a$'roster96',true$a$)=0 THEN RAISE EXCEPTION 'V96 primeiro'; END IF;
END $$;
LOCK TABLE canarinho_online.leagues IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN IF EXISTS(SELECT 1 FROM canarinho_online.leagues l JOIN canarinho_online.live_rounds r ON r.league=l.id AND r.season=l.season AND r.round=l.round WHERE l.state='running') THEN RAISE EXCEPTION 'Rodada ao vivo'; END IF; END $$;
CREATE TABLE canarinho_online.collective97(
 league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE,
 club int NOT NULL, season int NOT NULL, round int NOT NULL,
 kind text NOT NULL CHECK(kind='recovery'), cost int NOT NULL CHECK(cost=110),
 PRIMARY KEY(league,club,season,round));
ALTER TABLE canarinho_online.collective97 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON canarinho_online.collective97 FROM PUBLIC,anon,authenticated;
CREATE FUNCTION pg_temp.patch97(src text, old text, new text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN IF length(src)-length(replace(src,old,''))<>length(old) THEN RAISE EXCEPTION 'Unexpected V97 anchor: %',old; END IF; RETURN replace(src,old,new); END $$;
DO $migration$
DECLARE src text;
BEGIN
 src:=pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure);
 src:=pg_temp.patch97(src,$old$'roster96',true,'bench87'$old$,$new$'roster96',true,'collective97',jsonb_build_object('enabled',true,'used',exists(select 1 from canarinho_online.collective97 cc where cc.league=lid and cc.club=t.club and cc.season=l.season and cc.round=l.round)),'bench87'$new$);
 src:=pg_temp.patch97(src,$old$elsif action='train' then$old$,$new$elsif action='collective97' then
  -- Existing API verifies auth.uid, membership, league lock, season, round, cutoff and settles expired individual training.
  IF d->>'kind' IS DISTINCT FROM 'recovery' OR clock_timestamp()>=l.due-interval '30 min' OR t.cash<110 THEN RETURN jsonb_build_object('ok',false,'message','Sessão inválida, prazo encerrado ou caixa insuficiente.'); END IF;
  IF EXISTS(SELECT 1 FROM canarinho_online.collective97 cc WHERE cc.league=lid AND cc.club=t.club AND cc.season=l.season AND cc.round=l.round) THEN RETURN jsonb_build_object('ok',false,'message','Sessão já utilizada.'); END IF;
  IF NOT EXISTS(SELECT 1 FROM canarinho_online.players pp WHERE pp.league=lid AND pp.club=t.club AND pp.ends IS NULL AND pp.injury_games92=0 AND pp.fit<100) THEN RETURN jsonb_build_object('ok',false,'message','Nenhum atleta elegível.'); END IF;
  INSERT INTO canarinho_online.collective97(league,club,season,round,kind,cost) VALUES(lid,t.club,l.season,l.round,'recovery',110);
  UPDATE canarinho_online.players SET fit=least(100,fit+9) WHERE league=lid AND club=t.club AND ends IS NULL AND injury_games92=0 AND fit<100;
  PERFORM set_config('canarinho.finance_kind','training',true);
  UPDATE canarinho_online.teams SET cash=cash-110 WHERE league=lid AND club=t.club;
  PERFORM set_config('canarinho.finance_kind','',true);
  PERFORM canarinho_online.notify(lid,t.club,'training','Recuperação coletiva','Sessão coletiva concluída. Físico recuperado nos atletas elegíveis.','Treino');
  RETURN jsonb_build_object('ok',true);
 elsif action='train' then$new$);
 src:=pg_temp.patch97(src,$old$select * into p from canarinho_online.players where league=lid and club=t.club and num=n;$old$,$new$select * into p from canarinho_online.players where league=lid and club=t.club and num=n;
  IF d ? 'athlete97' AND (NOT FOUND OR d->>'athlete97' IS DISTINCT FROM p.athlete_id::text) THEN RETURN jsonb_build_object('ok',false,'message','Atleta alterado. Atualize a seleção.'); END IF;$new$);
 EXECUTE src;
END $migration$;
COMMIT;
