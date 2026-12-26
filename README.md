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
