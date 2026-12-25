.pragma library
.import "sketch.js" as K
// The stripes printed beside the screen carry on onto it, with red digits
// between them. ROWS are the heights of the printed ones; the key "edges_shift"
// moves them all, to line them up on a phone. Dimmed blue shows as green on the
// panel, so a stripe is either full or very dark.

function pace(view) { return view === "clock" || view === "message" ? null : view === "alarm" ? [250, 0] : [120, 0]; }

var ROWS = [[23, 30], [37, 44], [52, 60], [67, 75], [81, 89]], RED = "#ff3048", GHOST = "#2a0810", PINK = "#ff8090", GOLD = "#ffd400";
function wedge(c, x, w, y0, y1, up) { var a = up ? y1 : y0, b = up ? y0 : y1; K.poly(c, [[x - w / 2, a], [x + w / 2, a], [x + w * 0.12, b], [x - w * 0.12, b]], c.fillStyle); }
// f(depth, row): how bright, depth 0 at the edge.
function stripes(c, s, f, deep) {
    var cols = deep === 1 ? [0, 10] : [0, 1, 9, 10];
    for (var i = 0; i < cols.length; ++i)
        for (var k = 0; k < 5; ++k) {
            var n = cols[i], x = n * 12.8, a = ROWS[k][0] + s.edge, b = ROWS[k][1] + s.edge, m = (a + b) / 2;
            c.globalAlpha = f(Math.min(n, 10 - n), k); c.fillStyle = K.stripe(s, k);
            if (n % 2 === 0) { if (k === 0) wedge(c, x, 17, a, b, true); if (k === 1) wedge(c, x, 8, m + 1, b + 1, true); if (k === 3) wedge(c, x, 8, a, m, false); if (k === 4) wedge(c, x, 18, a, b, false); }
            else { if (k === 0) wedge(c, x, 8, a - 1, m - 1, false); if (k === 1) wedge(c, x, 18, a, b - 1, false); if (k === 2) { K.box(c, x - 9, a, 18, b - a, 4); c.fill(); } if (k === 3) wedge(c, x, 18, a, b, true); if (k === 4) wedge(c, x, 9, m + 1, b, true); }
        }
    c.globalAlpha = 1;
}
function cells(c, s, part) { for (var i = 0; i < 10; ++i) K.rect(c, 5 + i * 12, 126, 10, 6, i < part * 10 ? K.stripe(s, i >> 1) : "#222222"); }

function back(c, s) { K.rect(c, 0, 0, 128, 160, "#000000"); }

function front(c, s) {
    var W = "#ffffff", i;
    if (s.view === "message") {
        stripes(c, s, function() { return 1; }, 1);
        K.seg(c, s.time, 64, 10, 13, 26, 3, RED, GHOST); K.right(c, s.ampm, 64 + K.segWidth(s.time, 13, 3) / 2, 40, PINK);
        var n = s.more ? " +" + s.more : "", who = K.clip(s.who, 104 - K.measure(n)) + n;
        if (K.measure(who) * 2 <= 104) K.mid(c, who, 64, 60, GOLD, 2); else K.mid(c, who, 64, 64, GOLD);
        K.rect(c, 5, 91, 118, 1, GOLD); K.lines(c, s.message, 6, 96, W, 118, 6);
    } else if (s.view === "call") {
        var name = s.plain.toUpperCase(), near = K.fit(name, 82, 72, [[4, 5], [3, 4], [2, 3]]), far = near || K.fit(name, 106, 72, [[4, 5], [3, 4], [2, 3]]), step = s.tick >> 1;
        stripes(c, s, function(d, k) { return (k + step) % 5 < 2 ? 1 : 0.25; }, !near && far ? 1 : 2);
        K.mid(c, "INCOMING CALL", 64, 6, PINK); K.name(c, name, 64, 52, near || !far ? 82 : 106, 72, W, 0.5, [[4, 5], [3, 4], [2, 3]]); K.mid(c, s.number, 64, 104, GOLD);
        for (i = 0; i < 10; ++i) { var q = Math.min(i, 9 - i); K.rect(c, 5 + i * 12, 126, 10, 6, (q + 9 - step % 5) % 5 === 0 ? K.stripe(s, q) : "#222222"); }
    } else if (s.view === "alarm") {
        stripes(c, s, function(d, k) { return s.beat === (d === 0) ? 1 : 0.2; });
        K.seg(c, s.time, 64, 34, 13, 36, 3, RED, GHOST); K.mid(c, s.ampm, 64, 80, PINK); K.name(c, s.alarm, 64, 116, 120, 32, s.beat ? W : GOLD, 0.5, [[2, 3], [2, 2]]);
    } else if (s.view === "music") {
        stripes(c, s, function(d, k) { return K.level(s, d + k * 0.2) * 5 >= 4.6 - k ? 1 : 0.16; });
        K.mid(c, s.time, 64, 5, PINK); K.name(c, K.plain(s.song), 64, 52, 82, 64, W, 0.5, [[2, 2]]); K.mid(c, K.clip(s.artist, 120), 64, 102, GOLD);
        if (s.length) cells(c, s, s.done); K.ends(c, s, 144, W);
    } else {
        var on = s.view === "power";
        stripes(c, s, function(d, k) { return on ? 4 - k < s.fill / 20 ? 1 : 0.16 : 1; });
        K.seg(c, on ? s.battery + "%" : s.time, 64, 34, 13, 36, 3, RED, GHOST);
        if (!on) K.right(c, s.ampm, 64 + K.segWidth(s.time, 13, 3) / 2, 75, PINK);
        K.mid(c, on ? K.power(s) : s.date, 64, 104, W); cells(c, s, (on ? s.fill : s.battery) / 100);
        if (on) { K.px(c, s.time, 5, 144, W); K.right(c, s.ampm, 123, 144, W); } else { K.bars(c, s, 5, 143, W, "#444444"); K.mark(c, s, 28, 143, W); K.right(c, s.battery + "%", 123, 144, W); }
    }
}
