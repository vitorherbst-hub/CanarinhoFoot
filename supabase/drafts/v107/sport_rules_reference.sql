-- V107: GENERATED REFERENCE ONLY. DO NOT APPLY TO PRODUCTION.
-- Creates session-local functions in pg_temp. No tables, RPCs, scheduler or data writes.
CREATE OR REPLACE FUNCTION pg_temp.sport_medical107(fit int, age int, legend boolean, inj_count int, return_risk int, pos text, level int) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$
 SELECT least(0.00405,0.001116+greatest(0,90-greatest(25,least(100,fit)))*0.00005400+greatest(0,age-29)*0.00005400+CASE WHEN legend THEN 0.0002925 ELSE 0 END+CASE WHEN inj_count>0 THEN 9.9e-05 ELSE 0 END+CASE WHEN return_risk>0 THEN 0.000135 ELSE 0 END)*(1-0.04*(level-1))*CASE WHEN pos='GOL' THEN 0.7 ELSE 1 END
$$;
CREATE OR REPLACE FUNCTION pg_temp.sport_card_gate107(direct boolean, second boolean, reds int, yellows int) RETURNS numeric LANGUAGE sql IMMUTABLE AS $$
 SELECT CASE WHEN direct OR second THEN (CASE WHEN reds>0 THEN 0.25 ELSE 1 END)*(CASE WHEN direct THEN 1 ELSE 0.1225 END) ELSE (ARRAY[1, 1, 1, 0.5, 0.25, 0.1]::numeric[])[greatest(1,least(6,yellows+1))] END
$$;
CREATE OR REPLACE FUNCTION pg_temp.sport_online_probability107(home_skill numeric,away_skill numeric,ht text,at text) RETURNS numeric[] LANGUAGE sql IMMUTABLE AS $$
 SELECT ARRAY[greatest(0.06,least(0.55,0.24+(home_skill-away_skill)/180+case ht when 'attack' then 0.045 when 'defense' then -0.035 when 'counter' then case when at='attack' then 0.06 else -0.015 end else 0 end-case at when 'defense' then 0.04 else 0 end)),greatest(0.06,least(0.55,0.21+(away_skill-home_skill)/180+case at when 'attack' then 0.045 when 'defense' then -0.035 when 'counter' then case when ht='attack' then 0.06 else -0.015 end else 0 end-case ht when 'defense' then 0.04 else 0 end))]
$$;
