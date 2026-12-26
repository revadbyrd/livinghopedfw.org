# livinghopedfw.org

The Living HOPE Services website, built with React, Vite, and the Astryx design system. The live site still runs on DNN; this is its replacement in progress.

```bash
npm install
npm run dev                 # work on the site locally
npm run build               # check types and build dist/
npm run preview:cloudflare  # build, then serve it the way Cloudflare will
npm run build:preview       # one HTML file in dist-preview/, for sharing
npm run theme               # after editing src/theme/livingHope.ts
```

- Pages are in `src/pages/`. The privacy statement and terms are in `src/content/`, copied word for word from the DNN site.
- `public/_redirects` sends the DNN site's addresses to the new ones.
- `wrangler.jsonc` is the Cloudflare Workers setup. Nothing is deployed yet.
- The Feeding Hope form saves to the `feeding_hope_submissions` table in Supabase. `supabase/migrations/` defines that table, the `staff` table, and what each role may do.
- The address book (the `adb_` tables and `sys_codes`) is defined in `supabase/migrations/20261225014909_address_book.sql`. Every new Feeding Hope form also creates a person there, or links to a matching one.
- `/records` is where staff and clients sign in, with a code sent to their email.
- `supabase/tests/roles.sql` checks every role's permissions and undoes its own changes. Run it after changing a rule.
- Keep "Confirm email" turned on in the Supabase sign-in settings. Staff roles depend on it.
- Never put a Supabase secret key, or anyone's personal details, in this repository. It is public.

## Alerts for new Feeding Hope forms

Every five minutes the database checks for new forms and, if there are any, has the `feeding-hope-alert` Edge Function send one email. The email gives only the number of forms and a link to sign in. If it fails, the next check tries again; the reason is in the function's logs.

To turn it on, in the Supabase project:

1. Deploy `supabase/functions/feeding-hope-alert`, with "Verify JWT" off.
2. Set the function's secrets: `ALERT_KEY` (a long random value), `ALERT_TO` (who gets the email), `SITE_URL` (the new site's address, with no slash at the end), `SMTP_HOST`, `SMTP_USER` (the sending mailbox) and `SMTP_PASSWORD`. The mail server must accept port 465, because Supabase blocks 587.
3. Run the `feeding_hope_alerts` migration.
4. Run this in the SQL editor, with the same key as step 2:

   ```sql
   select vault.create_secret('https://<project>.supabase.co/functions/v1/feeding-hope-alert', 'alert_url');
   select vault.create_secret('<the key>', 'alert_key');
   ```

To turn it off, run `select cron.unschedule('feeding-hope-alert');`. To change who gets the email, change `ALERT_TO`.
