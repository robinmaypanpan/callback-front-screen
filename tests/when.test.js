const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), vm = require('vm');
const w = {}; vm.runInNewContext(fs.readFileSync(__dirname + '/../screen/when.js', 'utf8').replace('.pragma library', ''), w);
const at = (h, m) => new Date(2026, 11, 22, h, m);
test('time', () => {
    assert.equal(w.time(at(9, 5), true, ''), '9:05');
    assert.equal(w.time(at(9, 5), true, 'show'), '09:05');
    assert.equal(w.time(at(9, 5), false, ''), '09:05');
    assert.equal(w.time(at(9, 5), false, 'hide'), '9:05');
    assert.equal(w.time(at(0, 0), true, 'hide'), '12:00');
    assert.equal(w.time(at(0, 0), false, 'hide'), '0:00');
    assert.equal(w.time(at(21, 40), true, 'show'), '09:40');
});
test('12 or 24 hours', () => {
    assert.equal(w.twelve('phone', '12'), true);
    assert.equal(w.twelve('', '24'), false);
    assert.equal(w.twelve('24', '12'), false);
    assert.equal(w.twelve('12', '24'), true);
});
test('AM and PM', () => {
    assert.equal(w.ampm(at(12, 0), true), 'PM'); assert.equal(w.ampm(at(0, 0), true), 'AM'); assert.equal(w.ampm(at(12, 0), false), '');
});
test('date', () => {
    assert.equal(w.day(at(1, 1), 'day'), 'TUE 22 DEC'); assert.equal(w.day(at(1, 1), 'month'), 'TUE DEC 22');
    assert.equal(w.day(new Date(2026, 0, 3), 'month'), 'SAT JAN 03');
});
