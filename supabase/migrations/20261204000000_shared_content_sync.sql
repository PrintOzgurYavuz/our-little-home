-- Shared-home content: photos/memories, letters, per-person read state and
-- the private photo bucket. Design: docs/sync_design.md.
--
-- Clients never write these tables directly. Every write goes through a
-- SECURITY DEFINER function that checks membership, validates the record,
-- locks the home row (so revisions of one home commit in order) and stamps a
-- new revision from home_change_seq. Pulls ask for "everything after
-- revision N"; deleted records stay as tombstones so other devices learn
-- about the delete.

create sequence public.home_change_seq as bigint;

create table public.home_memories (
    home_id uuid not null references public.homes (id) on delete cascade,
    id text not null check (id ~ '^memory_[0-9a-f]{32}$'),
    title text not null default '' check (char_length(title) <= 300),
    description text not null default '' check (char_length(description) <= 10000),
    category text not null default '' check (char_length(category) <= 80),
    display_order integer not null default 0,
    frame_id text not null default '' check (char_length(frame_id) <= 120),
    placement jsonb check (placement is null or (jsonb_typeof(placement) = 'object' and octet_length(placement::text) <= 2000)),
    media_path text check (media_path is null or char_length(media_path) <= 300),
    created_by uuid references auth.users (id) on delete set null,
    updated_by uuid references auth.users (id) on delete set null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    revision bigint not null,
    deleted_at timestamptz,
    primary key (home_id, id)
);

create index home_memories_revision_idx on public.home_memories (home_id, revision);

create table public.home_letters (
    home_id uuid not null references public.homes (id) on delete cascade,
    id text not null check (id ~ '^letter_[0-9a-f]{32}$'),
    title text not null default '' check (char_length(title) <= 300),
    body text not null default '' check (char_length(body) <= 50000),
    category_id text not null default '' check (char_length(category_id) <= 80),
    open_when_text text not null default '' check (char_length(open_when_text) <= 120),
    sender_label text not null default '' check (char_length(sender_label) <= 80),
    recipient_label text not null default '' check (char_length(recipient_label) <= 80),
    pin_spot text not null default '' check (pin_spot in ('', 'fridge', 'corkboard', 'hallway', 'bedroom')),
    pin_slot integer not null default -1 check (pin_slot between -1 and 99),
    author_id uuid references auth.users (id) on delete set null,
    updated_by uuid references auth.users (id) on delete set null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    revision bigint not null,
    deleted_at timestamptz,
    primary key (home_id, id)
);

create index home_letters_revision_idx on public.home_letters (home_id, revision);

create table public.home_letter_reads (
    home_id uuid not null,
    letter_id text not null,
    user_id uuid not null references auth.users (id) on delete cascade,
    opened_at timestamptz not null default now(),
    primary key (home_id, letter_id, user_id),
    foreign key (home_id, letter_id) references public.home_letters (home_id, id) on delete cascade
);

alter table public.home_memories enable row level security;
alter table public.home_letters enable row level security;
alter table public.home_letter_reads enable row level security;

create policy "Home members can read memories"
on public.home_memories for select to authenticated
using ((select public.is_home_member(home_id)));

create policy "Home members can read letters"
on public.home_letters for select to authenticated
using ((select public.is_home_member(home_id)));

create policy "Members read their own letter receipts"
on public.home_letter_reads for select to authenticated
using (user_id = (select auth.uid()) and (select public.is_home_member(home_id)));

revoke all on public.home_memories from anon, authenticated;
revoke all on public.home_letters from anon, authenticated;
revoke all on public.home_letter_reads from anon, authenticated;
grant select on public.home_memories to authenticated;
grant select on public.home_letters to authenticated;
grant select on public.home_letter_reads to authenticated;
revoke all on sequence public.home_change_seq from public, anon, authenticated;

