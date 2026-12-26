import type {ReactNode} from 'react';
import {contact} from './contact';

export function ContactSection() {
  const {phone, email, address, hours} = contact;
  const details: [string, ReactNode][] = [
    ['Office phone', phone && <a href={`tel:+1${phone.replace(/\D/g, '')}`}>{phone}</a>],
    ['Email', email && <a href={`mailto:${email}`}>{email}</a>],
    ['Address', address],
    ['Office hours', hours],
  ];

  return (
    <section id="contact" className="contact">
      <h2>Contact us</h2>
      <dl>
        {details.filter(([, value]) => value).map(([name, value]) => (
          <div key={name}><dt>{name}</dt><dd>{value}</dd></div>
        ))}
      </dl>
    </section>
  );
}
