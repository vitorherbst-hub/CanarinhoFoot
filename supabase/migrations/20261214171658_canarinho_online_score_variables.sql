CREATE OR REPLACE FUNCTION canarinho_online.simulate_due()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare l canarinho_online.leagues%rowtype; f record; ht text;at text;h numeric;a numeric;hp numeric;ap numeric;v_hg int;v_ag int;k int;done int:=0;
begin
 for l in select * from canarinho_online.leagues where state='running' and due<=clock_timestamp() order by due for update skip locked loop
  perform canarinho_online.complete_training(l.id,l.due-interval '30 min');
  for f in select * from canarinho_online.matches m where m.league=l.id and m.season=l.season and m.round=l.round and m.hg is null loop
   select tactic into ht from canarinho_online.teams where league=l.id and club=f.home;
   select tactic into at from canarinho_online.teams where league=l.id and club=f.away;
   h:=canarinho_online.power(l.id,f.home,l.due-interval '30 min');a:=canarinho_online.power(l.id,f.away,l.due-interval '30 min');
   hp:=greatest(.06,least(.55,.24+(h-a)/180+case ht when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when at='attack' then .06 else -.015 end else 0 end-case at when 'defense' then .04 else 0 end));
   ap:=greatest(.06,least(.55,.21+(a-h)/180+case at when 'attack' then .045 when 'defense' then -.035 when 'counter' then case when ht='attack' then .06 else -.015 end else 0 end-case ht when 'defense' then .04 else 0 end));
   v_hg:=0;v_ag:=0;for k in 1..6 loop if random()<hp then v_hg:=v_hg+1;end if;if random()<ap then v_ag:=v_ag+1;end if;end loop;
   update canarinho_online.matches m set hg=v_hg,ag=v_ag where m.league=l.id and m.season=l.season and m.round=l.round and m.home=f.home;
   update canarinho_online.teams set cash=cash+case when club=f.home then 350 else 200 end+case when (club=f.home and v_hg>v_ag) or (club=f.away and v_ag>v_hg) then 120 else 0 end-180 where league=l.id and club in(f.home,f.away);
  end loop;
  update canarinho_online.players p set fit=greatest(25,p.fit-case when p.num=any(t.lineup) then 5 else 0 end) from canarinho_online.teams t where p.league=l.id and p.league=t.league and p.club=t.club and (p.ends is null or p.ends<=l.due-interval '30 min');
  update canarinho_online.players set fit=least(100,fit+7) where league=l.id and (ends is null or ends<=l.due-interval '30 min');
  if l.round=38 and l.season=2 then update canarinho_online.leagues set state='finished',due=null where id=l.id;
  elsif l.round=38 then perform canarinho_online.make_fixtures(l.id,2);update canarinho_online.leagues set season=2,round=1,due=l.due+interval '1 day' where id=l.id;
  else update canarinho_online.leagues set round=l.round+1,due=l.due+interval '1 day' where id=l.id;end if;
  done:=done+1;
 end loop;
 return done;
end;$function$
;
revoke all on function canarinho_online.simulate_due() from public,anon,authenticated;
