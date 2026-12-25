import {createClient} from '@supabase/supabase-js';
import {SUPABASE_PUBLISHABLE_KEY, SUPABASE_URL, type Submission} from './submissions';

export const supabase = createClient(SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY);

export type Role = 'administrator' | 'assistant' | 'reporter' | 'executive' | 'client';
export type Staff = {email: string; full_name: string; role: Exclude<Role, 'client'>};
export type SavedRecord = Submission & {id: number; submitted_at: string};

// Decides which buttons to show. The database enforces the same rules itself.
export const can = {
  add: (role: Role) => role !== 'reporter',
  update: (role: Role) => role === 'administrator' || role === 'assistant' || role === 'client',
  delete: (role: Role) => role === 'administrator',
  manageStaff: (role: Role) => role === 'administrator',
};

/** The rows a change reached. The database skips rows a person may not touch without an error. */
export function mustReachOne(result: {data: unknown[] | null; error: unknown}) {
  if (result.error || result.data?.length !== 1) throw result.error ?? new Error('Nothing was changed');
}
