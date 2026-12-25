-- Feeding Hope client prospect forms from the website.
-- The website may add a row. It may never read, change, or delete one.
create table public.feeding_hope_submissions (
  id bigint generated always as identity primary key,
  submitted_at timestamptz not null default now(),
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

alter table public.feeding_hope_submissions enable row level security;

-- Some Supabase projects grant every privilege on new tables, so clear them first.
revoke all on public.feeding_hope_submissions from public, anon, authenticated;

-- id and submitted_at are left out so that a visitor cannot set them.
grant insert (
  first_name, middle_name, last_name, address_line_1, address_line_2, city, state,
  zip_code, phone, email, distribution_method, dietary_notes
) on public.feeding_hope_submissions to anon;

create policy "Website visitors can submit the form"
  on public.feeding_hope_submissions for insert to anon with check (true);
