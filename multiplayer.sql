-- Run after profiles.sql. Only short-lived room seats are stored, never movement.
begin;
create table if not exists gran_private.seats (
  room text not null,
  seat smallint not null check (seat between 1 and 4),
  ticket uuid not null,
  channel_id uuid not null,
  expires_at timestamptz not null,
  primary key(room,seat),
  unique(room,ticket)
);
alter table gran_private.seats enable row level security;
revoke all on gran_private.seats from public,anon,authenticated;
grant select,insert,update,delete on gran_private.seats to anon;
drop policy if exists room_scope on gran_private.seats;
create policy room_scope on gran_private.seats for all to anon
  using (room=(select current_setting('gran.room',true)) or expires_at<=now())
  with check (room=(select current_setting('gran.room',true)));

create or replace function public.gran_room(code text,token uuid,leaving boolean default false)
returns jsonb language plpgsql security invoker set search_path='' as $$
declare
  chosen smallint;
  channel uuid;
begin
  if code is null or code !~ '^[A-Z0-9]{6}$' or token is null then
    raise exception 'Invalid room';
  end if;
  perform set_config('gran.room',code,true);
  perform pg_advisory_xact_lock(42137,hashtext(code));
  if leaving then
    delete from gran_private.seats where room=code and ticket=token;
    return '{}'::jsonb;
  end if;
  delete from gran_private.seats where expires_at<=now();
  update gran_private.seats set expires_at=now()+interval '50 seconds'
    where room=code and ticket=token returning seat,channel_id into chosen,channel;
  if chosen is null then
    select n into chosen from generate_series(1,4) n
      where not exists(select 1 from gran_private.seats where room=code and seat=n)
      order by n limit 1;
    if chosen is null then return '{"full":true}'::jsonb; end if;
    select channel_id into channel from gran_private.seats where room=code limit 1;
    channel:=coalesce(channel,gen_random_uuid());
    insert into gran_private.seats values(code,chosen,token,channel,now()+interval '50 seconds');
  end if;
  return jsonb_build_object('seat',chosen,'channel',channel);
end;
$$;
revoke all on function public.gran_room(text,uuid,boolean) from public,authenticated;
grant execute on function public.gran_room(text,uuid,boolean) to anon;
commit;
