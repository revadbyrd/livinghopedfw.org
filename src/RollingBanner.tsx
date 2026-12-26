import {useEffect, useState} from 'react';

/**
 * One finished graphic, with its logo and words in the picture, in two shapes: wide (2340 by 1000,
 * and a half-size copy) and square (1080 by 1080) for phones. The alt text repeats the words.
 */
export type Slide = {wide: string; wideSmall: string; square: string; alt: string};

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
        {slides.map(({wide, wideSmall, square, alt}, i) => {
          const ahead = (i - at + count) % count;
          const state = i === at ? 'is-current' : i === last ? 'is-leaving' : '';
          return (
            <div
              key={wide}
              className={`slide ${state}`}
              role="group"
              aria-roledescription="slide"
              aria-label={`${i + 1} of ${count}`}
              aria-hidden={i !== at}
              style={{transform: `translateX(${ahead === count - 1 ? -100 : ahead * 100}%)`}}
            >
              <picture>
                <source media="(max-width: 40rem)" srcSet={square} width="1080" height="1080" />
                <img src={wide} srcSet={`${wideSmall} 1170w, ${wide} 2340w`} sizes="min(100vw, 90rem)" alt={alt} width="2340" height="1000" />
              </picture>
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
