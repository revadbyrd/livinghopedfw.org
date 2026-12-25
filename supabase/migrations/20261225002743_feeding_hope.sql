-- Feeding Hope client prospect forms, and the roles that may work with them.
--
--                 see    add   update  delete
-- administrator   all    yes   all     all
-- assistant       all    yes   all     no
-- reporter        all    no    no      no
-- executive       all    yes   no      no
-- client          own    yes   own     no
-- not signed in   none   yes   no      no
--
-- A client is anyone signed in whose email address is not in the staff table.

-- Staff -----------------------------------------------------------------------

create table public.staff (
  email text primary key check (email = lower(btrim(email)) and email like '%_@_%'),
  full_name text not null check (length(btrim(full_name)) between 1 and 100),
  role text not null check (role in ('administrator', 'assistant', 'reporter', 'executive')),
  added_at timestamptz not null default now()
);

-- The Data API does not serve this schema, so nothing in it can be called from outside.
create schema private;
grant usage on schema private to anon, authenticated;

-- The signed-in person's staff role, or null. Staff sign in with an emailed
-- code, which proves they own the address. A password proves nothing: anyone
-- could register one under a staff address, so those sessions get no role.
create function private.staff_role() returns text
language sql stable security definer set search_path = ''
as $$
  select s.role
  from auth.users u
  join public.staff s on s.email = lower(u.email)
  where u.id = (select auth.uid())
    and u.email_confirmed_at is not null
    and not coalesce((select auth.jwt()) -> 'amr' @> '[{"method": "password"}]', true)
$$;

create function private.is_own_staff_row(row_email text) returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from auth.users u where u.id = (select auth.uid()) and lower(u.email) = row_email
  )
$$;

revoke all on function private.staff_role(), private.is_own_staff_row(text) from public;
grant execute on function private.staff_role(), private.is_own_staff_row(text) to anon, authenticated;

alter table public.staff enable row level security;
revoke all on public.staff from public, anon, authenticated;
grant select, insert (email, full_name, role), update (full_name, role), delete
  on public.staff to authenticated;

create policy "Administrators see all staff, others see themselves"
  on public.staff for select to authenticated
  using (
    (select private.staff_role()) = 'administrator'
    or ((select private.staff_role()) is not null and private.is_own_staff_row(email))
  );

create policy "Administrators add staff"
  on public.staff for insert to authenticated
  with check ((select private.staff_role()) = 'administrator');

-- Nobody can change or remove their own role, so one administrator always remains.
create policy "Administrators change other staff"
  on public.staff for update to authenticated
  using ((select private.staff_role()) = 'administrator' and not private.is_own_staff_row(email));

create policy "Administrators remove other staff"
  on public.staff for delete to authenticated
  using ((select private.staff_role()) = 'administrator' and not private.is_own_staff_row(email));

-- Submissions -----------------------------------------------------------------

-- Each row is one form as it was sent, not a client: sending the form does not make
-- someone a client. Client records, shared by all programs, can be a table of their own.
create table public.feeding_hope_submissions (
  id bigint generated always as identity primary key,
  submitted_at timestamptz not null default now(),
  -- The sign-in that sent the form. Empty when it was sent without signing in or added by staff.
  account_id uuid default (case when private.staff_role() is null then auth.uid() end)
    references auth.users (id) on delete set null,
  first_name text not null check (length(btrim(first_name)) between 1 and 30),
  middle_name text check (length(middle_name) <= 30),
  last_name text not null check (length(btrim(last_name)) between 1 and 30),
  address_line_1 text not null check (length(btrim(address_line_1)) between 1 and 150),
  address_line_2 text check (length(address_line_2) <= 150),
  city text not null check (length(btrim(city)) between 1 and 30),
  state text not null check (state ~ '^[A-Z]{2}$'),
  zip_code text not null check (zip_code ~ '^[0-9]{5}(-[0-9]{4})?$'),
  phone text not null check (length(phone) between 10 and 30),
  email text check (length(email) <= 255),
  distribution_method text not null check (distribution_method in ('Delivery', 'Client Pickup')),
  dietary_notes text check (length(dietary_notes) <= 1000)
);

create index on public.feeding_hope_submissions (account_id);

alter table public.feeding_hope_submissions enable row level security;

-- Column lists leave out id, submitted_at and account_id, so nobody can set them.
revoke all on public.feeding_hope_submissions from public, anon, authenticated;
grant insert (
  first_name, middle_name, last_name, address_line_1, address_line_2, city, state,
  zip_code, phone, email, distribution_method, dietary_notes
) on public.feeding_hope_submissions to anon, authenticated;
grant update (
  first_name, middle_name, last_name, address_line_1, address_line_2, city, state,
  zip_code, phone, email, distribution_method, dietary_notes
) on public.feeding_hope_submissions to authenticated;
grant select, delete on public.feeding_hope_submissions to authenticated;

create policy "Website visitors submit the form"
  on public.feeding_hope_submissions for insert to anon
  with check (account_id is null);

create policy "Staff see every record, clients see their own"
  on public.feeding_hope_submissions for select to authenticated
  using (
    (select private.staff_role()) is not null
    or account_id = (select auth.uid())
  );

create policy "Everyone but reporters adds records"
  on public.feeding_hope_submissions for insert to authenticated
  with check (
    (select private.staff_role()) in ('administrator', 'assistant', 'executive')
    or ((select private.staff_role()) is null and account_id = (select auth.uid()))
  );

create policy "Administrators and assistants update all, clients their own"
  on public.feeding_hope_submissions for update to authenticated
  using (
    (select private.staff_role()) in ('administrator', 'assistant')
    or ((select private.staff_role()) is null and account_id = (select auth.uid()))
  );

create policy "Administrators delete records"
  on public.feeding_hope_submissions for delete to authenticated
  using ((select private.staff_role()) = 'administrator');
