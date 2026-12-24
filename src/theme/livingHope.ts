import {defineTheme} from '@astryxdesign/core/theme';
import {neutralTheme} from '@astryxdesign/theme-neutral';

// Astryx controls in the logo's colors. The green is a step darker than the
// logo's #009054 so that white text on it stays readable.
export const livingHopeTheme = defineTheme({
  name: 'living-hope',
  extends: neutralTheme,
  typography: {
    body: {family: 'Figtree Variable', fallbacks: 'system-ui, sans-serif'},
    heading: {family: 'Faustina Variable', fallbacks: 'Georgia, serif'},
  },
  tokens: {
    '--color-accent': ['#00713f', '#00713f'],
    '--color-on-accent': ['#ffffff', '#ffffff'],
  },
});

export const colorModes = ['light'];
