import {ButtonLink} from '../ButtonLink';
import {PageHead} from '../PageHead';

export function Events() {
  return (
    <>
      <title>Events | Living HOPE Services</title>
      <PageHead title="Events" tone="gold" />
      <div className="page wrap">
        <p>No events are posted right now.</p>
        <ButtonLink label="See our programs" href="/#programs" variant="primary" />
      </div>
    </>
  );
}
