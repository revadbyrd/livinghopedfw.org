import type {ReactNode} from 'react';
import {contact} from './contact';

export function ContactSection() {
  const {phone, email, address, hours} = contact;
  const details: [string, ReactNode][] = [
    ['Call', phone && <a href={`tel:${phone.replace(/[^\d+]/g, '')}`}>{phone}</a>],
    ['Write', email && <a href={`mailto:${email}`}>{email}</a>],
    ['Visit', address],
    ['Hours', hours],
  ];
  const known = details.filter(([, value]) => value);

  return (
    <section id="contact" className="contact">
      <h2>Contact us</h2>
      {known.length ? (
        <dl>
          {known.map(([name, value]) => (
            <div key={name}><dt>{name}</dt><dd>{value}</dd></div>
          ))}
        </dl>
      ) : (
        <p>Our phone number, email address, and hours will be posted here soon.</p>
      )}
    </section>
  );
}
