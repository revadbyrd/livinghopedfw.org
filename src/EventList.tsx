import {upcomingEvents} from './events';

const inDallas = (options: Intl.DateTimeFormatOptions) =>
  new Intl.DateTimeFormat('en-US', {timeZone: 'America/Chicago', ...options});
const day = inDallas({dateStyle: 'full'});
const time = inDallas({timeStyle: 'short'});

export function EventList({heading: Heading}: {heading: 'h2' | 'h3'}) {
  const upcoming = upcomingEvents();
  if (!upcoming.length) return <p>No events are posted right now.</p>;
  return (
    <ul className="event-list">
      {upcoming.map(({title, start, end, place}) => {
        const from = new Date(start);
        return (
          <li key={start + title}>
            <Heading>{title}</Heading>
            <p><time dateTime={start}>{day.format(from)}</time></p>
            <p>{time.format(from)} to {time.format(new Date(end))}</p>
            <address>{place}</address>
          </li>
        );
      })}
    </ul>
  );
}
