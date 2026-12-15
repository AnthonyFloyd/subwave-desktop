// Run with Node and @resvg/resvg-js 2.6.2 after editing assets/subwave.svg.
// Normal builds use the exported files and need no SVG renderer.
const { Resvg } = require('@resvg/resvg-js');
const fs = require('node:fs');
const path = require('node:path');

const assets = path.join(__dirname, '..', 'assets');
const artwork = fs.readFileSync(path.join(assets, 'subwave.svg'), 'utf8');
// Remove the shadow and give the waveform more weight at taskbar sizes.
const small = artwork
  .replace(/<use href="#signal" y="5".*\/>/, '')
  .replace('stroke-width="23"', 'stroke-width="26"')
  .replace('stroke="url(#cream)"', 'stroke="#fffaf0"');
function render(width) {
  return new Resvg(width <= 32 ? small : artwork, {
    fitTo: { mode: 'width', value: width },
  }).render().asPng();
}

fs.writeFileSync(path.join(assets, 'subwave.png'), render(1024));

// ICONDIR and one ICONDIRENTRY per PNG. Zero encodes a 256-pixel edge.
const sizes = [16, 20, 24, 32, 40, 48, 64, 96, 128, 256];
const directory = Buffer.alloc(6 + 16 * sizes.length);
directory.writeUInt16LE(1, 2);
directory.writeUInt16LE(sizes.length, 4);
let offset = directory.length;
const images = sizes.map((size, i) => {
  const png = render(size);
  const entry = 6 + 16 * i;
  directory[entry] = directory[entry + 1] = size === 256 ? 0 : size;
  directory.writeUInt16LE(1, entry + 4);
  directory.writeUInt16LE(32, entry + 6);
  directory.writeUInt32LE(png.length, entry + 8);
  directory.writeUInt32LE(offset, entry + 12);
  offset += png.length;
  return png;
});
fs.writeFileSync(path.join(assets, 'subwave.ico'), Buffer.concat([directory, ...images]));
