import {useRef, useState, type FormEvent, type ReactNode} from 'react';
import {Banner} from '@astryxdesign/core/Banner';
import {Button} from '@astryxdesign/core/Button';
import {Selector} from '@astryxdesign/core/Selector';
import {TextArea} from '@astryxdesign/core/TextArea';
import {TextInput} from '@astryxdesign/core/TextInput';
import {states} from './content/states';
import type {Submission} from './submissions';

const empty = {
  firstName: '', middleName: '', lastName: '',
  address1: '', address2: '', city: '', state: 'TX', zip: '',
  phone: '', email: '', distribution: 'Delivery', dietary: '',
};
type Fields = typeof empty;
type Errors = Partial<Record<keyof Fields, string>>;

const distributionMethods = [
  {value: 'Delivery', label: 'Delivery'},
  {value: 'Client Pickup', label: 'Client Pickup'},
];

// The same limits as the feeding_hope_submissions table.
const limits: Partial<Record<keyof Fields, number>> = {
  firstName: 30, middleName: 30, lastName: 30, address1: 150, address2: 150, city: 30,
  phone: 30, email: 255, dietary: 1000,
};

function validate(fields: Fields): Errors {
  const errors: Errors = {};
  for (const [name, limit] of Object.entries(limits) as [keyof Fields, number][]) {
    if (fields[name].trim().length > limit) errors[name] = `Use ${limit} characters or fewer.`;
  }
  if (!fields.firstName.trim()) errors.firstName = 'Enter your first name.';
  if (!fields.lastName.trim()) errors.lastName = 'Enter your last name.';
  if (!fields.address1.trim()) errors.address1 = 'Enter your street address.';
  if (!fields.city.trim()) errors.city = 'Enter your city.';
  if (!/^\d{5}(-\d{4})?$/.test(fields.zip.trim())) errors.zip = 'Enter a 5-digit ZIP code.';
  if (fields.phone.replace(/\D/g, '').length < 10) errors.phone = 'Enter a phone number with its area code.';
  if (fields.email.trim() && !/^\S+@\S+\.\S+$/.test(fields.email.trim())) errors.email = 'Check this email address.';
  return errors;
}

function toFields(record: Submission): Fields {
  return {
    firstName: record.first_name,
    middleName: record.middle_name ?? '',
    lastName: record.last_name,
    address1: record.address_line_1,
    address2: record.address_line_2 ?? '',
    city: record.city,
    state: record.state,
    zip: record.zip_code,
    phone: record.phone,
    email: record.email ?? '',
    distribution: record.distribution_method,
    dietary: record.dietary_notes ?? '',
  };
}

function toSubmission(fields: Fields): Submission {
  return {
    first_name: fields.firstName.trim(),
    middle_name: fields.middleName.trim() || null,
    last_name: fields.lastName.trim(),
    address_line_1: fields.address1.trim(),
    address_line_2: fields.address2.trim() || null,
    city: fields.city.trim(),
    state: fields.state,
    zip_code: fields.zip.trim(),
    phone: fields.phone.trim(),
    email: fields.email.trim() || null,
    distribution_method: fields.distribution,
    dietary_notes: fields.dietary.trim() || null,
  };
}

/** The Feeding Hope questions, used by the public page and by the records page. */
export function FeedingHopeForm({record, submitLabel, isDisabled, onSave, children}: {
  record?: Submission;
  submitLabel: string;
  isDisabled?: boolean;
  /** Rejects if the form was not saved. The answers then stay on the page. */
  onSave: (submission: Submission) => Promise<void>;
  /** Shown above the submit button. */
  children?: ReactNode;
}) {
  const [fields, setFields] = useState(record ? toFields(record) : empty);
  const [errors, setErrors] = useState<Errors>({});
  const [failed, setFailed] = useState(false);
  const [saving, setSaving] = useState(false);
  const busy = useRef(false);

  const field = (name: keyof Fields) => ({
    value: fields[name],
    onChange: (value: string | null) => {
      setFields(current => ({...current, [name]: value ?? ''}));
      setErrors(current => ({...current, [name]: undefined}));
    },
    status: errors[name] ? {type: 'error' as const, message: errors[name]} : undefined,
    htmlName: name,
    size: 'lg' as const,
    width: '100%',
  });

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy.current) return;
    const found = validate(fields);
    setErrors(found);
    const first = Object.keys(empty).find(name => name in found);
    if (first) {
      event.currentTarget.querySelector<HTMLElement>(`[name="${first}"]`)?.focus();
      return;
    }
    busy.current = true;
    setSaving(true);
    setFailed(false);
    try {
      await onSave(toSubmission(fields));
    } catch {
      setFailed(true);
    } finally {
      busy.current = false;
      setSaving(false);
    }
  }

  return (
    <form className="signup" onSubmit={submit} noValidate>
      <fieldset>
        <legend>Your name</legend>
        <div className="fields three">
          <TextInput label="First name" isRequired autoComplete="given-name" {...field('firstName')} />
          <TextInput label="Middle name" autoComplete="additional-name" {...field('middleName')} />
          <TextInput label="Last name" isRequired autoComplete="family-name" {...field('lastName')} />
        </div>
      </fieldset>
      <fieldset>
        <legend>Where you live</legend>
        <div className="fields two">
          <TextInput label="Address line 1" isRequired autoComplete="address-line1" {...field('address1')} />
          <TextInput label="Address line 2" autoComplete="address-line2" {...field('address2')} />
        </div>
        <div className="fields three">
          <TextInput label="City" isRequired autoComplete="address-level2" {...field('city')} />
          <Selector label="State" options={states} hasSearch {...field('state')} />
          <TextInput label="ZIP code" isRequired autoComplete="postal-code" inputMode="numeric" {...field('zip')} />
        </div>
      </fieldset>
      <fieldset>
        <legend>How to reach you</legend>
        <div className="fields two">
          <TextInput label="Phone number" type="tel" isRequired autoComplete="tel" {...field('phone')} />
          <TextInput label="Email address" type="email" autoComplete="email" {...field('email')} />
        </div>
      </fieldset>
      <fieldset>
        <legend>Your groceries</legend>
        <div className="fields two">
          <Selector label="Distribution method" options={distributionMethods} {...field('distribution')} />
        </div>
        <TextArea label="Dietary restrictions or preference" {...field('dietary')} />
      </fieldset>
      {children}
      <Button label={submitLabel} type="submit" variant="primary" size="lg" isDisabled={isDisabled} isLoading={saving} />
      <div role="alert">
        {failed && (
          <Banner
            status="error"
            title="This was not saved"
            description="Your answers are still here. Check your internet connection, then try again."
          />
        )}
      </div>
    </form>
  );
}
