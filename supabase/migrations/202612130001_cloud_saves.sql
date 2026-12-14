-- Canarinho 5.0: one private cloud backup per authenticated user.
begin;
create table if not exists public.canarinho_saves (
  user_id uuid primary key references auth.users(id) on delete cascade,
  career jsonb not null check (jsonb_typeof(career)='object' and octet_length(career::text)<=4193280),
  revision integer not null default 1 check (revision>0),
  updated_at timestamptz not null default now()
);
alter table public.canarinho_saves enable row level security;
alter table public.canarinho_saves force row level security;
revoke all on public.canarinho_saves from public, anon, authenticated;
grant select, insert, update on public.canarinho_saves to authenticated;
drop policy if exists canarinho_select_own on public.canarinho_saves;
drop policy if exists canarinho_insert_own on public.canarinho_saves;
drop policy if exists canarinho_update_own on public.canarinho_saves;
create policy canarinho_select_own on public.canarinho_saves for select to authenticated using ((select auth.uid())=user_id);
create policy canarinho_insert_own on public.canarinho_saves for insert to authenticated with check ((select auth.uid())=user_id);
create policy canarinho_update_own on public.canarinho_saves for update to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
create or replace function public.canarinho_save(p_career jsonb, p_expected integer)
returns table(revision integer, updated_at timestamptz)
language plpgsql security invoker set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null or p_expected is null or p_expected < 0 then raise exception 'invalid request'; end if;
  if p_expected=0 then
    return query insert into public.canarinho_saves as cs(user_id,career,revision,updated_at)
      values(uid,p_career,1,now()) on conflict(user_id) do nothing returning cs.revision,cs.updated_at;
  else
    return query update public.canarinho_saves as cs set career=p_career,revision=cs.revision+1,updated_at=now()
      where cs.user_id=uid and cs.revision=p_expected returning cs.revision,cs.updated_at;
  end if;
end;
$$;
revoke all on function public.canarinho_save(jsonb,integer) from public, anon;
grant execute on function public.canarinho_save(jsonb,integer) to authenticated;
commit;
