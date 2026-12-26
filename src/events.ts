export type Event = {title: string; start: string; end: string; place: string; rsvpEmail?: string};

/**
 * Public events. Times carry the Dallas offset: -06:00 in winter, -05:00 during
 * daylight saving time. An event leaves the site by itself once it ends.
 */
export const events: Event[] = [
  {
    title: 'Community Front Door Meetup',
    start: '2027-01-23T10:30:00-06:00',
    end: '2027-01-23T13:30:00-06:00',
    place: '3403 Shelley Blvd\nDallas, TX 75211',
    rsvpEmail: 'moreinfo@livinghopedfw.org',
  },
];

export function upcomingEvents(now = Date.now()) {
  return events
    .filter(event => Date.parse(event.end) > now)
    .sort((a, b) => Date.parse(a.start) - Date.parse(b.start));
}
