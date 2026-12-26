import {Query} from '@lucasmarkes/hairline/react';
import {ButtonLink} from '../ButtonLink';

export default function NotFound() {
  return (
    <div className="page not-found wrap">
      <title>Page not found | Living HOPE Services</title>
      <h1>We could not find that page</h1>
      <p>The address may have changed when the site was rebuilt.</p>
      <ButtonLink label="Go to the home page" href="/" variant="primary" />
      <Query className="drawing" theme="light" aria-hidden="true" />
    </div>
  );
}
