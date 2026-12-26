import {useCallback, useEffect, useState, type FormEvent} from 'react';
import type {Session} from '@supabase/supabase-js';
import {AlertDialog} from '@astryxdesign/core/AlertDialog';
import {Banner} from '@astryxdesign/core/Banner';
import {Button} from '@astryxdesign/core/Button';
import {Dialog, DialogHeader} from '@astryxdesign/core/Dialog';
import {EmptyState} from '@astryxdesign/core/EmptyState';
import {proportional, Table} from '@astryxdesign/core/Table';
import {TextInput} from '@astryxdesign/core/TextInput';
import {FeedingHopeForm} from '../FeedingHopeForm';
import {PageHead} from '../PageHead';
import {can, mustReachOne, supabase, type Role, type SavedRecord} from '../records';
import {isPreview, type Submission} from '../submissions';
import {StaffList} from './StaffList';

export default function Records() {
  // undefined until the browser's saved sign-in has been checked
  const [session, setSession] = useState<Session | null | undefined>(isPreview ? null : undefined);

  useEffect(() => {
    if (isPreview) return;
    const {data} = supabase.auth.onAuthStateChange((_event, next) => setSession(next));
    return () => data.subscription.unsubscribe();
  }, []);

  return (
    <>
      <title>Records | Living HOPE Services</title>
      {session === null && <SignIn />}
      {session && <SignedIn key={session.user.id} email={session.user.email ?? ''} />}
    </>
  );
}

function SignIn() {
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [codeSent, setCodeSent] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function submit(event: FormEvent) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError('');
    if (codeSent) {
      const result = await supabase.auth.verifyOtp({email: email.trim(), token: code.trim(), type: 'email'});
      if (result.error) setError('That code did not work. Check it, or start again to get a new one.');
    } else {
      const result = await supabase.auth.signInWithOtp({
        email: email.trim(),
        options: {emailRedirectTo: `${window.location.origin}/records`},
      });
      if (result.error) setError('We could not send a code to that address. Wait a minute, then try again.');
      else setCodeSent(true);
    }
    setBusy(false);
  }

  return (
    <>
      <PageHead title="Sign in">
        <p>For staff, and for Feeding Hope clients who want to see or update their own forms.</p>
      </PageHead>
      <div className="page records wrap">
        {isPreview && <Banner status="warning" title="Sign-in does not work in this preview" />}
        <form className="sign-in" onSubmit={submit}>
          <TextInput
            label="Email address"
            type="email"
            autoComplete="email"
            isRequired
            size="lg"
            width="100%"
            value={email}
            onChange={setEmail}
            isDisabled={codeSent}
          />
          {codeSent && (
            <TextInput
              label="Code from your email"
              inputMode="numeric"
              autoComplete="one-time-code"
              isRequired
              hasAutoFocus
              size="lg"
              width="100%"
              value={code}
              onChange={setCode}
            />
          )}
          <div className="actions">
            <Button
              label={codeSent ? 'Sign in' : 'Email me a code'}
              type="submit"
              variant="primary"
              size="lg"
              isLoading={busy}
              isDisabled={isPreview || !(codeSent ? code : email).trim()}
            />
            {codeSent && (
              <Button label="Start again" size="lg" onClick={() => { setCodeSent(false); setCode(''); setError(''); }} />
            )}
          </div>
          <div role="alert">{error && <Banner status="error" title={error} />}</div>
        </form>
      </div>
    </>
  );
}

const roleNames: Record<Role, string> = {
  administrator: 'Administrator',
  assistant: 'Assistant',
  reporter: 'Reporter',
  executive: 'Executive',
  client: 'Client',
};

const PAGE_SIZE = 50;
const fullName = (r: Submission) => [r.first_name, r.middle_name, r.last_name].filter(Boolean).join(' ');
const date = (r: SavedRecord) => new Date(r.submitted_at).toLocaleDateString('en-US', {dateStyle: 'medium'});

