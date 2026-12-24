import {StrictMode} from 'react';
import {createRoot} from 'react-dom/client';
import {BrowserRouter, MemoryRouter} from 'react-router';
import {Theme} from '@astryxdesign/core/theme';
import {livingHopeTheme} from './theme/living-hope.js';
import './styles.css';
import {App} from './App';

// The one-file preview has no server addresses, so it keeps its route in memory.
const Router = import.meta.env.MODE === 'artifact' ? MemoryRouter : BrowserRouter;

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <Theme theme={livingHopeTheme} mode="light">
      <Router>
        <App />
      </Router>
    </Theme>
  </StrictMode>,
);
