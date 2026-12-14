# Canarinho 6.0 Beta — Era Online
- Existing individual career and account session preserved; includes 5.2.1 autosave code not yet validated on a real Android device.
- Private leagues for 2–20 human participants; fixed Brazilian club pool (20), one club per coach. Host begins after at least 2 participants and advances once all confirm tactics. Double round robin with byes for odd counts. Server calculates goals, wins, draws, points and standings.
- Private schema has no direct table grants. Public invoker RPC delegates to scoped private function checking membership and locking leagues. Global ranking only includes explicit opt-in aliases. No email publication.
- Online mode is asynchronous, simplified league tactics (four styles), not the full individual career engine. Recent results are shown in league. No live match stream, full transfer market, online rosters, friend list or push notifications yet.
- SQL migration applied and transaction test returned PASS for creation, joining, duplicate club, outsider access, readiness, two rounds, standings and ranking. Real Android test with two independent accounts still required.
