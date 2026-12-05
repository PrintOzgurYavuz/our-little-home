-- The home design lock: only one person at a time may change the home's
-- furniture, finishes and materials (the Study computer). A lease that ends
-- by itself: the holder renews it every few seconds; a crashed or
-- disconnected game stops renewing and the lock frees itself.
-- put_home_choices is replaced so that a write is refused while someone else
-- holds a live lock (the check is on the server, not only in the game).
-- Adds one table and four functions; put_home_choices keeps its signature.

create table if not exists public.home_design_locks (
    home_id uuid primary key references public.homes (id) on delete cascade,
    holder_id uuid not null references auth.users (id) on delete cascade,
    session_id text not null check (session_id ~ '^[a-z0-9-]{8,64}$'),
    acquired_at timestamptz not null default now(),
    expires_at timestamptz not null
);

alter table public.home_design_locks enable row level security;
revoke all on public.home_design_locks from anon, authenticated;

-- Shared result: who holds the lock, from the caller's point of view.
create or replace function public._design_lock_state(p_home_id uuid, p_session_id text)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
    select coalesce((
        select jsonb_build_object(
            'locked', true,
            'mine', l.holder_id = auth.uid() and l.session_id = p_session_id,
            'same_person', l.holder_id = auth.uid(),
            'holder_name', coalesce((select p.display_name from public.profiles as p where p.id = l.holder_id), ''),
            'expires_in', greatest(extract(epoch from (l.expires_at - now())), 0)
        )
        from public.home_design_locks as l
        where l.home_id = p_home_id and l.expires_at > now()
    ), jsonb_build_object('locked', false, 'mine', false, 'same_person', false, 'holder_name', '', 'expires_in', 0));
$$;

revoke all on function public._design_lock_state(uuid, text) from public, anon, authenticated;

-- Takes the lock when it is free, expired, or already this session's.
-- Returns the state with 'acquired'.
create or replace function public.acquire_home_design_lock(p_home_id uuid, p_session_id text, p_lease_seconds integer default 45)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid;
    lease interval := make_interval(secs => least(greatest(coalesce(p_lease_seconds, 45), 15), 120));
    taken integer := 0;
begin
    current_user_id := public._lock_home_for_write(p_home_id);
    if p_session_id is null or p_session_id !~ '^[a-z0-9-]{8,64}$' then
        raise exception using errcode = '22023', message = 'Session id is invalid.';
    end if;
    insert into public.home_design_locks as l (home_id, holder_id, session_id, acquired_at, expires_at)
    values (p_home_id, current_user_id, p_session_id, now(), now() + lease)
    on conflict (home_id) do update set
        holder_id = excluded.holder_id,
        session_id = excluded.session_id,
        acquired_at = case when l.session_id = excluded.session_id and l.holder_id = excluded.holder_id then l.acquired_at else now() end,
        expires_at = excluded.expires_at
    where l.expires_at <= now() or (l.holder_id = excluded.holder_id and l.session_id = excluded.session_id);
    get diagnostics taken = row_count;
    return public._design_lock_state(p_home_id, p_session_id) || jsonb_build_object('acquired', taken > 0);
end;
$$;

-- Renews this session's lock. Fails when it has expired (then the game must
-- take it again with acquire, which only works if nobody else took it).
create or replace function public.renew_home_design_lock(p_home_id uuid, p_session_id text, p_lease_seconds integer default 45)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid;
    lease interval := make_interval(secs => least(greatest(coalesce(p_lease_seconds, 45), 15), 120));
    renewed integer := 0;
begin
    current_user_id := public._lock_home_for_write(p_home_id);
    update public.home_design_locks
    set expires_at = now() + lease
    where home_id = p_home_id and holder_id = current_user_id and session_id = p_session_id and expires_at > now();
    get diagnostics renewed = row_count;
    return public._design_lock_state(p_home_id, p_session_id) || jsonb_build_object('renewed', renewed > 0);
end;
$$;

