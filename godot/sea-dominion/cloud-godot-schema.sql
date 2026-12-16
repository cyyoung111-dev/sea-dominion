-- Standalone Godot table; never updates the legacy sea_campaigns table.
begin;
create table if not exists public.sea_godot_campaigns (
  user_id uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null check (revision > 0),
  payload jsonb not null check (jsonb_typeof(payload) = 'object' and octet_length(payload::text) <= 2097152),
  updated_at timestamptz not null default now()
);
alter table public.sea_godot_campaigns enable row level security;
revoke all on public.sea_godot_campaigns from anon, authenticated;
grant select on public.sea_godot_campaigns to authenticated;
drop policy if exists sea_godot_read_own on public.sea_godot_campaigns;
create policy sea_godot_read_own on public.sea_godot_campaigns for select to authenticated using ((select auth.uid()) = user_id);
create or replace function public.sea_godot_save(p_expected bigint, p_payload jsonb)
returns table(revision bigint)
language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'Authentication required' using errcode='42501'; end if;
  if p_expected is null or p_expected < 0 or p_payload is null or jsonb_typeof(p_payload) <> 'object'
     or p_payload->>'schema' is distinct from '1' or jsonb_typeof(p_payload->'ports') is distinct from 'array'
     or octet_length(p_payload::text) > 2097152 then
    raise exception 'Invalid Godot save' using errcode='22023';
  end if;
  if p_expected = 0 then
    return query insert into public.sea_godot_campaigns as s (user_id, revision, payload)
      values (uid,1,p_payload) on conflict (user_id) do nothing returning s.revision;
  else
    return query update public.sea_godot_campaigns as s set payload=p_payload,revision=s.revision+1,updated_at=now()
      where s.user_id=uid and s.revision=p_expected returning s.revision;
  end if;
end;
$$;
revoke all on function public.sea_godot_save(bigint,jsonb) from public, anon, authenticated;
grant execute on function public.sea_godot_save(bigint,jsonb) to authenticated;
commit;