-- Shared guard: signed in, member of the home; locks the home row so that
-- writes to one home are serialised and revisions commit in order.
create or replace function public._lock_home_for_write(p_home_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before changing this home.';
    end if;
    if not exists (
        select 1 from public.home_members as member
        where member.home_id = p_home_id and member.user_id = current_user_id
    ) then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;
    perform 1 from public.homes where id = p_home_id for update;
    return current_user_id;
end;
$$;

revoke all on function public._lock_home_for_write(uuid) from public, anon, authenticated;

create or replace function public._valid_media_path(p_home_id uuid, p_memory_id text, p_path text)
returns boolean
language sql
immutable
set search_path = ''
as $$
    select p_path is null
        or p_path ~ ('^' || p_home_id::text || '/' || p_memory_id || '/[0-9a-f]{32}\.(jpg|png|webp)$');
$$;

-- Insert or update a memory. p_base_revision is the revision the client last
-- saw (0 for a record it created). If the server row moved on, nothing is
-- written and the current row comes back with conflict = true.
create or replace function public.put_memory(p_home_id uuid, p_record jsonb, p_base_revision bigint)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := public._lock_home_for_write(p_home_id);
    memory_id text := coalesce(p_record ->> 'id', '');
    existing public.home_memories%rowtype;
    saved public.home_memories%rowtype;
    clean_title text := btrim(coalesce(p_record ->> 'title', ''));
    new_media text := nullif(p_record ->> 'media_path', '');
begin
    if char_length(clean_title) < 1 then
        raise exception using errcode = '22023', message = 'A memory needs a title.';
    end if;
    if not public._valid_media_path(p_home_id, memory_id, new_media) then
        raise exception using errcode = '22023', message = 'Photo path is invalid.';
    end if;

    select * into existing from public.home_memories
    where home_id = p_home_id and id = memory_id;

    if found and existing.revision <> coalesce(p_base_revision, 0) then
        return jsonb_build_object('conflict', true, 'row', to_jsonb(existing));
    end if;

    insert into public.home_memories as m (
        home_id, id, title, description, category, display_order, frame_id,
        placement, media_path, created_by, updated_by, revision
    ) values (
        p_home_id, memory_id, clean_title,
        coalesce(p_record ->> 'description', ''),
        coalesce(p_record ->> 'category', ''),
        coalesce((p_record ->> 'display_order')::integer, 0),
        coalesce(p_record ->> 'frame_id', ''),
        case when jsonb_typeof(p_record -> 'placement') = 'object' and p_record -> 'placement' <> '{}'::jsonb
             then p_record -> 'placement' end,
        new_media, current_user_id, current_user_id,
        nextval('public.home_change_seq')
    )
    on conflict (home_id, id) do update set
        title = excluded.title,
        description = excluded.description,
        category = excluded.category,
        display_order = excluded.display_order,
        frame_id = excluded.frame_id,
        placement = excluded.placement,
        media_path = excluded.media_path,
        updated_by = current_user_id,
        updated_at = now(),
        revision = excluded.revision,
        deleted_at = null
    returning * into saved;

    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

create or replace function public.delete_memory(p_home_id uuid, p_id text, p_base_revision bigint)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := public._lock_home_for_write(p_home_id);
    existing public.home_memories%rowtype;
    saved public.home_memories%rowtype;
begin
    select * into existing from public.home_memories where home_id = p_home_id and id = p_id;
    if not found then
        return jsonb_build_object('conflict', false, 'row', null);
    end if;
    if existing.deleted_at is not null then
        return jsonb_build_object('conflict', false, 'row', to_jsonb(existing));
    end if;
    if existing.revision <> coalesce(p_base_revision, 0) then
        -- Someone edited it meanwhile: the edit wins over the delete.
        return jsonb_build_object('conflict', true, 'row', to_jsonb(existing));
    end if;
    update public.home_memories set
        title = '', description = '', placement = null, frame_id = '',
        deleted_at = now(), updated_at = now(), updated_by = current_user_id,
        revision = nextval('public.home_change_seq')
    where home_id = p_home_id and id = p_id
    returning * into saved;
    -- media_path is kept so clients can remove the stored file.
    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

-- Letters: the author writes the title, text and "open when" sentence. Any
-- member may pin/move (set_letter_pin) or delete a letter.
create or replace function public.put_letter(p_home_id uuid, p_record jsonb, p_base_revision bigint)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := public._lock_home_for_write(p_home_id);
    letter_id text := coalesce(p_record ->> 'id', '');
    existing public.home_letters%rowtype;
    saved public.home_letters%rowtype;
    clean_title text := btrim(coalesce(p_record ->> 'title', ''));
    clean_body text := coalesce(p_record ->> 'body', '');
begin
    if char_length(clean_title) < 1 or char_length(btrim(clean_body)) < 1 then
        raise exception using errcode = '22023', message = 'A letter needs a title and some text.';
    end if;

    select * into existing from public.home_letters
    where home_id = p_home_id and id = letter_id;

    if found then
        if existing.deleted_at is null and existing.author_id is distinct from current_user_id then
            raise exception using errcode = '42501', message = 'Only the person who wrote this letter can change its text.';
        end if;
        if existing.revision <> coalesce(p_base_revision, 0) then
            return jsonb_build_object('conflict', true, 'row', to_jsonb(existing));
        end if;
    end if;

    insert into public.home_letters as l (
        home_id, id, title, body, category_id, open_when_text, sender_label,
        recipient_label, pin_spot, pin_slot, author_id, updated_by, revision
    ) values (
        p_home_id, letter_id, clean_title, clean_body,
        coalesce(p_record ->> 'category_id', ''),
        btrim(coalesce(p_record ->> 'open_when_text', '')),
        coalesce(p_record ->> 'sender_label', ''),
        coalesce(p_record ->> 'recipient_label', ''),
        coalesce(p_record ->> 'pin_spot', ''),
        coalesce((p_record ->> 'pin_slot')::integer, -1),
        current_user_id, current_user_id,
        nextval('public.home_change_seq')
    )
    on conflict (home_id, id) do update set
        title = excluded.title,
        body = excluded.body,
        category_id = excluded.category_id,
        open_when_text = excluded.open_when_text,
        sender_label = excluded.sender_label,
        recipient_label = excluded.recipient_label,
        pin_spot = excluded.pin_spot,
        pin_slot = excluded.pin_slot,
        author_id = current_user_id,
        updated_by = current_user_id,
        updated_at = now(),
        revision = excluded.revision,
        deleted_at = null
    returning * into saved;

    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

create or replace function public.set_letter_pin(
    p_home_id uuid, p_id text, p_pin_spot text, p_pin_slot integer, p_base_revision bigint
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := public._lock_home_for_write(p_home_id);
    existing public.home_letters%rowtype;
    saved public.home_letters%rowtype;
begin
    select * into existing from public.home_letters where home_id = p_home_id and id = p_id;
    if not found or existing.deleted_at is not null then
        return jsonb_build_object('conflict', true, 'row', case when found then to_jsonb(existing) end);
    end if;
    if existing.revision <> coalesce(p_base_revision, 0) then
        return jsonb_build_object('conflict', true, 'row', to_jsonb(existing));
    end if;
    update public.home_letters set
        pin_spot = coalesce(p_pin_spot, ''),
        pin_slot = coalesce(p_pin_slot, -1),
        updated_by = current_user_id,
        updated_at = now(),
        revision = nextval('public.home_change_seq')
    where home_id = p_home_id and id = p_id
    returning * into saved;
    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

create or replace function public.delete_letter(p_home_id uuid, p_id text, p_base_revision bigint)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := public._lock_home_for_write(p_home_id);
    existing public.home_letters%rowtype;
    saved public.home_letters%rowtype;
begin
    select * into existing from public.home_letters where home_id = p_home_id and id = p_id;
    if not found then
        return jsonb_build_object('conflict', false, 'row', null);
    end if;
    if existing.deleted_at is not null then
        return jsonb_build_object('conflict', false, 'row', to_jsonb(existing));
    end if;
    if existing.revision <> coalesce(p_base_revision, 0) then
        return jsonb_build_object('conflict', true, 'row', to_jsonb(existing));
    end if;
    update public.home_letters set
        title = '', body = '', open_when_text = '', pin_spot = '', pin_slot = -1,
        deleted_at = now(), updated_at = now(), updated_by = current_user_id,
        revision = nextval('public.home_change_seq')
    where home_id = p_home_id and id = p_id
    returning * into saved;
    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

create or replace function public.mark_letter_read(p_home_id uuid, p_letter_id text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
begin
    if current_user_id is null or not public.is_home_member(p_home_id) then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;
    insert into public.home_letter_reads (home_id, letter_id, user_id)
    values (p_home_id, p_letter_id, current_user_id)
    on conflict do nothing;
    return jsonb_build_object('ok', true);
end;
$$;

-- Everything that changed after p_since, oldest first, at most p_limit rows
-- across both tables. Call again with the returned max_revision while
-- has_more is true. Read receipts (mine only) always come back whole.
create or replace function public.get_home_changes(p_home_id uuid, p_since bigint, p_limit integer default 200)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
    since_value bigint := greatest(coalesce(p_since, 0), 0);
    limit_value integer := least(greatest(coalesce(p_limit, 200), 1), 500);
    cutoff bigint;
begin
    if auth.uid() is null or not public.is_home_member(p_home_id) then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;

    select max(revision) into cutoff from (
        select revision from (
            select revision from public.home_memories where home_id = p_home_id and revision > since_value
            union all
            select revision from public.home_letters where home_id = p_home_id and revision > since_value
        ) as changed
        order by revision
        limit limit_value
    ) as page;

    return jsonb_build_object(
        'memories', coalesce((
            select jsonb_agg(to_jsonb(m) order by m.revision)
            from public.home_memories as m
            where m.home_id = p_home_id and m.revision > since_value and m.revision <= coalesce(cutoff, since_value)
        ), '[]'::jsonb),
        'letters', coalesce((
            select jsonb_agg(to_jsonb(l) order by l.revision)
            from public.home_letters as l
            where l.home_id = p_home_id and l.revision > since_value and l.revision <= coalesce(cutoff, since_value)
        ), '[]'::jsonb),
        'reads', coalesce((
            select jsonb_agg(jsonb_build_object('letter_id', r.letter_id, 'opened_at', r.opened_at))
            from public.home_letter_reads as r
            where r.home_id = p_home_id and r.user_id = auth.uid()
        ), '[]'::jsonb),
        'max_revision', coalesce(cutoff, since_value),
        'has_more', exists (
            select 1 from public.home_memories where home_id = p_home_id and revision > coalesce(cutoff, since_value)
            union all
            select 1 from public.home_letters where home_id = p_home_id and revision > coalesce(cutoff, since_value)
        )
    );
end;
$$;

do $$
declare
    fn text;
begin
    foreach fn in array array[
        'public.put_memory(uuid, jsonb, bigint)',
        'public.delete_memory(uuid, text, bigint)',
        'public.put_letter(uuid, jsonb, bigint)',
        'public.set_letter_pin(uuid, text, text, integer, bigint)',
        'public.delete_letter(uuid, text, bigint)',
        'public.mark_letter_read(uuid, text)',
        'public.get_home_changes(uuid, bigint, integer)'
    ] loop
        execute format('revoke all on function %s from public, anon', fn);
        execute format('grant execute on function %s to authenticated', fn);
    end loop;
end;
$$;

revoke all on function public._valid_media_path(uuid, text, text) from public, anon;
grant execute on function public._valid_media_path(uuid, text, text) to authenticated;

-- Photos: private bucket, files under <home_id>/<memory_id>/<32 hex>.<ext>.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('home-media', 'home-media', false, 10485760, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update set
    public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create or replace function public.is_home_media_member(object_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
    first_folder text := split_part(object_name, '/', 1);
begin
    if first_folder !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
        return false;
    end if;
    return public.is_home_member(first_folder::uuid);
end;
$$;

revoke all on function public.is_home_media_member(text) from public, anon;
grant execute on function public.is_home_media_member(text) to authenticated;

create policy "Home members read home photos"
on storage.objects for select to authenticated
using (bucket_id = 'home-media' and public.is_home_media_member(name));

create policy "Home members upload home photos"
on storage.objects for insert to authenticated
with check (bucket_id = 'home-media' and public.is_home_media_member(name));

create policy "Home members remove home photos"
on storage.objects for delete to authenticated
using (bucket_id = 'home-media' and public.is_home_media_member(name));