create or replace function public.release_home_design_lock(p_home_id uuid, p_session_id text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid;
    released integer := 0;
begin
    current_user_id := public._lock_home_for_write(p_home_id);
    delete from public.home_design_locks
    where home_id = p_home_id and holder_id = current_user_id and session_id = p_session_id;
    get diagnostics released = row_count;
    return jsonb_build_object('released', released > 0);
end;
$$;

create or replace function public.get_home_design_lock(p_home_id uuid, p_session_id text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null or not public.is_home_member(p_home_id) then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;
    return public._design_lock_state(p_home_id, p_session_id);
end;
$$;

revoke all on function public.acquire_home_design_lock(uuid, text, integer) from public, anon;
grant execute on function public.acquire_home_design_lock(uuid, text, integer) to authenticated;
revoke all on function public.renew_home_design_lock(uuid, text, integer) from public, anon;
grant execute on function public.renew_home_design_lock(uuid, text, integer) to authenticated;
revoke all on function public.release_home_design_lock(uuid, text) from public, anon;
grant execute on function public.release_home_design_lock(uuid, text) to authenticated;
revoke all on function public.get_home_design_lock(uuid, text) from public, anon;
grant execute on function public.get_home_design_lock(uuid, text) to authenticated;

-- put_home_choices as in 20261207000000_home_choices.sql, plus the lock check.
create or replace function public.put_home_choices(p_home_id uuid, p_changes jsonb)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid;
    change jsonb;
    change_store text;
    change_key text;
    change_value jsonb;
    written jsonb := '[]'::jsonb;
    new_revision bigint;
begin
    current_user_id := public._lock_home_for_write(p_home_id);
    -- Only the person holding the design lock may change the home's look.
    if exists (
        select 1 from public.home_design_locks as l
        where l.home_id = p_home_id and l.expires_at > now() and l.holder_id <> current_user_id
    ) then
        raise exception using errcode = 'P0001', message = 'Someone else is changing the home right now.';
    end if;
    if jsonb_typeof(p_changes) is distinct from 'array' then
        raise exception using errcode = '22023', message = 'Changes must be a list.';
    end if;
    if jsonb_array_length(p_changes) > 300 then
        raise exception using errcode = '22023', message = 'Too many changes at once.';
    end if;
    for change in select * from jsonb_array_elements(p_changes) loop
        change_store := change ->> 'store';
        change_key := change ->> 'key';
        change_value := change -> 'value';
        if change_value = 'null'::jsonb then
            change_value := null;
        end if;
        if change_store is null or change_store not in ('furniture', 'finishes', 'materials') then
            raise exception using errcode = '22023', message = 'Unknown kind of choice.';
        end if;
        if change_key is null or change_key !~ '^[a-z0-9][a-z0-9_.:-]{0,63}$' then
            raise exception using errcode = '22023', message = 'Choice name is invalid.';
        end if;
        if change_value is not null and jsonb_typeof(change_value) not in ('string', 'object') then
            raise exception using errcode = '22023', message = 'Choice value is invalid.';
        end if;
        if change_value is not null and pg_column_size(change_value) > 4096 then
            raise exception using errcode = '22023', message = 'Choice value is too large.';
        end if;
        new_revision := nextval('public.home_change_seq');
        insert into public.home_choices as c (home_id, store, key, value, revision, updated_by, updated_at)
        values (p_home_id, change_store, change_key, change_value, new_revision, current_user_id, now())
        on conflict (home_id, store, key) do update set
            value = excluded.value,
            revision = excluded.revision,
            updated_by = excluded.updated_by,
            updated_at = excluded.updated_at;
        written := written || jsonb_build_object('store', change_store, 'key', change_key, 'revision', new_revision);
    end loop;
    return jsonb_build_object('written', written);
end;
$$;

revoke all on function public.put_home_choices(uuid, jsonb) from public, anon;
grant execute on function public.put_home_choices(uuid, jsonb) to authenticated;
