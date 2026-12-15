-- Run ONLY inside rollback transaction against staging, after migration.

DO $$
DECLARE lid uuid; sn int; rn int; c int; beforecash bigint; medcash bigint; before_players int; res jsonb; beforecost bigint; cases int;
BEGIN
 SELECT l.id,l.season,l.round INTO lid,sn,rn FROM canarinho_online.leagues l WHERE l.state='running' AND l.paused_at IS NULL LIMIT 1;
 IF lid IS NULL THEN RAISE EXCEPTION 'No test league'; END IF;
 SELECT count(*) INTO before_players FROM canarinho_online.players WHERE league=lid;
 SELECT sum(cash) INTO beforecash FROM canarinho_online.teams WHERE league=lid;
 SELECT club INTO c FROM canarinho_online.teams WHERE league=lid AND uid IS NOT NULL LIMIT 1;
 PERFORM set_config('request.jwt.claim.sub',(SELECT uid::text FROM canarinho_online.teams WHERE league=lid AND club=c),true);
 res:=public.canarinho_multiplayer('beta_view',jsonb_build_object('id',lid));
 IF res->>'ok'<>'true' OR res->'medical92'->>'level'<>'1' OR res->'players'->0->>'injury_games92'<>'0' THEN RAISE EXCEPTION 'View failed'; END IF;
 res:=public.canarinho_multiplayer('beta_medical_upgrade92',jsonb_build_object('id',lid,'season',sn,'round',rn));
 IF res->>'ok'<>'true' OR (SELECT medical_level92 FROM canarinho_online.teams WHERE league=lid AND club=c)<>2 THEN RAISE EXCEPTION 'Medical upgrade failed: %',res; END IF;
 -- Test the next round in rollback only, with a fixed random seed.
 PERFORM setseed(.42);
 UPDATE canarinho_online.leagues SET due=clock_timestamp()-interval '31 minutes' WHERE id=lid;
 PERFORM canarinho_online.simulate_due();
 IF (SELECT count(*) FROM canarinho_online.matches WHERE league=lid AND season=sn AND round=rn AND hg IS NOT NULL AND ag IS NOT NULL)<>10 THEN RAISE EXCEPTION 'Round incomplete'; END IF;
 IF (SELECT count(*) FROM canarinho_online.players WHERE league=lid)<>before_players THEN RAISE EXCEPTION 'Roster count changed';END IF;
 IF NOT EXISTS(SELECT 1 FROM canarinho_online.medical_settled92 WHERE league=lid AND season=sn AND round=rn) THEN RAISE EXCEPTION 'Medical settlement absent';END IF;
 SELECT count(*) INTO cases FROM canarinho_online.medical_incidents92 WHERE league=lid AND season=sn AND round=rn;
 IF cases=0 THEN RAISE EXCEPTION 'No injuries generated in test';END IF;
 IF EXISTS(SELECT 1 FROM canarinho_online.medical_incidents92 z JOIN canarinho_online.players p ON p.athlete_id=z.athlete WHERE z.league=lid AND z.season=sn AND z.round=rn AND p.injury_games92<>z.games) THEN RAISE EXCEPTION 'Injury duration mismatch';END IF;
 IF EXISTS(SELECT 1 FROM canarinho_online.events e WHERE e.league=lid AND e.season=sn AND e.round=rn AND e.kind IN('goal','chance','save') AND NOT EXISTS(SELECT 1 FROM canarinho_online.medical_minutes92 x WHERE x.league=lid AND x.season=sn AND x.round=rn AND x.athlete=e.athlete AND x.enter_minute<=e.minute AND x.exit_minute>e.minute)) THEN RAISE EXCEPTION 'Off-field goal';END IF;
 SELECT sum(medical_total92) INTO beforecost FROM canarinho_online.teams WHERE league=lid;
 PERFORM canarinho_online.settle_medical92(lid,sn,rn);
 IF (SELECT sum(medical_total92) FROM canarinho_online.teams WHERE league=lid)<>beforecost THEN RAISE EXCEPTION 'Duplicate charge';END IF;
 res:=public.canarinho_multiplayer('beta_calendar87',jsonb_build_object('id',lid,'season',sn,'round',rn));
 IF res->>'ok'<>'true' OR jsonb_array_length(res->'games')<>10 THEN RAISE EXCEPTION 'Report failed';END IF;
 RAISE NOTICE 'Passed: ten matches, % medical cases, total cost %',cases,beforecost;
END $$;
SELECT 'v65 full round, medical upgrade, eligibility, reports, injury settlement and duplicate protection passed' AS test_result,
 (SELECT count(*) FROM canarinho_online.medical_incidents92) AS cases,
 (SELECT count(*) FROM canarinho_online.medical_minutes92 WHERE enter_minute>1) AS substitutes;
