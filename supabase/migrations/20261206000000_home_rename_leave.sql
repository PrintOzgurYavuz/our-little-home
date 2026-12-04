-- My Homes menu: rename a shared home (owner) and leave a shared home (any
-- member). Leaving never deletes photos or letters: the membership row goes,
-- the home and its content stay. When the owner leaves and someone else is
-- still a member, the longest-standing member becomes the owner.

create or replace function public.rename_home(p_home_id uuid, p_name text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
    clean_name text := btrim(coalesce(p_name, ''));
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before renaming a home.';
    end if;
    if char_length(clean_name) < 1 or char_length(clean_name) > 80 then
        raise exception using errcode = '22023', message = 'Home name must contain 1 to 80 characters.';
    end if;
    if not exists (
        select 1 from public.home_members as member
        where member.home_id = p_home_id
          and member.user_id = current_user_id
          and member.role = 'owner'
    ) then
        raise exception using errcode = '42501', message = 'Only the owner can rename this home.';
    end if;
    update public.homes set name = clean_name where id = p_home_id;
    return jsonb_build_object('home_id', p_home_id, 'name', clean_name);
end;
$$;

create or replace function public.leave_home(p_home_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
    leaving_role text;
    next_owner uuid;
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before leaving a home.';
    end if;
    select member.role into leaving_role
    from public.home_members as member
    where member.home_id = p_home_id and member.user_id = current_user_id;
    if leaving_role is null then
        raise exception using errcode = '42501', message = 'You are not a member of this home.';
    end if;
    delete from public.home_members
    where home_id = p_home_id and user_id = current_user_id;
    if leaving_role = 'owner' then
        select member.user_id into next_owner
        from public.home_members as member
        where member.home_id = p_home_id
        order by member.joined_at asc
        limit 1;
        if next_owner is not null then
            update public.home_members set role = 'owner'
            where home_id = p_home_id and user_id = next_owner;
        end if;
    end if;
    return jsonb_build_object('home_id', p_home_id, 'left', true, 'new_owner', next_owner);
end;
$$;

revoke all on function public.rename_home(uuid, text) from public, anon;
grant execute on function public.rename_home(uuid, text) to authenticated;
revoke all on function public.leave_home(uuid) from public, anon;
grant execute on function public.leave_home(uuid) to authenticated;