function SignedIn({email}: {email: string}) {
  const [role, setRole] = useState<Role>();
  const [records, setRecords] = useState<SavedRecord[]>([]);
  const [total, setTotal] = useState(0);
  const [page, setPage] = useState(0);
  const [failed, setFailed] = useState(false);
  const [open, setOpen] = useState<SavedRecord | 'new' | null>(null);
  const [deleting, setDeleting] = useState<SavedRecord | null>(null);
  const [deleteFailed, setDeleteFailed] = useState(false);

  const load = useCallback(async () => {
    const [staff, list] = await Promise.all([
      supabase.from('staff').select('role').eq('email', email.toLowerCase()).maybeSingle(),
      supabase
        .from('feeding_hope_submissions')
        .select('*', {count: 'exact'})
        .order('id', {ascending: false})
        .range(page * PAGE_SIZE, (page + 1) * PAGE_SIZE - 1),
    ]);
    setFailed(Boolean(staff.error || list.error));
    if (staff.error || list.error) return;
    setRole((staff.data?.role as Role | undefined) ?? 'client');
    setRecords(list.data as SavedRecord[]);
    setTotal(list.count ?? 0);
  }, [email, page]);

  useEffect(() => { void load(); }, [load]);

  async function save(submission: Submission) {
    const table = supabase.from('feeding_hope_submissions');
    mustReachOne(
      open === 'new'
        ? await table.insert(submission).select('id')
        : await table.update(submission).eq('id', open!.id).select('id'),
    );
    setOpen(null);
    await load();
  }

  async function remove() {
    try {
      mustReachOne(await supabase.from('feeding_hope_submissions').delete().eq('id', deleting!.id).select('id'));
      setDeleteFailed(false);
      if (records.length === 1 && page > 0) setPage(page - 1);
      else await load();
    } catch {
      setDeleteFailed(true);
    }
    setDeleting(null);
  }

  const signOut = <Button label="Sign out" onClick={() => void supabase.auth.signOut({scope: 'local'})} />;

  if (!role) {
    return failed ? (
      <>
        <PageHead title="Records" />
        <div className="page records wrap">
          <Banner status="error" title="The records could not be loaded" description="Check your internet connection." />
          <div className="actions"><Button label="Try again" variant="primary" onClick={() => void load()} />{signOut}</div>
        </div>
      </>
    ) : (
      <div className="page records wrap"><p role="status">Loading records…</p></div>
    );
  }

  const first = page * PAGE_SIZE + 1;
  return (
    <>
      <PageHead title={role === 'client' ? 'Your Feeding Hope forms' : 'Feeding Hope records'} />
      <div className="page records wrap">
        <div className="records-bar">
          <p>{email}, {roleNames[role]}</p>
          <div className="actions">
            {can.add(role) && <Button label="Add a record" variant="primary" onClick={() => setOpen('new')} />}
            {signOut}
          </div>
      </div>
      {failed && <Banner status="error" title="The newest records could not be loaded" />}
      {deleteFailed && <Banner status="error" title="That record was not deleted" />}

      <Table
        data={records}
        idKey="id"
        emptyState={<EmptyState title="No forms yet" isCompact />}
        columns={[
          {
            key: 'name',
            header: 'Name',
            width: proportional(2, {minWidth: 180}),
            renderCell: r => <Button label={fullName(r)} variant="ghost" size="sm" onClick={() => setOpen(r)} />,
          },
          {key: 'submitted_at', header: 'Received', width: proportional(1, {minWidth: 120}), renderCell: r => date(r)},
          {key: 'phone', header: 'Phone', width: proportional(1, {minWidth: 140})},
          {key: 'city', header: 'City', width: proportional(1, {minWidth: 110})},
          {key: 'distribution_method', header: 'Method', width: proportional(1, {minWidth: 130})},
          ...(can.delete(role)
            ? [{
                key: 'delete',
                header: 'Delete',
                width: proportional(1, {minWidth: 100}),
                renderCell: (r: SavedRecord) => (
                  <Button label={`Delete ${fullName(r)}`} variant="destructive" size="sm" onClick={() => setDeleting(r)}>
                    Delete
                  </Button>
                ),
              }]
            : []),
        ]}
      />
      {total > PAGE_SIZE && (
        <div className="records-bar">
          <p>{first} to {first + records.length - 1} of {total}</p>
          <div className="actions">
            <Button label="Newer" isDisabled={page === 0} onClick={() => setPage(page - 1)} />
            <Button label="Older" isDisabled={first + PAGE_SIZE > total} onClick={() => setPage(page + 1)} />
          </div>
        </div>
      )}

      {can.manageStaff(role) && <StaffList ownEmail={email.toLowerCase()} />}

      <Dialog isOpen={open !== null} onOpenChange={isOpen => !isOpen && setOpen(null)} purpose="form" width={760} maxHeight="90dvh">
        {open && (
          <>
            <DialogHeader
              title={open === 'new' ? 'Add a record' : fullName(open)}
              subtitle={open === 'new' ? undefined : `Received ${date(open)}`}
              onOpenChange={() => setOpen(null)}
            />
            <div className="record">
              {open === 'new' || can.update(role) ? (
                <FeedingHopeForm record={open === 'new' ? undefined : open} submitLabel="Save" onSave={save} />
              ) : (
                <Details record={open} />
              )}
            </div>
          </>
        )}
      </Dialog>
      <AlertDialog
        isOpen={deleting !== null}
        onOpenChange={isOpen => !isOpen && setDeleting(null)}
        title={deleting ? `Delete the record for ${fullName(deleting)}?` : ''}
        description="This cannot be undone."
        actionLabel="Delete"
        onAction={remove}
      />
      </div>
    </>
  );
}

function Details({record: r}: {record: SavedRecord}) {
  const rows = [
    ['Address', [r.address_line_1, r.address_line_2, `${r.city}, ${r.state} ${r.zip_code}`].filter(Boolean).join(', ')],
    ['Phone', r.phone],
    ['Email', r.email],
    ['Distribution method', r.distribution_method],
    ['Dietary restrictions or preference', r.dietary_notes],
  ];
  return (
    <dl>
      {rows.map(([name, value]) => (
        <div key={name}><dt>{name}</dt><dd>{value || 'Not given'}</dd></div>
      ))}
    </dl>
  );
}
