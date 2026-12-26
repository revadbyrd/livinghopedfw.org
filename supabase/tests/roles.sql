-- Checks what each role can and cannot do. Everything is rolled back at the end,
-- so it is safe to run on the live database. It stops with an error on a failure.
begin;

create function pg_temp.sign_in(user_id uuid, method text default 'otp') returns void
language sql as $$
  select set_config('request.jwt.claims', json_build_object(
    'sub', user_id, 'role', 'authenticated',
    'amr', json_build_array(json_build_object('method', method))
  )::text, true);
$$;

-- Runs one statement as the current role and returns the number of rows it reached, or 'denied'.
create function pg_temp.attempt(statement text) returns text
language plpgsql as $$
declare n bigint;
begin
  execute statement;
  get diagnostics n = row_count;
  return n::text;
exception when insufficient_privilege then
  return 'denied';
end $$;

create function pg_temp.expect(who text, what text, got text, want text) returns void
language plpgsql as $$
begin
  if got is distinct from want then
    raise exception '% / %: got %, expected %', who, what, got, want;
  end if;
end $$;

insert into auth.users (id, email, email_confirmed_at)
select ('00000000-0000-4000-8000-00000000000' || n)::uuid, name || '@roles-test.example', now()
from (values (1, 'administrator'), (2, 'assistant'), (3, 'reporter'), (4, 'executive'), (5, 'client'), (6, 'neighbor')) v (n, name);

insert into public.staff (email, full_name, role)
select name || '@roles-test.example', 'Test', name
from unnest(array['administrator', 'assistant', 'reporter', 'executive']) name;

do $$
declare
  add_record constant text := 'insert into public.feeding_hope_submissions
    (first_name, last_name, address_line_1, city, state, zip_code, phone, distribution_method)
    values (''Test'', ''Person'', ''1 Example St'', ''Dallas'', ''TX'', ''75211'', ''214-555-0100'', ''Delivery'')';
  submissions constant text := 'public.feeding_hope_submissions where first_name = ''Test'' and last_name = ''Person''';
  add_staff constant text := 'insert into public.staff (email, full_name, role) values (''new@roles-test.example'', ''New'', ''administrator'')';
  staff_rows constant text := 'public.staff where email like ''%@roles-test.example''';
  p record;
  total bigint;
