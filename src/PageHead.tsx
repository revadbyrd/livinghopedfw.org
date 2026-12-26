import type {ReactNode} from 'react';

/** The colored band that opens every page but the home page. */
export function PageHead({title, tone = 'green', children}: {title: string; tone?: 'green' | 'gold'; children?: ReactNode}) {
  return (
    <header className={`page-head wrap on-${tone}`}>
      <h1>{title}</h1>
      {children}
    </header>
  );
}
