-- Run once in the Supabase SQL editor. Profiles are shared by nickname.
begin;
create schema if not exists gran_private;
revoke all on schema gran_private from public, anon, authenticated;
create table if not exists gran_private.games (
  player text primary key,
  state jsonb not null,
  rev integer not null default 1
);
alter table gran_private.games enable row level security;
revoke all on gran_private.games from public, anon, authenticated;
grant usage on schema gran_private to anon;
grant select,insert,update on gran_private.games to anon;
-- Restrict each RPC transaction to the requested nickname. This is not authentication.
drop policy if exists nickname_scope on gran_private.games;
create policy nickname_scope on gran_private.games for all to anon
  using (player = (select current_setting('gran.nickname',true)))
  with check (player = (select current_setting('gran.nickname',true)));

create or replace function public.gran_profile(nickname text, expected integer, payload jsonb)
returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  current_rev integer;
  saved jsonb;
begin
  if nickname is null or nickname !~ '^[a-zåäö0-9_-]{1,24}$' then
    raise exception 'Invalid nickname';
  end if;
  perform set_config('gran.nickname',nickname,true);
  if payload is null then
    select rev,state into current_rev,saved from gran_private.games where player=nickname;
    return jsonb_build_object('version',coalesce(current_rev,0),'data',saved);
  end if;
  if jsonb_typeof(payload)<>'object' or octet_length(payload::text)>48000 then
    raise exception 'Invalid save';
  end if;
  if expected=0 then
    insert into gran_private.games(player,state) values(nickname,payload)
      on conflict do nothing returning rev into current_rev;
  else
    update gran_private.games set state=payload,rev=rev+1
      where player=nickname and rev=expected returning rev into current_rev;
  end if;
  return jsonb_build_object('version',coalesce(current_rev,0),'conflict',current_rev is null);
end;
$$;
revoke all on function public.gran_profile(text,integer,jsonb) from public, authenticated;
grant execute on function public.gran_profile(text,integer,jsonb) to anon;
commit;
