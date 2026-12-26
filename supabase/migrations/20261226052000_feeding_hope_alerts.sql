-- Emails the office when new Feeding Hope forms arrive.
--
-- Every five minutes a job looks for forms nobody has been told about. If there are
-- any, it calls the feeding-hope-alert Edge Function, which sends one email covering
-- all of them. Sending a form never waits for the email, or fails because of it.
--
-- Nothing is sent until alert_url and alert_key are in the Vault: see README.md.

create extension if not exists pg_cron;
create extension if not exists pg_net with schema extensions;

-- One row for each form the office has been told about.
create table private.feeding_hope_alerts (
  submission_id bigint primary key references public.feeding_hope_submissions (id) on delete cascade,
  alerted_at timestamptz not null default now()
);

alter table private.feeding_hope_alerts enable row level security;
revoke all on private.feeding_hope_alerts from public, anon, authenticated;

-- Forms sent before the alert existed are not news.
insert into private.feeding_hope_alerts (submission_id)
select id from public.feeding_hope_submissions;

create function private.request_feeding_hope_alert() returns void
language sql security definer set search_path = ''
as $$
  select net.http_post(
    url := address.decrypted_secret,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-alert-key', key.decrypted_secret),
    body := '{}'::jsonb,
    timeout_milliseconds := 60000
  )
  from vault.decrypted_secrets address, vault.decrypted_secrets key
  where address.name = 'alert_url' and key.name = 'alert_key'
    and exists (
      select 1 from public.feeding_hope_submissions s
      where not exists (select 1 from private.feeding_hope_alerts a where a.submission_id = s.id)
    );
$$;

revoke all on function private.request_feeding_hope_alert() from public;

select cron.schedule('feeding-hope-alert', '*/5 * * * *', 'select private.request_feeding_hope_alert()');
