-- Run in a new Supabase project's SQL Editor. One active campaign per user.
begin;
create table if not exists public.sea_campaigns (
  user_id uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null check (revision > 0),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and octet_length(payload::text) <= 2097152),
  updated_at timestamptz not null default now()
);
alter table public.sea_campaigns enable row level security;
revoke all on public.sea_campaigns from anon, authenticated;
grant select on public.sea_campaigns to authenticated;
drop policy if exists sea_read_own on public.sea_campaigns;
create policy sea_read_own on public.sea_campaigns for select to authenticated using ((select auth.uid()) = user_id);
-- Writes only through the compare-and-swap function. No direct user writes.
create or replace function public.sea_save(p_expected bigint, p_payload jsonb)
returns table(revision bigint, updated_at timestamptz)
language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'Authentication required' using errcode='42501'; end if;
  if p_expected is null or p_expected < 0 or p_payload is null or jsonb_typeof(p_payload) <> 'object'
     or jsonb_typeof(p_payload->'state') is distinct from 'object'
     or coalesce(p_payload->>'release','') !~ '^0[.]9[0-9]{3,}$' or p_payload->>'version' is distinct from '9'
     or octet_length(p_payload::text) > 2097152 then
    raise exception 'Invalid save payload' using errcode='22023';
  end if;
  if p_expected = 0 then
    return query insert into public.sea_campaigns as s (user_id, revision, payload)
      values (uid,1,p_payload) on conflict (user_id) do nothing returning s.revision,s.updated_at;
  else
    return query update public.sea_campaigns as s set payload=p_payload,revision=s.revision+1,updated_at=now()
      where s.user_id=uid and s.revision=p_expected returning s.revision,s.updated_at;
  end if;
end;
$$;
revoke all on function public.sea_save(bigint,jsonb) from public, anon, authenticated;
grant execute on function public.sea_save(bigint,jsonb) to authenticated;
commit;
