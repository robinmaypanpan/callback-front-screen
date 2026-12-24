const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), vm = require('vm');
const load = f => { const o = {}; vm.runInNewContext(fs.readFileSync(__dirname + '/../screen/' + f, 'utf8').replace('.pragma library', ''), o); return o; };
const d = load('dots.js'), c = load('covers.js');

test('accents and curly punctuation become plain', () => {
    assert.equal(d.plain('Beyoncé – “Déjà Vu”…'), 'Beyonce - "Deja Vu"...');
    assert.equal(d.plain('Mötley Crüe, Sigur Rós, Straße'), 'Motley Crue, Sigur Ros, Strasse');
    assert.equal(d.plain('Hi \u{1F600}'), 'Hi ?');
});
test('covers', () => {
    const px = v => { const a = new Uint8ClampedArray(4 * 16); for (let i = 0; i < 64; i += 4) { a[i] = v[0]; a[i + 1] = v[1]; a[i + 2] = v[2]; } return a; };
    let a = px([200, 120, 40]); c.recolor(a, 4, 'full', false); assert.deepEqual([...a.slice(0, 4)], [200, 120, 40, 255]);
    a = px([200, 120, 40]); c.recolor(a, 4, 'full', true); assert.ok(a[0] < 200 && a[1] < 120 && a[2] < 40);
    a = px([90, 130, 210]); c.recolor(a, 4, 'c64', false);
    for (let i = 0; i < 64; i += 4) assert.ok(c.C64.some(k => k[0] === a[i] && k[1] === a[i + 1] && k[2] === a[i + 2]));
    a = px([128, 128, 128]); c.recolor(a, 4, 'two', true, [[0, 0, 0], [255, 255, 255]]);
    const lit = a.filter((v, i) => i % 4 === 0 && v === 255).length; assert.ok(lit > 4 && lit < 14);
});
test('shrinking keeps the middle square', () => {
    const w = 40, h = 20, from = new Uint8ClampedArray(4 * w * h), to = new Uint8ClampedArray(4 * 100);
    for (let y = 0; y < h; ++y) for (let x = 0; x < w; ++x) from[4 * (y * w + x)] = x < 10 || x >= 30 ? 255 : 100;
    c.shrink(from, w, h, to, 10);
    for (let i = 0; i < 400; i += 4) assert.equal(to[i], 100);
});
test('covers keep aqua and gray from turning green or yellow on the panel', () => {
    const sent = (...rgb) => { const a = [...rgb, 255]; c.recolor(a, 1, 'full', true, []); return a; };
    const aqua = sent(60, 190, 190), gray = sent(174, 174, 174);
    assert.ok(aqua[2] > aqua[1] * 0.8);
    assert.ok(Math.abs(gray[2] - gray[1]) < 12);
});
