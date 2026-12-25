import {useCallback, useEffect, useState, type FormEvent} from 'react';
import {AlertDialog} from '@astryxdesign/core/AlertDialog';
import {Banner} from '@astryxdesign/core/Banner';
import {Button} from '@astryxdesign/core/Button';
import {Selector} from '@astryxdesign/core/Selector';
import {proportional, Table} from '@astryxdesign/core/Table';
import {TextInput} from '@astryxdesign/core/TextInput';
import {mustReachOne, supabase, type Staff} from '../records';

const roles = [
  {value: 'administrator', label: 'Administrator'},
  {value: 'assistant', label: 'Assistant'},
  {value: 'reporter', label: 'Reporter'},
  {value: 'executive', label: 'Executive'},
];

/** Lets an administrator choose who is staff. Their own row has no controls: nobody can change their own role. */
export function StaffList({ownEmail}: {ownEmail: string}) {
  const [staff, setStaff] = useState<Staff[]>([]);
  const [person, setPerson] = useState<Staff>({email: '', full_name: '', role: 'assistant'});
  const [removing, setRemoving] = useState<Staff | null>(null);
  const [error, setError] = useState('');

  const load = useCallback(async () => {
    const {data, error} = await supabase.from('staff').select('email, full_name, role').order('full_name');
    if (error) setError('The staff list could not be loaded.');
    else setStaff(data as Staff[]);
  }, []);
  useEffect(() => { void load(); }, [load]);

  async function change(message: string, action: PromiseLike<{data: unknown[] | null; error: unknown}>) {
    setError('');
    try {
      mustReachOne(await action);
      return true;
    } catch {
      setError(message);
      return false;
    } finally {
      await load();
    }
  }

  async function add(event: FormEvent) {
    event.preventDefault();
    const row = {...person, email: person.email.trim().toLowerCase(), full_name: person.full_name.trim()};
    const added = await change(
      'That person was not added. Check the email address, and that they are not already listed.',
      supabase.from('staff').insert(row).select('email'),
    );
    if (added) setPerson({email: '', full_name: '', role: 'assistant'});
  }

  return (
    <section className="staff">
      <h2>Staff</h2>
      <p>People listed here get their role when they sign in with this email address. Adding someone does not email them.</p>
      <div role="alert">{error && <Banner status="error" title={error} />}</div>
      <Table
        data={staff}
        idKey="email"
        columns={[
          {key: 'full_name', header: 'Name', width: proportional(1, {minWidth: 150})},
          {key: 'email', header: 'Email', width: proportional(1, {minWidth: 220})},
          {
            key: 'role',
            header: 'Role',
            width: proportional(1, {minWidth: 190}),
            renderCell: s =>
              s.email === ownEmail ? (
                `${roles.find(r => r.value === s.role)?.label} (you)`
              ) : (
                <Selector
                  label={`Role for ${s.full_name}`}
                  isLabelHidden
                  options={roles}
                  value={s.role}
                  onChange={role =>
                    void change('That role was not changed.', supabase.from('staff').update({role}).eq('email', s.email).select('email'))
                  }
                />
              ),
          },
          {
            key: 'remove',
            header: 'Remove',
            width: proportional(1, {minWidth: 110}),
            renderCell: s =>
              s.email === ownEmail ? null : (
                <Button label={`Remove ${s.full_name}`} size="sm" onClick={() => setRemoving(s)}>Remove</Button>
              ),
          },
        ]}
      />
      <form className="staff-add" onSubmit={add}>
        <TextInput label="Name" isRequired width="100%" value={person.full_name} onChange={full_name => setPerson({...person, full_name})} />
        <TextInput label="Email address" type="email" isRequired width="100%" value={person.email} onChange={email => setPerson({...person, email})} />
        <Selector label="Role" options={roles} width="100%" value={person.role} onChange={role => setPerson({...person, role: role as Staff['role']})} />
        <Button label="Add to staff" type="submit" variant="primary" isDisabled={!person.full_name.trim() || !person.email.trim()} />
      </form>
      <AlertDialog
        isOpen={removing !== null}
        onOpenChange={isOpen => !isOpen && setRemoving(null)}
        title={`Remove ${removing?.full_name ?? ''} from staff?`}
        description="They will no longer see other people's records."
        actionLabel="Remove"
        onAction={async () => {
          await change('That person was not removed.', supabase.from('staff').delete().eq('email', removing!.email).select('email'));
          setRemoving(null);
        }}
      />
    </section>
  );
}
