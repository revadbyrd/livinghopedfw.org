import advocacy from '../assets/advocacy.webp';
import dignity from '../assets/dignity.webp';
import education from '../assets/education.webp';
import feedingHope from '../assets/feeding-hope.webp';
import hope from '../assets/hope.webp';
import logoFull from '../assets/logo-full.webp';
import pathways from '../assets/pathways-2-promise.webp';
import {ButtonLink} from '../ButtonLink';
import {GROCERY_DONATION_URL} from '../links';

const promoting = [
  {word: 'Dignity', image: dignity, alt: 'A woman looking into the distance, her chin resting on her hand'},
  {word: 'Education', image: education, alt: 'A woman speaking into a microphone in a seated audience'},
  {word: 'Advocacy', image: advocacy, alt: 'A man speaking through a megaphone at a rally'},
];

export function Home() {
  return (
    <>
      <title>Living HOPE Services (DFW)</title>

      <section className="hero">
        <div className="hero-text">
          <h1>Helping Other People Excel</h1>
          <p>Food, support, and advocacy for our neighbors in West Oak Cliff, Dallas.</p>
          <div className="actions">
            <ButtonLink label="Become a client" href="/feeding-hope-signup" className="button-gold" />
            <ButtonLink label="Donate groceries" href={GROCERY_DONATION_URL} className="button-on-green" />
          </div>
        </div>
        <img className="hero-photo" src={hope} width="492" height="500" alt="Neighbors of several generations smiling together outdoors" />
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

        <article className="program">
          <div className="program-text">
            <h3>Feeding Hope Program</h3>
            <p className="tagline">Nourishing Communities, Fueling Tomorrow</p>
            <p>
              The Feeding Hope Program exists to reduce food insufficiency by providing nutritious food, prepared
              meals, and compassionate support to individuals and families throughout West Oak Cliff (Dallas, TX).
            </p>
            <div className="actions">
              <ButtonLink label="Become a client" href="/feeding-hope-signup" variant="primary" />
              <ButtonLink label="Donate groceries" href={GROCERY_DONATION_URL} />
            </div>
          </div>
          <img src={feedingHope} width="915" height="752" alt="Feeding Hope Program logo: an open hand and a dove" />
        </article>

        <article className="program program-flipped">
          <div className="program-text">
            <h3>Community Front Door &amp; Neighborhood</h3>
            <p className="tagline">Because No One Should Walk Alone</p>
            <p>
              Addressing the mental and social well-being of our community by walking side-by-side with individuals
              through their wholeness journey. A Pathways 2 Promise program, Living HOPE Services has been chosen to
              provide this service in the West Oak Cliff area of Dallas, TX.
            </p>
          </div>
          <img src={pathways} width="784" height="992" alt="Pathways 2 Promise logo: a figure at an open door with a path leading in" />
        </article>
      </section>

      <section className="promoting">
        <div className="wrap">
          <h2>Promoting dignity, education, and advocacy</h2>
          <ul>
            {promoting.map(({word, image, alt}) => (
              <li key={word}>
                <img src={image} width="4" height="3" alt={alt} loading="lazy" />
                <p>{word}</p>
              </li>
            ))}
          </ul>
        </div>
      </section>
    </>
  );
}
