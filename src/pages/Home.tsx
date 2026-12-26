import advocacy from '../assets/banner-advocacy.webp';
import dignity from '../assets/banner-dignity.webp';
import education from '../assets/banner-education.webp';
import hope from '../assets/banner-hope.webp';
import logoFull from '../assets/logo-full.webp';
import {ButtonLink} from '../ButtonLink';
import {EventList} from '../EventList';
import {GROCERY_DONATION_URL} from '../links';
import {RollingBanner, type Slide} from '../RollingBanner';

// The words build from one graphic to the next, so the order matters.
const slides: Slide[] = [
  {src: dignity, alt: 'Promoting Dignity. A woman rests her chin on her hand and looks ahead.'},
  {src: education, alt: 'Promoting Education and Dignity. A woman speaks into a microphone in a seated audience.'},
  {src: advocacy, alt: 'Promoting Advocacy, Education and Dignity. A man speaks through a megaphone among people holding signs.'},
  {src: hope, alt: 'Promoting Hope, Advocacy, Education and Dignity. Neighbors of several generations smile together outdoors.'},
];

export function Home() {
  return (
    <>
      <title>Living HOPE Services (DFW)</title>
      <RollingBanner label="What Living HOPE Services promotes" slides={slides} />

      <section className="welcome on-green wrap">
        <div>
          <h1>Helping Other People Excel (HOPE)</h1>
          <p>Food, education, support, and advocacy for our Oak Cliff neighbors.</p>
        </div>
        <ButtonLink label="Become a client" href="/feeding-hope-signup" className="button-yellow" />
      </section>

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