begin
  -- Not signed in: may only add.
  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  set local role anon;
  perform pg_temp.expect('visitor', 'add', pg_temp.attempt(add_record), '1');
  perform pg_temp.expect('visitor', 'see', pg_temp.attempt('select 1 from ' || submissions), 'denied');
  perform pg_temp.expect('visitor', 'update', pg_temp.attempt('update public.feeding_hope_submissions set city = ''X'''), 'denied');
  perform pg_temp.expect('visitor', 'delete', pg_temp.attempt('delete from ' || submissions), 'denied');
  perform pg_temp.expect('visitor', 'staff list', pg_temp.attempt('select 1 from public.staff'), 'denied');
  perform pg_temp.expect('visitor', 'alerts', pg_temp.attempt('select 1 from private.feeding_hope_alerts'), 'denied');
  perform pg_temp.expect('visitor', 'ask for alert', pg_temp.attempt('select private.request_feeding_hope_alert()'), 'denied');
  perform pg_temp.expect('visitor', 'delete old forms', pg_temp.attempt('select private.delete_old_feeding_hope_forms()'), 'denied');
  reset role;

  -- Two clients each add one record and reach only their own.
  for p in select * from (values (5, 'client'), (6, 'neighbor')) v (n, who) loop
    perform pg_temp.sign_in(('00000000-0000-4000-8000-00000000000' || p.n)::uuid);
    set local role authenticated;
    perform pg_temp.expect(p.who, 'add', pg_temp.attempt(add_record), '1');
    perform pg_temp.expect(p.who, 'see', pg_temp.attempt('select 1 from public.feeding_hope_submissions'), '1');
    perform pg_temp.expect(p.who, 'update', pg_temp.attempt('update public.feeding_hope_submissions set city = ''Irving'''), '1');
    perform pg_temp.expect(p.who, 'take over', pg_temp.attempt('update public.feeding_hope_submissions set account_id = null'), 'denied');
    perform pg_temp.expect(p.who, 'delete', pg_temp.attempt('delete from public.feeding_hope_submissions'), '0');
    perform pg_temp.expect(p.who, 'staff list', pg_temp.attempt('select 1 from public.staff'), '0');
    perform pg_temp.expect(p.who, 'alerts', pg_temp.attempt('select 1 from private.feeding_hope_alerts'), 'denied');
    perform pg_temp.expect(p.who, 'ask for alert', pg_temp.attempt('select private.request_feeding_hope_alert()'), 'denied');
    perform pg_temp.expect(p.who, 'delete old forms', pg_temp.attempt('select private.delete_old_feeding_hope_forms()'), 'denied');
    perform pg_temp.expect(p.who, 'make self staff', pg_temp.attempt(add_staff), 'denied');
    reset role;
  end loop;

  -- Staff.
  for p in select * from (values
    (2, 'assistant',     true,  true,  false),
    (3, 'reporter',      false, false, false),
    (4, 'executive',     true,  false, false),
    (1, 'administrator', true,  true,  true)
  ) v (n, who, adds, updates, deletes) loop
    execute 'select count(*) from ' || submissions into total;
    perform pg_temp.sign_in(('00000000-0000-4000-8000-00000000000' || p.n)::uuid);
    set local role authenticated;
    perform pg_temp.expect(p.who, 'see', pg_temp.attempt('select 1 from ' || submissions), total::text);
    perform pg_temp.expect(p.who, 'add', pg_temp.attempt(add_record), case when p.adds then '1' else 'denied' end);
    total := total + p.adds::int;
    perform pg_temp.expect(p.who, 'update', pg_temp.attempt('update public.feeding_hope_submissions set city = ''Dallas'' where first_name = ''Test'' and last_name = ''Person'''),
      case when p.updates then total::text else '0' end);
    perform pg_temp.expect(p.who, 'change own role', pg_temp.attempt('update public.staff set role = ''administrator'' where email = ''' || p.who || '@roles-test.example'''), '0');
    if p.who <> 'administrator' then
      perform pg_temp.expect(p.who, 'staff list', pg_temp.attempt('select 1 from ' || staff_rows), '1');
      perform pg_temp.expect(p.who, 'add staff', pg_temp.attempt(add_staff), 'denied');
      perform pg_temp.expect(p.who, 'delete', pg_temp.attempt('delete from ' || submissions), '0');
    else
      perform pg_temp.expect(p.who, 'staff list', pg_temp.attempt('select 1 from ' || staff_rows), '4');
      perform pg_temp.expect(p.who, 'add staff', pg_temp.attempt(add_staff), '1');
      perform pg_temp.expect(p.who, 'change staff', pg_temp.attempt('update public.staff set role = ''reporter'' where email = ''new@roles-test.example'''), '1');
      perform pg_temp.expect(p.who, 'remove staff', pg_temp.attempt('delete from public.staff where email = ''new@roles-test.example'''), '1');
      perform pg_temp.expect(p.who, 'remove self', pg_temp.attempt('delete from public.staff where email = ''administrator@roles-test.example'''), '0');
      perform pg_temp.expect(p.who, 'delete', pg_temp.attempt('delete from ' || submissions), total::text);
    end if;
    reset role;
  end loop;

  -- A password session under a staff address gets no staff access.
  perform pg_temp.sign_in('00000000-0000-4000-8000-000000000001', 'password');
  set local role authenticated;
  perform pg_temp.expect('password session', 'staff list', pg_temp.attempt('select 1 from public.staff'), '0');
  perform pg_temp.expect('password session', 'add staff', pg_temp.attempt(add_staff), 'denied');
  reset role;
end $$;

rollback;
select 'All role checks passed' as result;
