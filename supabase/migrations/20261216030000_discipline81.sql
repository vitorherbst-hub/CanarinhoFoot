-- V81: preserve all medical and match settlement behavior; change only discipline.
DO $migration$
DECLARE src text; old text; new text;
BEGIN
 src := pg_get_functiondef('canarinho_online.generate_medical92(uuid,integer,integer,integer,integer)'::regprocedure);
 IF strpos(src,'IF r<.010288 THEN')>0 THEN RETURN; END IF;
 old := 'IF r<.01888 THEN'; new := 'IF r<.010288 THEN';
 IF (length(src)-length(replace(src,old,'')))<>length(old) THEN RAISE EXCEPTION 'Unexpected discipline threshold'; END IF;
 src := replace(src,old,new);
 old := 'WHEN r<.00048 THEN'; new := 'WHEN r<.000168 THEN';
 IF (length(src)-length(replace(src,old,'')))<>length(old) THEN RAISE EXCEPTION 'Unexpected red threshold'; END IF;
 src := replace(src,old,new);
 old := 'IF card_kind=''yellow'' OR random() < (CASE WHEN reds_>0 THEN .25 ELSE 1 END)*(CASE WHEN card_kind=''second_yellow'' THEN .35 ELSE 1 END) THEN';
 new := 'IF (CASE WHEN card_kind=''yellow'' THEN random() < (CASE (SELECT count(*) FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.home=home_club AND e.club=c AND e.kind IN (''yellow'',''second_yellow'')) WHEN 0 THEN 1 WHEN 1 THEN 1 WHEN 2 THEN 1 WHEN 3 THEN .5 WHEN 4 THEN .25 ELSE .1 END) ELSE random() < (CASE WHEN reds_>0 THEN .25 ELSE 1 END)*(CASE WHEN card_kind=''second_yellow'' THEN .1225 ELSE 1 END) END) THEN';
 IF (length(src)-length(replace(src,old,'')))<>length(old) THEN RAISE EXCEPTION 'Unexpected discipline gate'; END IF;
 src := replace(src,old,new); EXECUTE src;
END $migration$;
