const test = require('node:test'), assert = require('node:assert'), fs = require('fs'), vm = require('vm');
const r = {}; vm.runInNewContext(fs.readFileSync(__dirname + '/../screen/rooms.js', 'utf8').replace('.pragma library', ''), r);

test('every hour has a room, and they change through the day', () => {
    const names = [...Array(24).keys()].map(h => r.room(h).name);
    assert.deepStrictEqual([5, 6, 11, 12, 17, 18, 21, 22, 0].map(h => names[h]),
        ['Cave', 'Meadow', 'Meadow', 'Pocket', 'Pocket', 'Tavern', 'Tavern', 'Cave', 'Cave']);
});
