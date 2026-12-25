const url = import.meta.env.VITE_SUPABASE_URL;
const key = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

/** False until the Supabase settings in .env.example are filled in, and in the one-file preview. */
export const canSubmit = Boolean(url && key) && import.meta.env.MODE !== 'artifact';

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

/** Adds a row to feeding_hope_submissions. Throws if it was not saved. */
export async function submitFeedingHope(submission: Submission) {
  const response = await fetch(`${url}/rest/v1/feeding_hope_submissions`, {
    method: 'POST',
    // return=minimal: visitors may add a row but not read it back.
    headers: {apikey: key, 'Content-Type': 'application/json', Prefer: 'return=minimal'},
    body: JSON.stringify(submission),
    signal: AbortSignal.timeout(20_000),
  });
  if (!response.ok) throw new Error(`Form not saved: HTTP ${response.status}`);
}
