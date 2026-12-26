import {lazy, Suspense, useEffect} from 'react';
import {Link, Route, Routes, useLocation} from 'react-router';
import logoMark from './assets/logo-mark.webp';
import privacy from './content/privacy.json';
import terms from './content/terms.json';
import {ContactSection} from './ContactSection';
import {GROCERY_DONATION_URL} from './links';
import {Events} from './pages/Events';
import {Home} from './pages/Home';
import {Legal, type Block} from './pages/Legal';

// Loaded only when opened: the form controls and the drawing library are heavy.
const FeedingHopeSignup = lazy(() => import('./pages/FeedingHopeSignup'));
const Records = lazy(() => import('./pages/Records'));
const NotFound = lazy(() => import('./pages/NotFound'));

function ScrollToRoute() {
  const {pathname, hash, key} = useLocation();
  useEffect(() => {
    const target = hash && document.getElementById(hash.slice(1));
    if (target) target.scrollIntoView();
    else window.scrollTo(0, 0);
  }, [pathname, hash, key]);
  return null;
}

export function App() {
  return (
    <>
      <ScrollToRoute />
      <a className="skip-link" href="#main">Skip to content</a>
      <header className="site-header">
        <div className="wrap site-header-row">
          <Link className="brand" to="/">
            <img src={logoMark} alt="" width="372" height="400" />
            <span className="brand-name">
              <span>Living</span> <span>HOPE</span> <span>Services</span>
            </span>
          </Link>
          <nav aria-label="Main">
            <Link to="/#programs">Programs</Link>
            <Link to="/events">Events</Link>
            <Link to="#contact">Contact</Link>
            <a href={GROCERY_DONATION_URL}>Donate</a>
            <Link className="staff-portal" to="/records">Staff Portal</Link>
          </nav>
        </div>
      </header>
      <main id="main" tabIndex={-1}>
        <Suspense>
          <Routes>
            <Route path="/" element={<Home />} />
            <Route path="/feeding-hope-signup" element={<FeedingHopeSignup />} />
            <Route path="/records" element={<Records />} />
            <Route path="/events" element={<Events />} />
            <Route path="/privacy" element={<Legal title="Privacy Statement" blocks={privacy as Block[]} />} />
            <Route path="/terms" element={<Legal title="Terms of Use" blocks={terms as Block[]} />} />
            <Route path="*" element={<NotFound />} />
          </Routes>
        </Suspense>
      </main>
      <footer className="site-footer on-green">
        <div className="wrap"><ContactSection /></div>
        <div className="wrap site-footer-row">
          <p>Copyright {new Date().getFullYear()} by Living Hope Services, Inc.</p>
          <nav aria-label="More">
            <Link to="/privacy">Privacy Statement</Link>
            <Link to="/terms">Terms of Use</Link>
            <Link to="/records">Sign in</Link>
          </nav>
        </div>
      </footer>
    </>
  );
}
