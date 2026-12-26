-- Feeding Hope forms are kept for 30 days, counted from when they were sent.
--
-- This only defines the rule. It deletes nothing until it is scheduled: see README.md.
--
-- Changing a form does not restart its 30 days. The person's address book entry stays.

create function private.delete_old_feeding_hope_forms() returns bigint
language sql security definer set search_path = ''
as $$
  with deleted as (
    delete from public.feeding_hope_submissions
    where submitted_at < now() - interval '30 days'
    returning 1
  )
  select count(*) from deleted;
$$;

revoke all on function private.delete_old_feeding_hope_forms() from public;
