import {defineTheme} from '@astryxdesign/core/theme';
import {neutralTheme} from '@astryxdesign/theme-neutral';

// Astryx controls in the logo's colors. The green is a step darker than the
// logo's #009054 so that white text on it stays readable.
export const livingHopeTheme = defineTheme({
  name: 'living-hope',
  extends: neutralTheme,
  typography: {
    body: {family: 'Segoe UI', fallbacks: 'Selawik, system-ui, sans-serif'},
    heading: {family: 'Londrina Solid', fallbacks: 'Segoe UI, Selawik, sans-serif'},
  },
  tokens: {
    '--color-accent': ['#00713f', '#00713f'],
    '--color-on-accent': ['#ffffff', '#ffffff'],
    '--color-warning': ['#d6b246', '#d6b246'],
    '--color-warning-muted': ['#f3e8c8', '#f3e8c8'],
  },
});

export const colorModes = ['light'];
