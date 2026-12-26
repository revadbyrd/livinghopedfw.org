import {upcomingEvents} from './events';

const inDallas = (options: Intl.DateTimeFormatOptions) =>
  new Intl.DateTimeFormat('en-US', {timeZone: 'America/Chicago', ...options});
const day = inDallas({dateStyle: 'full'});
const longDate = inDallas({dateStyle: 'long'});
const time = inDallas({timeStyle: 'short'});

export function EventList({heading: Heading}: {heading: 'h2' | 'h3'}) {
  const upcoming = upcomingEvents();
  if (!upcoming.length) return <p>No events are posted right now.</p>;
  return (
    <ul className="event-list">
      {upcoming.map(({title, start, end, place, description, rsvpEmail}) => {
        const from = new Date(start);
        const subject = encodeURIComponent(`RSVP: ${title}, ${longDate.format(from)}`);
        return (
          <li key={start + title}>
            <Heading>{title}</Heading>
            <p><time dateTime={start}>{day.format(from)}</time></p>
            <p>{time.format(from)} to {time.format(new Date(end))}</p>
            <address>{place}</address>
            {description && <p className="event-text">{description}</p>}
            {rsvpEmail && <p className="rsvp">RSVP to <a href={`mailto:${rsvpEmail}?subject=${subject}`}>{rsvpEmail}</a></p>}
          </li>
        );
      })}
    </ul>
  );
}
