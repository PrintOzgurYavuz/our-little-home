-- Furnish, Decorate and object-material choices of a shared home.
-- One row per choice: store ('furniture' | 'finishes' | 'materials') + key
-- (a place, room or object id) -> value (jsonb; null = back to the original).
-- Rows are never deleted, so a "back to original" also reaches the partner.
-- Last write wins per key; the client keeps the other side's value only when
-- it has no unsent change of its own for that key.
-- Additive only: no existing table or function is changed.

create table if not exists public.home_choices (
    home_id uuid not null references public.homes (id) on delete cascade,
    store text not null check (store in ('furniture', 'finishes', 'materials')),
    key text not null check (key ~ '^[a-z0-9][a-z0-9_.:-]{0,63}$'),
    value jsonb check (value is null or pg_column_size(value) <= 4096),
    revision bigint not null,
    updated_by uuid references auth.users (id) on delete set null,
    updated_at timestamptz not null default now(),
    primary key (home_id, store, key)
);

create index if not exists home_choices_revision_idx on public.home_choices (home_id, revision);

alter table public.home_choices enable row level security;

drop policy if exists "Home members can read choices" on public.home_choices;
create policy "Home members can read choices"
on public.home_choices for select to authenticated
using ((select public.is_home_member(home_id)));

revoke all on public.home_choices from anon, authenticated;
grant select on public.home_choices to authenticated;

-- Writes several choices at once: p_changes is an array of
-- {"store", "key", "value"} (value null = original). At most 300 per call.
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

-- Choices changed after p_since, oldest first, at most p_limit rows. Call
-- again with max_revision while has_more is true.
create or replace function public.get_home_choices(p_home_id uuid, p_since bigint, p_limit integer default 300)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
    since_value bigint := greatest(coalesce(p_since, 0), 0);
    limit_value integer := least(greatest(coalesce(p_limit, 300), 1), 1000);
    cutoff bigint;
begin
    if auth.uid() is null or not public.is_home_member(p_home_id) then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;
    select max(revision) into cutoff from (
        select revision from public.home_choices
        where home_id = p_home_id and revision > since_value
        order by revision
        limit limit_value
    ) as page;
    return jsonb_build_object(
        'choices', coalesce((
            select jsonb_agg(jsonb_build_object(
                'store', c.store, 'key', c.key, 'value', c.value, 'revision', c.revision
            ) order by c.revision)
            from public.home_choices as c
            where c.home_id = p_home_id and c.revision > since_value and c.revision <= coalesce(cutoff, since_value)
        ), '[]'::jsonb),
        'max_revision', coalesce(cutoff, since_value),
        'has_more', exists (
            select 1 from public.home_choices where home_id = p_home_id and revision > coalesce(cutoff, since_value)
        )
    );
end;
$$;

revoke all on function public.put_home_choices(uuid, jsonb) from public, anon;
grant execute on function public.put_home_choices(uuid, jsonb) to authenticated;
revoke all on function public.get_home_choices(uuid, bigint, integer) from public, anon;
grant execute on function public.get_home_choices(uuid, bigint, integer) to authenticated;
