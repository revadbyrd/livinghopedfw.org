import {useEffect, useState} from 'react';
import logoFull from './assets/logo-full.webp';

export type Slide = {
  words: string[];
  /** 1824 pixels wide, and 912 for small screens. Both are 3 by 2, the shape they are shown in, so nobody is cropped. */
  photo: {src: string; small: string; alt: string};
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
        {slides.map(({words, photo}, i) => {
          const ahead = (i - at + count) % count;
          const state = i === at ? 'is-current' : i === last ? 'is-leaving' : '';
          return (
            <div
              key={photo.src}
              className={`slide ${state}`}
              role="group"
              aria-roledescription="slide"
              aria-label={`${i + 1} of ${count}`}
              aria-hidden={i !== at}
              style={{transform: `translateX(${ahead === count - 1 ? -100 : ahead * 100}%)`}}
            >
              <img
                className="slide-photo"
                src={photo.src}
                srcSet={`${photo.small} 912w, ${photo.src} 1824w`}
                sizes="(max-width: 52rem) 100vw, min(62vw, 57rem)"
                alt={photo.alt}
                width="1824"
                height="1216"
              />
              <img className="slide-logo" src={logoFull} alt="" width="1188" height="1219" />
              <div className="slide-words">
                <p>Promoting...</p>
                <ul>{words.map(word => <li key={word}>{word}</li>)}</ul>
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
