-- At most five people in one shared home (the owner included).
-- Before this there was no limit at all. A trigger checks every new member
-- row, so no path (an invitation, a direct insert by a future function) can
-- pass it. The home row is locked first, so two people joining at the same
-- moment cannot both become the sixth. Inviting is refused once the home is
-- full, so the owner learns it before sending a code.

create or replace function public.home_member_limit()
returns integer
language sql
immutable
set search_path = ''
as $$
    select 5;
$$;

create or replace function public.check_home_member_limit()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
    member_count integer;
begin
    perform 1 from public.homes where id = new.home_id for update;
    select count(*) into member_count
    from public.home_members
    where home_id = new.home_id
      and user_id <> new.user_id;
    if member_count >= public.home_member_limit() then
        raise exception using
            errcode = '23514',
            message = format('This home already has %s people, the most a home can have.', public.home_member_limit());
    end if;
    return new;
end;
$$;

drop trigger if exists home_members_limit on public.home_members;
create trigger home_members_limit
before insert on public.home_members
for each row execute function public.check_home_member_limit();

create or replace function public.create_home_invitation(
    p_home_id uuid,
    p_expires_in_seconds integer default 604800
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
    invitation_id uuid;
    invitation_token text;
    invitation_expiry timestamptz;
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before creating an invitation.';
    end if;
    if p_expires_in_seconds < 60 or p_expires_in_seconds > 2592000 then
        raise exception using errcode = '22023', message = 'Invitation expiry must be between 60 seconds and 30 days.';
    end if;
    if not exists (
        select 1
        from public.home_members as member
        where member.home_id = p_home_id
          and member.user_id = current_user_id
          and member.role = 'owner'
    ) then
        raise exception using errcode = '42501', message = 'Only the home owner can create invitations.';
    end if;
    if (select count(*) from public.home_members where home_id = p_home_id) >= public.home_member_limit() then
        raise exception using
            errcode = '23514',
            message = format('This home already has %s people, the most a home can have.', public.home_member_limit());
    end if;

    invitation_token := encode(extensions.gen_random_bytes(32), 'hex');
    invitation_expiry := now() + make_interval(secs => p_expires_in_seconds);
    insert into public.home_invitations (home_id, created_by, token_hash, expires_at)
    values (
        p_home_id,
        current_user_id,
        extensions.digest(convert_to(invitation_token, 'UTF8'), 'sha256'),
        invitation_expiry
    )
    returning id into invitation_id;

    return jsonb_build_object(
        'invitation_id', invitation_id,
        'token', invitation_token,
        'expires_at', invitation_expiry
    );
end;
$$;

revoke all on function public.home_member_limit() from public, anon;
grant execute on function public.home_member_limit() to authenticated;
revoke all on function public.check_home_member_limit() from public, anon, authenticated;
revoke all on function public.create_home_invitation(uuid, integer) from public, anon;
grant execute on function public.create_home_invitation(uuid, integer) to authenticated;
