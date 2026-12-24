// Folds dist-preview/ into one HTML file, so the site can be shared as a preview.
import {readFileSync, writeFileSync} from 'node:fs';

const read = path => readFileSync(`dist-preview${path}`, 'utf8');
let html = read('/index.html');
let script = '';
html = html
  .replace(/<link rel="stylesheet"[^>]*href="([^"]+)"[^>]*>/g, (_, href) => `<style>${read(href)}</style>`)
  .replace(/<script type="module"[^>]*src="([^"]+)"[^>]*><\/script>/g, (_, src) => {
    script += read(src).replaceAll('</script', '<\\/script');
    return '';
  })
  .replace('</body>', () => `<script type="module">${script}</script></body>`);
writeFileSync('dist-preview/index.html', html);
