-- Official V112 server formula applied 2026-12-18. Replay was separately applied transactionally with per-player backup; do not rerun the historical adjustment.
CREATE OR REPLACE FUNCTION canarinho_online.physical90(a integer, leg boolean, pos text, played boolean, mins integer)
RETURNS integer LANGUAGE sql IMMUTABLE SET search_path TO ''
AS $function$
WITH v AS (SELECT a+CASE WHEN leg THEN 5 ELSE 0 END n, CASE WHEN played THEN greatest(0,least(90,coalesce(mins,0))) ELSE 0 END m),
k AS (SELECT m, CASE WHEN n<=23 THEN 16 WHEN n<=29 THEN 18 WHEN n<=33 THEN 22 WHEN n<=36 THEN 27 ELSE 32 END loss,
CASE WHEN n<=29 THEN 12 WHEN n<=33 THEN 13 WHEN n<=36 THEN 15 ELSE 17 END starter,
CASE WHEN n<=23 THEN 25 WHEN n<=29 THEN 23 WHEN n<=33 THEN 21 WHEN n<=36 THEN 19 ELSE 17 END bench FROM v)
SELECT round(bench+(starter-bench)*m/90.0)::int-round((CASE WHEN pos='GOL' THEN round(loss*.75) ELSE loss END)*m/90.0)::int FROM k
$function$;
