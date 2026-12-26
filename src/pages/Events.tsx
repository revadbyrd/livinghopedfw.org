import {ButtonLink} from '../ButtonLink';
import {EventList} from '../EventList';
import {PageHead} from '../PageHead';

export function Events() {
  return (
    <>
      <title>Events | Living HOPE Services</title>
      <PageHead title="Events" tone="gold" />
      <div className="page wrap">
        <EventList heading="h2" />
        <ButtonLink label="See our programs" href="/#programs" variant="primary" />
      </div>
    </>
  );
}
