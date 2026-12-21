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
-- Leaderboard. Keep the public scores separate from the nickname used to open a save.
alter table gran_private.games add column if not exists score_id bigint generated always as identity;
create unique index if not exists games_score_id on gran_private.games(score_id);
create table if not exists gran_private.scores (
  id bigint primary key references gran_private.games(score_id) on delete cascade,
  alias_name text, earned bigint not null, felled bigint not null
);
alter table gran_private.scores enable row level security;
revoke all on gran_private.scores from public,anon,authenticated;
grant select,insert,update on gran_private.scores to anon;
drop policy if exists read_scores on gran_private.scores;
create policy read_scores on gran_private.scores for select to anon using (true);
drop policy if exists add_score on gran_private.scores;
create policy add_score on gran_private.scores for insert to anon
  with check (id in (select score_id from gran_private.games));
drop policy if exists edit_score on gran_private.scores;
create policy edit_score on gran_private.scores for update to anon
  using (id in (select score_id from gran_private.games))
  with check (id in (select score_id from gran_private.games));

create or replace function gran_private.score_number(value text)
returns bigint language sql immutable set search_path='' as $$
  select case when value ~ '^[0-9]{1,15}$' then value::bigint else 0 end
$$;
create or replace function gran_private.refresh_score()
returns trigger language plpgsql security invoker set search_path='' as $$
begin
  insert into gran_private.scores(id,alias_name,earned,felled)
  values(new.score_id,
    case when new.state->>'publicName' ~ '^[a-zA-ZåäöÅÄÖ0-9_-]{1,18}$'
      and lower(new.state->>'publicName') <> new.player then new.state->>'publicName' end,
    gran_private.score_number(new.state->>'earned'),gran_private.score_number(new.state->>'felled'))
  on conflict (id) do update set alias_name=excluded.alias_name,earned=excluded.earned,felled=excluded.felled;
  return new;
end;
$$;
drop trigger if exists refresh_score on gran_private.games;
create trigger refresh_score after insert or update of state on gran_private.games
  for each row execute function gran_private.refresh_score();
insert into gran_private.scores(id,earned,felled)
select score_id,gran_private.score_number(state->>'earned'),gran_private.score_number(state->>'felled')
from gran_private.games on conflict do nothing;

create or replace function public.gran_ranking(nickname text default '')
returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  own_id bigint;
  result jsonb;
begin
  perform set_config('gran.nickname',coalesce(nickname,''),true);
  select score_id into own_id from gran_private.games where player=nickname;
  with ranked as (
    select id,alias_name,earned,felled,
      rank() over(order by earned desc) as money_rank,
      rank() over(order by felled desc) as tree_rank
    from gran_private.scores where earned>0 or felled>0
  )
  select coalesce(jsonb_agg(to_jsonb(r)),'[]'::jsonb) into result from ranked r
    where (money_rank<=10 and earned>0) or (tree_rank<=10 and felled>0) or id=own_id;
  return jsonb_build_object('mine',own_id,'rows',result);
end;
$$;
revoke all on function public.gran_ranking(text) from public,authenticated;
grant execute on function public.gran_ranking(text) to anon;
commit;
