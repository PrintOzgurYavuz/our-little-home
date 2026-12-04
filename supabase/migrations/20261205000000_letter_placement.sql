-- Letters can hang anywhere a photo can: on any wall (taped) or on a
-- corkboard (pinned). The free position is stored as a small JSON object in
-- surface-local coordinates, exactly like a photo's placement:
--   {"surface_id": "...", "position": [x, y, z], "rotation": deg, "scale": s}
-- A letter is either in a fixed pin spot, freely placed, or in the drawer.

alter table public.home_letters
    add column if not exists placement jsonb not null default '{}'::jsonb;

alter table public.home_letters
    drop constraint if exists home_letters_placement_check;
alter table public.home_letters
    add constraint home_letters_placement_check
    check (jsonb_typeof(placement) = 'object' and octet_length(placement::text) <= 1000);

-- put_letter: unchanged rules; it now also stores the placement when the
-- record carries one, and keeps the existing placement when it does not
-- (so older game builds never wipe a letter off the wall).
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
    has_placement boolean := p_record ? 'placement' and jsonb_typeof(p_record -> 'placement') = 'object';
    new_placement jsonb := case when has_placement then p_record -> 'placement' else '{}'::jsonb end;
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
        recipient_label, pin_spot, pin_slot, placement, author_id, updated_by, revision
    ) values (
        p_home_id, letter_id, clean_title, clean_body,
        coalesce(p_record ->> 'category_id', ''),
        btrim(coalesce(p_record ->> 'open_when_text', '')),
        coalesce(p_record ->> 'sender_label', ''),
        coalesce(p_record ->> 'recipient_label', ''),
        coalesce(p_record ->> 'pin_spot', ''),
        coalesce((p_record ->> 'pin_slot')::integer, -1),
        new_placement,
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
        placement = case when has_placement then excluded.placement else l.placement end,
        author_id = current_user_id,
        updated_by = current_user_id,
        updated_at = now(),
        revision = excluded.revision,
        deleted_at = null
    returning * into saved;

    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

-- Any member may move a letter: a fixed pin spot, a free placement, or the
-- drawer (empty spot and empty placement).
create or replace function public.set_letter_place(
    p_home_id uuid, p_id text, p_pin_spot text, p_pin_slot integer, p_placement jsonb, p_base_revision bigint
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
        placement = case when jsonb_typeof(p_placement) = 'object' then p_placement else '{}'::jsonb end,
        updated_by = current_user_id,
        updated_at = now(),
        revision = nextval('public.home_change_seq')
    where home_id = p_home_id and id = p_id
    returning * into saved;
    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

-- A deleted letter also leaves the wall.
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
        placement = '{}'::jsonb,
        deleted_at = now(), updated_at = now(), updated_by = current_user_id,
        revision = nextval('public.home_change_seq')
    where home_id = p_home_id and id = p_id
    returning * into saved;
    return jsonb_build_object('conflict', false, 'row', to_jsonb(saved));
end;
$$;

revoke all on function public.set_letter_place(uuid, text, text, integer, jsonb, bigint) from public, anon;
grant execute on function public.set_letter_place(uuid, text, text, integer, jsonb, bigint) to authenticated;
revoke all on function public.put_letter(uuid, jsonb, bigint) from public, anon;
grant execute on function public.put_letter(uuid, jsonb, bigint) to authenticated;
revoke all on function public.delete_letter(uuid, text, bigint) from public, anon;
grant execute on function public.delete_letter(uuid, text, bigint) to authenticated;
