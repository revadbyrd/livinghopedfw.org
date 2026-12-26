import type {ComponentProps} from 'react';
import {Link} from 'react-router';
import {Button} from '@astryxdesign/core/Button';

function RouterLink({href = '', ...rest}: ComponentProps<'a'>) {
  return /^https?:/.test(href) ? <a href={href} {...rest} /> : <Link to={href} {...rest} />;
}

/** An Astryx button that goes to a page of this site or to another site. */
export function ButtonLink({className = '', ...props}: {
  label: string;
  href: string;
  variant?: 'primary' | 'secondary';
  className?: string;
}) {
  return <Button as={RouterLink} size="lg" className={`cta ${className}`} {...props} />;
}
