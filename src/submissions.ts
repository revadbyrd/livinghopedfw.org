// Both values are public by design: they ship to every visitor's browser. The
// table's rules decide what a visitor may do. Never put a secret key here.
export const SUPABASE_URL = 'https://wvvzqwasgrbiwzsezoso.supabase.co';
export const SUPABASE_PUBLISHABLE_KEY = 'sb_publishable_s5lo3JxHnQ3mRhpqGHCNLA_ed1yue3Y';

/** The one-file preview cannot reach the database. */
export const isPreview = import.meta.env.MODE === 'artifact';

export type Submission = {
  first_name: string;
  middle_name: string | null;
  last_name: string;
  address_line_1: string;
  address_line_2: string | null;
  city: string;
  state: string;
  zip_code: string;
  phone: string;
  email: string | null;
  distribution_method: string;
  dietary_notes: string | null;
};

/** Adds a visitor's form to the table. Throws if it was not saved. */
export async function submitFeedingHope(submission: Submission) {
  const response = await fetch(`${SUPABASE_URL}/rest/v1/feeding_hope_submissions`, {
    method: 'POST',
    // return=minimal: visitors may add a row but not read it back.
    headers: {
      apikey: SUPABASE_PUBLISHABLE_KEY,
      'Content-Type': 'application/json',
      Prefer: 'return=minimal',
    },
    body: JSON.stringify(submission),
    signal: AbortSignal.timeout(20_000),
  });
  if (!response.ok) throw new Error(`Form not saved: HTTP ${response.status}`);
}
