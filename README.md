# livinghopedfw.org

The Living Hope Services website, built with React, Vite, and the Astryx design system. The live site still runs on DNN; this is its replacement in progress.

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
- The Feeding Hope form saves to the `feeding_hope_submissions` table in Supabase. The table is defined in `supabase/migrations/`. The Submit button stays off until the two settings in `.env.example` are filled in.
- Visitors can add a submission but never read one. Never put a Supabase secret key in this repository.
