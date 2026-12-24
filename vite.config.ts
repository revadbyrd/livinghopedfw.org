import react from '@vitejs/plugin-react';
import {defineConfig} from 'vite';

// `--mode artifact` builds the one-file preview: images and fonts go inline.
export default defineConfig(({mode}) => ({
  plugins: [react()],
  build:
    mode === 'artifact'
      ? {outDir: 'dist-preview', assetsInlineLimit: 10_000_000, copyPublicDir: false, rolldownOptions: {output: {codeSplitting: false}}}
      : {},
}));
