create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;

create table public.profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    display_name text not null check (char_length(display_name) between 1 and 80),
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create table public.homes (
    id uuid primary key default gen_random_uuid(),
    name text not null check (char_length(btrim(name)) between 1 and 80),
    created_by uuid not null references auth.users (id) on delete restrict,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create index homes_created_by_idx on public.homes (created_by);

create table public.home_members (
    id uuid primary key default gen_random_uuid(),
    home_id uuid not null references public.homes (id) on delete cascade,
    user_id uuid not null references auth.users (id) on delete cascade,
    role text not null check (role in ('owner', 'member')),
    joined_at timestamptz not null default now(),
    constraint home_members_home_user_unique unique (home_id, user_id)
);

create index home_members_user_id_idx on public.home_members (user_id);
create index home_members_home_role_idx on public.home_members (home_id, role);
create unique index home_members_single_owner_idx
    on public.home_members (home_id)
    where role = 'owner';

create table public.home_invitations (
    id uuid primary key default gen_random_uuid(),
    home_id uuid not null references public.homes (id) on delete cascade,
    created_by uuid not null references auth.users (id) on delete cascade,
    token_hash bytea not null unique,
    created_at timestamptz not null default now(),
    expires_at timestamptz not null,
    revoked_at timestamptz,
    used_at timestamptz,
    used_by uuid references auth.users (id) on delete set null,
    constraint home_invitations_expiration_after_creation check (expires_at > created_at),
    constraint home_invitations_use_fields_together check (used_by is null or used_at is not null)
);

create index home_invitations_home_id_idx on public.home_invitations (home_id);
create index home_invitations_expires_at_idx on public.home_invitations (expires_at);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at := now();
    return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger homes_set_updated_at
before update on public.homes
for each row execute function public.set_updated_at();

create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
    requested_name text;
begin
    requested_name := nullif(btrim(new.raw_user_meta_data ->> 'display_name'), '');
    insert into public.profiles (id, display_name)
    values (
        new.id,
        left(coalesce(requested_name, nullif(split_part(coalesce(new.email, ''), '@', 1), ''), 'Home member'), 80)
    );
    return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_auth_user();

insert into public.profiles (id, display_name)
select
    auth_user.id,
    left(
        coalesce(
            nullif(btrim(auth_user.raw_user_meta_data ->> 'display_name'), ''),
            nullif(split_part(coalesce(auth_user.email, ''), '@', 1), ''),
            'Home member'
        ),
        80
    )
from auth.users as auth_user
on conflict (id) do nothing;

create or replace function public.is_home_member(target_home_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
    select exists (
        select 1
        from public.home_members as member
        where member.home_id = target_home_id
          and member.user_id = (select auth.uid())
    );
$$;

revoke all on function public.is_home_member(uuid) from public, anon;
grant execute on function public.is_home_member(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.homes enable row level security;
alter table public.home_members enable row level security;
alter table public.home_invitations enable row level security;

create policy "Profiles are readable by their owner"
on public.profiles for select to authenticated
using (id = (select auth.uid()));

create policy "Profiles are editable by their owner"
on public.profiles for update to authenticated
using (id = (select auth.uid()))
with check (id = (select auth.uid()));

create policy "Home members can read their home"
on public.homes for select to authenticated
using ((select public.is_home_member(id)));

create policy "Home members can read membership of their home"
on public.home_members for select to authenticated
using ((select public.is_home_member(home_id)));

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (display_name) on public.profiles to authenticated;

revoke all on public.homes from anon, authenticated;
grant select on public.homes to authenticated;

revoke all on public.home_members from anon, authenticated;
grant select on public.home_members to authenticated;

revoke all on public.home_invitations from anon, authenticated;

create or replace function public.get_my_home()
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
    select jsonb_build_object(
        'home_id', home.id,
        'name', home.name,
        'role', member.role,
        'joined_at', member.joined_at
    )
    from public.home_members as member
    join public.homes as home on home.id = member.home_id
    where member.user_id = (select auth.uid())
    order by member.joined_at
    limit 1;
$$;

create or replace function public.create_home(p_name text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    new_home public.homes%rowtype;
    owner_id uuid := auth.uid();
    clean_name text := btrim(coalesce(p_name, ''));
begin
    if owner_id is null then
        raise exception using errcode = '28000', message = 'Sign in before creating a home.';
    end if;
    if char_length(clean_name) < 1 or char_length(clean_name) > 80 then
        raise exception using errcode = '22023', message = 'Home name must contain 1 to 80 characters.';
    end if;

    insert into public.homes (name, created_by)
    values (clean_name, owner_id)
    returning * into new_home;

    insert into public.home_members (home_id, user_id, role)
    values (new_home.id, owner_id, 'owner');

    return jsonb_build_object(
        'home_id', new_home.id,
        'name', new_home.name,
        'role', 'owner'
    );
end;
$$;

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

create or replace function public.join_home_with_invitation(p_token text)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
    token_value text := lower(btrim(coalesce(p_token, '')));
    token_digest bytea;
    invitation public.home_invitations%rowtype;
    home_name text;
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before joining a home.';
    end if;
    if token_value !~ '^[0-9a-f]{64}$' then
        raise exception using errcode = '22023', message = 'Invitation code is invalid or expired.';
    end if;
    token_digest := extensions.digest(convert_to(token_value, 'UTF8'), 'sha256');

    select * into invitation
    from public.home_invitations
    where token_hash = token_digest
    for update;

    if not found
       or invitation.revoked_at is not null
       or invitation.used_at is not null
       or invitation.expires_at <= now() then
        raise exception using errcode = '22023', message = 'Invitation code is invalid or expired.';
    end if;

    insert into public.home_members (home_id, user_id, role)
    values (invitation.home_id, current_user_id, 'member')
    on conflict (home_id, user_id) do nothing;

    update public.home_invitations
    set used_at = now(), used_by = current_user_id
    where id = invitation.id;

    select name into home_name from public.homes where id = invitation.home_id;
    return jsonb_build_object(
        'home_id', invitation.home_id,
        'name', home_name,
        'role', 'member'
    );
end;
$$;

create or replace function public.revoke_home_invitation(p_invitation_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
    current_user_id uuid := auth.uid();
    invitation_home_id uuid;
begin
    if current_user_id is null then
        raise exception using errcode = '28000', message = 'Sign in before revoking an invitation.';
    end if;

    select invitation.home_id into invitation_home_id
    from public.home_invitations as invitation
    join public.home_members as member
      on member.home_id = invitation.home_id
     and member.user_id = current_user_id
     and member.role = 'owner'
    where invitation.id = p_invitation_id
      and invitation.revoked_at is null
      and invitation.used_at is null
    for update of invitation;

    if invitation_home_id is null then
        raise exception using errcode = '42501', message = 'Invitation not found or you are not allowed to revoke it.';
    end if;

    update public.home_invitations
    set revoked_at = now()
    where id = p_invitation_id;
    return jsonb_build_object('revoked', true);
end;
$$;

revoke all on function public.get_my_home() from public, anon;
revoke all on function public.create_home(text) from public, anon;
revoke all on function public.create_home_invitation(uuid, integer) from public, anon;
revoke all on function public.join_home_with_invitation(text) from public, anon;
revoke all on function public.revoke_home_invitation(uuid) from public, anon;

grant execute on function public.get_my_home() to authenticated;
grant execute on function public.create_home(text) to authenticated;
grant execute on function public.create_home_invitation(uuid, integer) to authenticated;
grant execute on function public.join_home_with_invitation(text) to authenticated;
grant execute on function public.revoke_home_invitation(uuid) to authenticated;
