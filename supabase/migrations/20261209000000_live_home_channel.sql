-- Live togetherness: a private Supabase Realtime channel per home.
-- The game joins the channel "home:<home id>" with private: true. Only members
-- of that home may join it, see who is there (presence) and send or receive
-- its messages (broadcast: where each person walks, "something changed").
-- Nothing is stored: broadcast and presence messages are not kept.

create or replace function public.live_home_topic_allowed(p_topic text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
    if p_topic is null
       or p_topic !~ '^home:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
        return false;
    end if;
    return public.is_home_member(substr(p_topic, 6)::uuid);
end;
$$;

revoke all on function public.live_home_topic_allowed(text) from public, anon;
grant execute on function public.live_home_topic_allowed(text) to authenticated;

drop policy if exists "Home members receive their live home" on realtime.messages;
create policy "Home members receive their live home"
on realtime.messages
for select
to authenticated
using (
    realtime.messages.extension in ('broadcast', 'presence')
    and (select public.live_home_topic_allowed((select realtime.topic())))
);

drop policy if exists "Home members send to their live home" on realtime.messages;
create policy "Home members send to their live home"
on realtime.messages
for insert
to authenticated
with check (
    realtime.messages.extension in ('broadcast', 'presence')
    and (select public.live_home_topic_allowed((select realtime.topic())))
);
