-- Presentation metadata only: existing goals, shot probabilities and discipline unchanged.
-- New events get a shared deterministic scene; past events stay unclassified.
ALTER TABLE canarinho_online.events ADD COLUMN IF NOT EXISTS highlight_scene76 text;
CREATE OR REPLACE FUNCTION canarinho_online.assign_highlight_scene76() RETURNS trigger
LANGUAGE plpgsql SET search_path TO '' AS $function$
BEGIN
 IF NEW.kind IN ('goal','save','chance') THEN
  NEW.highlight_scene76 := CASE (NEW.id % 20)
   WHEN 0 THEN 'penalty' WHEN 1 THEN 'corner' WHEN 2 THEN 'corner' WHEN 3 THEN 'corner' WHEN 4 THEN 'corner'
   WHEN 5 THEN 'free_kick' WHEN 6 THEN 'free_kick' WHEN 7 THEN 'free_kick'
   WHEN 8 THEN 'header' WHEN 9 THEN 'header' WHEN 10 THEN 'header' WHEN 11 THEN 'header'
   WHEN 12 THEN 'one_on_one' WHEN 13 THEN 'one_on_one' WHEN 14 THEN 'one_on_one' WHEN 15 THEN 'one_on_one'
   ELSE 'shot' END;
 ELSE NEW.highlight_scene76 := NULL; END IF;
 RETURN NEW;
END $function$;
REVOKE EXECUTE ON FUNCTION canarinho_online.assign_highlight_scene76() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS assign_highlight_scene76 ON canarinho_online.events;
CREATE TRIGGER assign_highlight_scene76 BEFORE INSERT ON canarinho_online.events
FOR EACH ROW EXECUTE FUNCTION canarinho_online.assign_highlight_scene76();
