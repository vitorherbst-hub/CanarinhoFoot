-- V87 candidate only. Apply in isolated staging after comparing deployed function definitions.
-- Atomic transaction: abort if anchors or active rounds are unexpected.
BEGIN;
SET LOCAL lock_timeout='5s';
LOCK TABLE canarinho_online.leagues IN SHARE ROW EXCLUSIVE MODE;
DO $$ BEGIN IF EXISTS(SELECT 1 FROM canarinho_online.leagues l JOIN canarinho_online.live_rounds r ON r.league=l.id AND r.season=l.season AND r.round=l.round WHERE l.state='running') THEN RAISE EXCEPTION 'Rodada ao vivo'; END IF; END $$;
CREATE TABLE canarinho_online.bench87(
 league uuid NOT NULL REFERENCES canarinho_online.leagues(id) ON DELETE CASCADE,
 club int NOT NULL, season int NOT NULL, round int NOT NULL,
 athletes uuid[] NOT NULL CHECK(cardinality(athletes)<=12),
 PRIMARY KEY(league,club,season,round)
);
ALTER TABLE canarinho_online.bench87 ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON canarinho_online.bench87 FROM PUBLIC,anon,authenticated;
CREATE FUNCTION pg_temp.patch87(src text, old text, new text) RETURNS text LANGUAGE plpgsql AS $$
BEGIN IF length(src)-length(replace(src,old,''))<>length(old) THEN RAISE EXCEPTION 'Unexpected V87 anchor: %',old; END IF; RETURN replace(src,old,new); END $$;
DO $migration$
DECLARE src text;
BEGIN
 src:=pg_get_functiondef('canarinho_online.api(text,jsonb)'::regprocedure);
 src:=pg_temp.patch87(src, $old$'lineup',t.lineup,'cash'$old$, $new$'lineup',t.lineup,'roster87',true,'bench87',(select coalesce((select jsonb_agg(p2.num order by a.ord) from unnest(b.athletes) with ordinality a(aid,ord) join canarinho_online.players p2 on p2.athlete_id=a.aid and p2.league=b.league and p2.club=b.club),'[]'::jsonb) from canarinho_online.bench87 b where b.league=lid and b.club=t.club and b.season=l.season and b.round=l.round),'cash'$new$);
 src:=pg_temp.patch87(src,$old$update canarinho_online.teams set tactic=k,lineup=xi,prepared_season=l.season,prepared_round=l.round where league=lid and club=t.club;$old$,$new$
  -- Existing API already verifies authenticated membership, league lock, season, round and starters.
  IF d ? 'bench87' THEN
   IF jsonb_typeof(d->'bench87') IS DISTINCT FROM 'array' THEN RETURN jsonb_build_object('ok',false,'message','Banco inválido.'); END IF;
   IF jsonb_array_length(d->'bench87')>12 THEN RETURN jsonb_build_object('ok',false,'message','Máximo de 12 reservas.'); END IF;
   IF (SELECT count(DISTINCT x::int) FROM jsonb_array_elements_text(d->'bench87') x)<>jsonb_array_length(d->'bench87') OR
      (SELECT count(*) FROM canarinho_online.players pp WHERE pp.league=lid AND pp.club=t.club AND pp.num IN (SELECT x::int FROM jsonb_array_elements_text(d->'bench87') x) AND NOT(pp.num=ANY(xi)) AND pp.ban88=0 AND pp.injury_games92=0 AND (pp.ends IS NULL OR pp.ends<=l.due-interval '30 min'))<>jsonb_array_length(d->'bench87') THEN
    RETURN jsonb_build_object('ok',false,'message','Reservas repetidos, titulares ou indisponíveis.'); END IF;
   INSERT INTO canarinho_online.bench87(league,club,season,round,athletes)
    VALUES(lid,t.club,l.season,l.round,ARRAY(SELECT pp.athlete_id FROM jsonb_array_elements_text(d->'bench87') WITH ORDINALITY a(num,ord) JOIN canarinho_online.players pp ON pp.league=lid AND pp.club=t.club AND pp.num=a.num::int ORDER BY a.ord))
    ON CONFLICT(league,club,season,round) DO UPDATE SET athletes=excluded.athletes;
  ELSE
   -- Older clients explicitly re-confirm starters; do not keep an incompatible bench.
   DELETE FROM canarinho_online.bench87 WHERE league=lid AND club=t.club AND season=l.season AND round=l.round;
  END IF;
  update canarinho_online.teams set tactic=k,lineup=xi,prepared_season=l.season,prepared_round=l.round where league=lid and club=t.club;$new$);
 src:=pg_temp.patch87(src,$old$elsif action='train' then$old$,$new$elsif action='cancel_train87' then
  SELECT * INTO p FROM canarinho_online.players WHERE league=lid AND club=t.club AND athlete_id=(d->>'athlete')::uuid FOR UPDATE;
  IF NOT FOUND OR p.ends IS NULL OR p.ends<=current_time_ THEN RETURN jsonb_build_object('ok',false,'message','Treino não está ativo. Atualize o elenco.'); END IF;
  UPDATE canarinho_online.players SET training=null,ends=null,legacy_training90=false,last_training80=jsonb_build_object('kind',p.training,'cancelled87',true,'at',current_time_) WHERE league=lid AND club=t.club AND athlete_id=p.athlete_id;
  RETURN jsonb_build_object('ok',true);
 elsif action='train' then$new$);
 EXECUTE src;
 src:=pg_get_functiondef('canarinho_online.generate_medical92(uuid,integer,integer,integer,integer)'::regprocedure);
 src:=pg_temp.patch87(src,$old$AND (athlete_row.pos<>'GOL' OR a.pos='GOL') ORDER BY$old$,$new$AND (athlete_row.pos<>'GOL' OR a.pos='GOL') AND (NOT EXISTS(SELECT 1 FROM canarinho_online.bench87 b WHERE b.league=lid AND b.club=c AND b.season=sn AND b.round=rn) OR EXISTS(SELECT 1 FROM canarinho_online.bench87 b WHERE b.league=lid AND b.club=c AND b.season=sn AND b.round=rn AND a.athlete_id=ANY(b.athletes))) ORDER BY$new$);
 EXECUTE src;
END $migration$;
-- A cancellation is never a completion and gives no XP or reimbursement.
CREATE OR REPLACE FUNCTION canarinho_online.training_notice() RETURNS trigger LANGUAGE plpgsql SET search_path='' AS $$
BEGIN
 IF old.training IS NOT NULL AND old.ends IS NOT NULL AND new.training IS NULL AND new.ends IS NULL THEN
  IF new.last_training80 IS DISTINCT FROM old.last_training80 AND coalesce((new.last_training80->>'cancelled87')::boolean,false) THEN
   PERFORM canarinho_online.notify(new.league,new.club,'training_cancelled87','Treinamento interrompido',new.name||' interrompeu o treino. Sem bônus e sem reembolso.','Treino');
  ELSE
   PERFORM canarinho_online.notify(new.league,new.club,'training','Treinamento concluído',new.name||' terminou o treino. '||case when new.skill>old.skill then '+'||(new.skill-old.skill)||' de habilidade.' when new.fit>old.fit then '+'||(new.fit-old.fit)||' de físico.' else 'Experiência atual: '||new.xp||'/5.' end,'Treino');
  END IF;
 END IF; RETURN new;
END $$;
REVOKE ALL ON FUNCTION canarinho_online.training_notice() FROM PUBLIC,anon,authenticated;
COMMIT;
