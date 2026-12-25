import {useRef, useState, type FormEvent} from 'react';
import {Link} from 'react-router';
import {Banner} from '@astryxdesign/core/Banner';
import {Button} from '@astryxdesign/core/Button';
import {Selector} from '@astryxdesign/core/Selector';
import {TextArea} from '@astryxdesign/core/TextArea';
import {TextInput} from '@astryxdesign/core/TextInput';
import {states} from '../content/states';
import {canSubmit, submitFeedingHope} from '../submissions';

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

export default function FeedingHopeSignup() {
  const [fields, setFields] = useState(empty);
  const [errors, setErrors] = useState<Errors>({});
  const [progress, setProgress] = useState<'editing' | 'sending' | 'sent' | 'failed'>('editing');
  const trap = useRef<HTMLInputElement>(null);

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
    if (progress === 'sending') return;
    const found = validate(fields);
    setErrors(found);
    const first = Object.keys(empty).find(name => name in found);
    if (first) {
      event.currentTarget.querySelector<HTMLElement>(`[name="${first}"]`)?.focus();
      return;
    }
    setProgress('sending');
    try {
      // Only a bot fills in the hidden field. It sees a thank-you, and nothing is saved.
      if (!trap.current?.value) {
        await submitFeedingHope({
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
        });
      }
      setProgress('sent');
      window.scrollTo(0, 0);
    } catch {
      setProgress('failed');
    }
  }

  if (progress === 'sent') {
    return (
      <div className="page wrap" role="status">
        <title>Form received | Living Hope Services</title>
        <h1>We have your form</h1>
        <p>
          We will contact you to schedule a qualifying interview. Completing this form does not automatically make
          you a client. If approved, you will be notified.
        </p>
      </div>
    );
  }

  return (
    <div className="page wrap">
      <title>Feeding Hope client prospect form | Living Hope Services</title>
      <h1>Feeding Hope client prospect form</h1>
      <p className="lead">
        Feeding Hope is a client-based program. Completing this form does not automatically make you a client. It
        provides us with a means to contact you to schedule a qualifying interview. If approved, you will be notified.
      </p>
      {!canSubmit && (
        <Banner
          status="warning"
          title="This form is not taking requests yet"
          description="The new site is a preview. Nothing you type here is sent or saved."
        />
      )}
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
        <div className="trap" aria-hidden="true">
          <label htmlFor="website">Leave this field empty</label>
          <input ref={trap} id="website" name="website" tabIndex={-1} autoComplete="off" />
        </div>
        <p>
          We use your answers to contact you about Feeding Hope. Read our <Link to="/privacy">Privacy Statement</Link>.
        </p>
        <Button
          label="Submit"
          type="submit"
          variant="primary"
          size="lg"
          isDisabled={!canSubmit}
          isLoading={progress === 'sending'}
        />
        <div role="alert">
          {progress === 'failed' && (
            <Banner
              status="error"
              title="Your form was not sent"
              description="Your answers are still here. Check your internet connection, then select Submit again."
            />
          )}
        </div>
      </form>
    </div>
  );
}
