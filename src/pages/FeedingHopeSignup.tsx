import {useState, type FormEvent} from 'react';
import {Banner} from '@astryxdesign/core/Banner';
import {Button} from '@astryxdesign/core/Button';
import {Selector} from '@astryxdesign/core/Selector';
import {TextArea} from '@astryxdesign/core/TextArea';
import {TextInput} from '@astryxdesign/core/TextInput';
import {states} from '../content/states';

const empty = {
  firstName: '', middleName: '', lastName: '',
  address1: '', address2: '', city: '', state: 'TX', zip: '',
  phone: '', email: '', distribution: 'DEL', dietary: '',
};
type Fields = typeof empty;
type Errors = Partial<Record<keyof Fields, string>>;

const distributionMethods = [
  {value: 'DEL', label: 'Delivery'},
  {value: 'PCK', label: 'Client Pickup'},
];

function validate(fields: Fields): Errors {
  const errors: Errors = {};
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
  const [checked, setChecked] = useState(false);

  const field = (name: keyof Fields) => ({
    value: fields[name],
    onChange: (value: string | null) => {
      setFields(current => ({...current, [name]: value ?? ''}));
      setErrors(current => ({...current, [name]: undefined}));
      setChecked(false);
    },
    status: errors[name] ? {type: 'error' as const, message: errors[name]} : undefined,
    htmlName: name,
    size: 'lg' as const,
    width: '100%',
  });

  // TODO: send the form once its destination is chosen. Until then nothing leaves the page.
  function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const found = validate(fields);
    setErrors(found);
    const first = Object.keys(found)[0];
    setChecked(!first);
    if (first) event.currentTarget.querySelector<HTMLElement>(`[name="${first}"]`)?.focus();
  }

  return (
    <div className="page wrap">
      <title>Feeding Hope client prospect form | Living Hope Services</title>
      <h1>Feeding Hope client prospect form</h1>
      <p className="lead">
        Feeding Hope is a client-based program. Completing this form does not automatically make you a client. It
        provides us with a means to contact you to schedule a qualifying interview. If approved, you will be notified.
      </p>
      <Banner
        status="warning"
        title="This form is not taking requests yet"
        description="The new site is a preview. Nothing you type here is sent or saved."
      />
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
        <Button label="Send my information" type="submit" variant="primary" size="lg" />
        <div role="status">
          {checked && (
            <Banner
              status="info"
              title="Your answers are complete, but they were not sent"
              description="Living Hope Services has not received this form, because the new site is still a preview."
            />
          )}
        </div>
      </form>
    </div>
  );
}
