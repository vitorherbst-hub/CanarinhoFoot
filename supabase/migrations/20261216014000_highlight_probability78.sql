-- Preserve authoritative simulation and every RNG call. Store the existing pre-result probability only.
ALTER TABLE canarinho_online.events ADD COLUMN IF NOT EXISTS highlight_probability78 numeric CHECK (highlight_probability78 BETWEEN 0 AND 1);
DO $migration$
DECLARE src text; old_fragment text := 'insert into canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name) values(l.id,l.season,l.round,f.home,case side when 0 then f.home else f.away end,mi,ev,pr.athlete_id,pr.name)'; new_fragment text := 'insert into canarinho_online.events(league,season,round,home,club,minute,kind,athlete,player_name,highlight_probability78) values(l.id,l.season,l.round,f.home,case side when 0 then f.home else f.away end,mi,ev,pr.athlete_id,pr.name,prob)';
BEGIN
 src := pg_get_functiondef('canarinho_online.simulate_due()'::regprocedure);
 IF strpos(src,new_fragment)>0 THEN RETURN; END IF;
 IF (length(src)-length(replace(src,old_fragment,'')))<>length(old_fragment) THEN RAISE EXCEPTION 'Unexpected simulate_due body'; END IF;
 EXECUTE replace(src,old_fragment,new_fragment);
END $migration$;
