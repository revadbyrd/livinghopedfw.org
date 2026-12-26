import {useEffect, useState} from 'react';
import {ButtonLink} from './ButtonLink';

export type Slide = {
  tone: 'green' | 'gold' | 'blue' | 'red';
  title: string;
  text: string;
  button: {label: string; href: string};
  image: {src: string; alt: string; width: number; height: number; isLogo?: boolean; position?: string};
};

const SECONDS_PER_SLIDE = 6;

function Icon({path}: {path: string}) {
  return (
    <svg width="20" height="20" viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      <path d={path} />
    </svg>
  );
}

/**
 * Slides that change by themselves. They wait while the mouse or keyboard focus is
 * on the banner, and start paused for visitors whose device asks for less motion.
 */
export function RollingBanner({label, slides}: {label: string; slides: Slide[]}) {
  const [{at, last}, setPosition] = useState({at: 0, last: -1});
  const [playing, setPlaying] = useState(() => !window.matchMedia('(prefers-reduced-motion: reduce)').matches);
  const [hovered, setHovered] = useState(false);
  const [focused, setFocused] = useState(false);
  const running = playing && !hovered && !focused;
  const count = slides.length;

  const move = (step: number) => setPosition(p => ({at: (p.at + step + count) % count, last: p.at}));

  useEffect(() => {
    if (!running) return;
    const timer = setTimeout(() => move(1), SECONDS_PER_SLIDE * 1000);
    return () => clearTimeout(timer);
  }, [running, at]);

  return (
    <section
      className="banner"
      aria-roledescription="carousel"
      aria-label={label}
      // Touch and mouse clicks also leave hover or focus behind, and those must not stop the banner.
      onPointerEnter={e => e.pointerType === 'mouse' && setHovered(true)}
      onPointerLeave={() => setHovered(false)}
      onFocus={e => setFocused(e.target.matches(':focus-visible'))}
      onBlur={() => setFocused(false)}
    >
      <div className="banner-stage" aria-live={playing ? 'off' : 'polite'}>
        {slides.map(({tone, title, text, button, image}, i) => {
          const ahead = (i - at + count) % count;
          const state = i === at ? 'is-current' : i === last ? 'is-leaving' : '';
          return (
            <div
              key={title}
              className={`slide on-${tone} ${state}`}
              role="group"
              aria-roledescription="slide"
              aria-label={`${i + 1} of ${count}`}
              aria-hidden={i !== at}
              style={{transform: `translateX(${ahead === count - 1 ? -100 : ahead * 100}%)`}}
            >
              <div className="slide-text">
                <h2>{title}</h2>
                <p>{text}</p>
                <ButtonLink label={button.label} href={button.href} className="slide-button" />
              </div>
              <div className={image.isLogo ? 'slide-picture is-logo' : 'slide-picture'}>
                <img src={image.src} alt={image.alt} width={image.width} height={image.height} style={{objectPosition: image.position}} />
              </div>
            </div>
          );
        })}
      </div>
      <div className="banner-controls wrap">
        <button type="button" aria-label="Previous slide" onClick={() => move(-1)}><Icon path="M12.5 4 6.5 10l6 6" /></button>
        <button type="button" aria-label={playing ? 'Pause the banner' : 'Play the banner'} onClick={() => setPlaying(!playing)}>
          <Icon path={playing ? 'M7 4v12M13 4v12' : 'M7 4l8 6-8 6z'} />
        </button>
        <button type="button" aria-label="Next slide" onClick={() => move(1)}><Icon path="M7.5 4l6 6-6 6" /></button>
        <span>{at + 1} of {count}</span>
      </div>
    </section>
  );
}
