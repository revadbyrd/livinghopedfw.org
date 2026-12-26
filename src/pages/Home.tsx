import education from '../assets/education.webp';
import feedingHope from '../assets/feeding-hope.webp';
import hope from '../assets/hope.webp';
import logoFull from '../assets/logo-full.webp';
import pathways from '../assets/pathways-2-promise.webp';
import {ButtonLink} from '../ButtonLink';
import {EventList} from '../EventList';
import {GROCERY_DONATION_URL} from '../links';
import {RollingBanner, type Slide} from '../RollingBanner';

const slides: Slide[] = [
  {
    tone: 'green',
    title: 'Helping Other People Excel (HOPE)',
    text: 'Food, education, support, and advocacy for our Oak Cliff neighbors.',
    button: {label: 'Become a client', href: '/feeding-hope-signup'},
    image: {src: hope, width: 492, height: 500, position: '50% 30%', alt: 'Neighbors of several generations smiling together outdoors'},
  },
  {
    tone: 'gold',
    title: 'Nourishing Communities, Fueling Tomorrow',
    text: 'Feeding Hope shares nutritious food and prepared meals with individuals and families.',
    button: {label: 'Donate groceries', href: GROCERY_DONATION_URL},
    image: {src: feedingHope, width: 915, height: 752, isLogo: true, alt: 'Feeding Hope Program logo: an open hand and a dove'},
  },
  {
    tone: 'blue',
    title: 'Because No One Should Walk Alone',
    text: 'Community Front Door walks side by side with you through your wholeness journey.',
    button: {label: 'Talk with us', href: '/#contact'},
    image: {src: pathways, width: 784, height: 992, isLogo: true, alt: 'Pathways 2 Promise logo: a figure at an open door with a path leading in'},
  },
  {
    tone: 'red',
    title: 'Promoting dignity, education, and advocacy',
    text: 'Access to social services, life-long learning, and a voice for all.',
    button: {label: 'See our programs', href: '/#programs'},
    image: {src: education, width: 4, height: 3, position: '60% 40%', alt: 'A woman speaking into a microphone in a seated audience'},
  },
];

export function Home() {
  return (
    <>
      <title>Living HOPE Services (DFW)</title>
      {/* The banner's headlines come and go, so the page keeps one that stays for screen readers. */}
      <h1 className="visually-hidden">Living HOPE Services</h1>

      <RollingBanner label="Living HOPE Services highlights" slides={slides} />

      <section className="mission">
        <div className="wrap mission-row">
          <img src={logoFull} width="1188" height="1219" alt="Living HOPE Services: Helping Other People Excel" />
          <div>
            <h2>Our Mission</h2>
            <p>
              Living HOPE Services exists to bridge the gap between hardship and possibilities by championing
              access to social services, life-long learning, and unwavering advocacy for all, especially those
              who experience social disadvantages.
            </p>
          </div>
        </div>
      </section>

      <section id="programs" className="programs wrap">
        <h2>Signature Programs</h2>
        <div className="program-row">
          <article>
            <h3>Feeding Hope Program</h3>
            <p className="tagline">Nourishing Communities, Fueling Tomorrow</p>
            <p>
              The Feeding Hope Program exists to reduce food insufficiency by providing nutritious food, prepared
              meals, and compassionate support to individuals and families throughout the Oak Cliff Community (Dallas, TX).
            </p>
            <div className="actions">
              <ButtonLink label="Become a client" href="/feeding-hope-signup" variant="primary" />
              <ButtonLink label="Donate groceries" href={GROCERY_DONATION_URL} className="button-pale" />
            </div>
          </article>
          <article>
            <h3>Community Front Door &amp; Neighborhood</h3>
            <p className="tagline">Because No One Should Walk Alone</p>
            <p>
              Addressing the mental and social well-being of our community by walking side-by-side with individuals
              through their wholeness journey. A Pathways 2 Promise program, Living HOPE Services has been chosen to
              provide this service in the Oak Cliff Community of Dallas, TX.
            </p>
            <div className="actions">
              <ButtonLink label="Talk with us" href="/#contact" className="button-blue" />
            </div>
          </article>
        </div>
      </section>

      <section className="events on-gold wrap">
        <h2>Events</h2>
        <EventList heading="h3" />
      </section>
    </>
  );
}
