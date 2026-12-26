import {Query} from '@lucasmarkes/hairline/react';
import {ButtonLink} from '../ButtonLink';
import {PageHead} from '../PageHead';

export default function NotFound() {
  return (
    <>
      <title>Page not found | Living HOPE Services</title>
      <PageHead title="We could not find that page">
        <p>The address may have changed when the site was rebuilt.</p>
      </PageHead>
      <div className="page wrap">
        <ButtonLink label="Go to the home page" href="/" variant="primary" />
        <Query className="drawing" theme="light" aria-hidden="true" />
      </div>
    </>
  );
}
