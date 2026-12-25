.pragma library
.import "sketch.js" as K
// The Earth from orbit. The sun and the moon stand where the time of day puts
// them; a full charge lifts the sun, or fills the moon.

function pace(view) { return view === "call" || view === "alarm" ? [100, 0] : null; }

function mix(a, b, t) { t = Math.max(0, Math.min(1, t)); var o = []; for (var i = 0; i < 3; ++i) o.push(Math.round(a[i] + (b[i] - a[i]) * t)); return "rgb(" + o.join(",") + ")"; }
function limit(v, a, b) { return Math.max(a, Math.min(b, v)); }

// Where everything is.
function place(s) {
    var h = s.view === "alarm" ? 7 : s.hour, alt = Math.sin((h - 6) / 12 * Math.PI), big = s.view === "call" || s.view === "alarm";
    var o = { h: h, alt: alt, day: limit((alt + 0.05) * 2.2, 0, 1), night: limit(-alt * 3, 0, 1), low: Math.max(0, 1 - Math.abs(alt) * 2.4),
              hy: s.view === "message" ? 147 : 138, sun: alt > -0.13, big: big, size: big ? 1.6 : 1, r: big ? 22 : s.view === "message" ? 9 : s.view === "power" ? 19 : 16 };
    var p = ((h - 6) / 12 % 1 + 1) % 1, top = s.view === "message" ? 120 : big ? 100 : 112;
    o.x = big ? 64 : 10 + 108 * (o.sun ? limit((h - 6) / 12, -0.05, 1.05) : p);
    o.y = o.hy - (big ? Math.max(0.1, Math.abs(alt) * 0.26) : Math.max(-0.12, o.sun ? alt : Math.sin(p * Math.PI))) * top + 4;
    if (s.view === "message") o.y = o.hy - Math.max(-0.2, Math.abs(alt)) * 17;
    if (s.view === "clock" && !o.sun) { o.x = 6 + p * 116; o.y = o.hy - Math.pow(Math.sin(p * Math.PI), 0.4) * 106; }
    if (s.view === "music") { o.x = 12 + s.done * 104; o.y = o.hy - Math.sin(s.done * Math.PI) * 112; }
    if (s.view === "power") { o.x = 64; o.y = o.sun ? o.hy - s.battery / 100 * 118 : 36; }
    return o;
}

// The Earth, dot by dot, once by day and once by night: [y, x, length, color].
var _earth = {};
function hash(x, y) { var v = Math.sin(x * 127.1 + y * 311.7) * 43758.5453; return v - Math.floor(v); }
function noise(x, y) {
    var i = Math.floor(x), j = Math.floor(y), f = x - i, k = y - j, u = f * f * (3 - 2 * f), v = k * k * (3 - 2 * k);
    return (hash(i, j) * (1 - u) + hash(i + 1, j) * u) * (1 - v) + (hash(i, j + 1) * (1 - u) + hash(i + 1, j + 1) * u) * v;
}
function clouds(x, y) { return noise(x, y) * 0.55 + noise(x * 2.1 + 5, y * 2.1 + 9) * 0.28 + noise(x * 4.3 + 2, y * 4.3 + 7) * 0.17; }
var R = 170;
function rim(hy, x) { return hy + R - Math.sqrt(R * R - (x - 64) * (x - 64)); }
function earth(hy) {
    if (_earth[hy]) return _earth[hy];
    var runs = [[], []];
    for (var y = hy; y < 160; ++y) {
        var last = [null, null];
        for (var x = 0; x < 128; ++x) {
            var q = y - rim(hy, x);
            if (q < 0) { last = [null, null]; continue; }
            var v = Math.sqrt(q + 1) * 1.25, u = (x - 64) / (13 + q * 0.55);
            var land = clouds(u * 1.05 + 21.3, v * 0.8 + 3.1), cloud = clouds(u * 1.5 + 60.2 + v * 0.35, v * 1.9 + 30.4);
            var day = cloud > 0.63 ? "#ffffff" : cloud > 0.585 ? "#c4dcf2" : land > 0.66 ? "#c8b070" : land > 0.6 ? "#5c9a3c" : land > 0.53 ? "#2f7d3a" : land > 0.495 ? "#38b4d8"
                    : q < 3 ? "#3f9be8" : q < 8 ? "#1f72cf" : "#1558ae";
            var night = land <= 0.53 ? "#020716" : cloud < 0.6 && hash(x * 1.3, y * 2.7) > 0.72 ? hash(x, y) > 0.6 ? "#fff0b0" : "#ffb838" : "#0a1220";
            for (var n = 0; n < 2; ++n) {
                var c = n ? night : day;
                if (last[n] && last[n][3] === c) ++last[n][2]; else runs[n].push(last[n] = [y, x, 1, c]);
            }
        }
    }
    return _earth[hy] = runs;
}
function lay(c, runs) { for (var i = 0; i < runs.length; ++i) { var r = runs[i]; c.fillStyle = r[3]; c.fillRect(r[1], r[0], r[2], 1); } }

// The moon, dot by dot, with its dark seas where they are.
var SEAS = [[-0.3, -0.42, 0.27, 0.22], [0.2, -0.36, 0.17, 0.15], [0.36, -0.08, 0.22, 0.17], [0.7, -0.28, 0.09, 0.12], [-0.62, -0.08, 0.2, 0.36], [-0.18, 0.34, 0.24, 0.15], [-0.52, 0.4, 0.12, 0.12], [0.6, 0.12, 0.12, 0.16], [0.4, 0.24, 0.09, 0.09]];
var TONES = ["#fffef4", "#eeece0", "#d3d3d0", "#a9adb8", "#7c8496", "#545c74"];
function square(v) { return v * v; }
function moon(c, mx, my, r, full) {
    K.blob(c, mx, my, r * 1.9, "150,185,255", 0.5);
    var n = Math.ceil(r) * 2 + 2, x0 = Math.round(mx - n / 2), y0 = Math.round(my - n / 2);
    for (var j = 0; j < n; ++j)
        for (var i = 0; i < n; ++i) {
            var x = (i + 0.5 - n / 2) / r, y = (j + 0.5 - n / 2) / r, d = Math.sqrt(x * x + y * y), a = Math.min(1, (1 - d) * r + 0.5);
            if (a <= 0) continue;
            var light = -0.42 * x - 0.42 * y + 0.8 * Math.sqrt(Math.max(0, 1 - d * d)), t = light > 0.84 ? 0 : light > 0.6 ? 1 : light > 0.34 ? 2 : light > 0.12 ? 3 : 4;
            for (var k = 0; k < SEAS.length; ++k) if (square((x - SEAS[k][0]) / SEAS[k][2]) + square((y - SEAS[k][1]) / SEAS[k][3]) < 1) { t += t < 2 ? 2 : 1; break; }
            if (square(x + 0.05) + square(y - 0.72) < 0.01 || square(x + 0.36) + square(y + 0.02) < 0.005) t = 0;
            c.globalAlpha = a; c.fillStyle = (j + 0.5) / n < 1 - full ? "#141a34" : TONES[Math.min(5, t)]; c.fillRect(x0 + i, y0 + j, 1, 1);
        }
    c.globalAlpha = 1;
}
function rays(c, o, turn, size) {
    var warm = o.low > 0.3, n = o.big ? 16 : 12;
    for (var i = 0; i < n; ++i) {
        var a = i * K.TAU / n + turn, l = (i % 2 ? 26 : warm ? 54 : 38) * size, g = c.createLinearGradient(o.x, o.y, o.x + Math.cos(a) * l, o.y + Math.sin(a) * l);
        g.addColorStop(0, "rgba(255,215,120,.9)"); g.addColorStop(1, "rgba(255,170,40,0)");
        K.poly(c, [[o.x, o.y], [o.x + Math.cos(a - 0.06) * l, o.y + Math.sin(a - 0.06) * l], [o.x + Math.cos(a + 0.06) * l, o.y + Math.sin(a + 0.06) * l]], g);
    }
}

function back(c, s) {
    var o = place(s), r = K.random(7), i, hy = o.hy;
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, hy + 6, [mix([0, 0, 0], [6, 40, 150], o.day), mix([0, 0, 6], [20, 110, 235], o.day), mix([0, 4, 24], [150, 225, 255], o.day)]));
    if (o.day < 1 && s.view !== "message") {
        c.save(); c.globalAlpha = 1 - o.day; c.translate(58, s.view === "clock" || s.view === "power" ? 34 + 84 * o.night : 34); c.rotate(-0.28);
        K.blob(c, 0, 0, 50, "120,60,220", 0.75, 1.5, 0.55); K.blob(c, 34, -3, 34, "0,190,150", 0.6, 1.3, 0.5); K.blob(c, -8, 2, 36, "60,130,255", 0.75, 1.4, 0.42); K.blob(c, 0, 0, 14, "255,240,215", 1 - 0.75 * o.night, 1.4, 0.7);
        c.restore();
    }
    c.globalAlpha = 1 - o.day * 0.95;
    for (i = 0; i < 80; ++i) { var star = ["#ffffff", "#99ccff", "#ffbbdd", "#777788"][Math.floor(r() * 4)], x = Math.floor(r() * 128); K.rect(c, x, Math.floor(r() * 132), 1, 1, star); }
    c.globalAlpha = 1;
    if (o.low > 0) K.blob(c, o.h < 12 ? 14 : 114, hy, 90, "255,110,20", 0.7 * o.low, 1.3, 0.5);
    if (o.sun) {
        var warm = o.low > 0.3;
        K.blob(c, o.x, o.y, (warm ? 52 : 40) * o.size, warm ? "255,130,20" : "255,240,170", 0.85);
        if (!o.big) rays(c, o, 0.13, 1);
        K.blob(c, o.x, o.y, 17 * o.size, "255,252,230", 1); K.blob(c, o.x, o.y, 11, "255,255,250", 1);
    } else moon(c, o.x, o.y, o.r, s.view === "power" ? s.battery / 100 : 1);
    var both = earth(hy);
    lay(c, both[1]); c.globalAlpha = o.day; lay(c, both[0]); c.globalAlpha = 1;
    K.ring(c, 64, hy + R - 0.5, R, "rgba(60,150,255,.4)", 5); K.ring(c, 64, hy + R - 0.5, R, "rgba(130,205,255,.8)", 2.4); K.ring(c, 64, hy + R - 0.5, R, "#f0ffff", 1.2);
    if (s.view === "message") K.rect(c, 0, 36, 128, 84, "rgba(0,8,40," + (0.5 + o.day * 0.15) + ")");
}

var STEEL = ["#ffffff", [0.46, "#b4c0d2"], [0.5, "#5d6980"], [0.54, "#ffffff"], [1, "#a8b8d0"]];
function steel(c, text, y) { var long = text.length > 4; K.numerals(c, text, 64, y, long ? 21 : 25, 34, long ? 6 : 7, K.lin(c, y, y + 34, STEEL), "#000820"); }
function pill(c, text, y) { K.box(c, 63 - K.measure(text) / 2 - 7, y, K.measure(text) + 15, 13, 6); c.fillStyle = "rgba(0,8,40,.45)"; c.fill(); K.mid(c, text, 64, y + 3, "#ffffff"); }

function front(c, s) {
    var o = place(s), W = "#ffffff", i, q;
    if (o.big) {
        // What moves stays above the horizon.
        c.save(); c.beginPath(); c.moveTo(0, 0); c.lineTo(128, 0); for (i = 128; i >= 0; i -= 4) c.lineTo(i, rim(o.hy, i)); c.closePath(); c.clip();
        if (o.sun) { rays(c, o, s.tick / 30, 1.6 + 0.15 * Math.sin(s.tick / 3)); K.blob(c, o.x, o.y, 26, "255,252,230", 1); }
        else {
            for (i = 0; i < 3; ++i) { q = (s.tick / 22 + i / 3) % 1; K.ring(c, o.x, o.y, o.r + q * 52, "rgba(170,205,255," + 0.9 * (1 - q) + ")", 2); }
            for (i = 0; i < 3; ++i) { q = (s.tick * 5 + i * 60) % 190; var x = 140 - q, y = 6 + i * 13 + q * 0.32; c.strokeStyle = W; c.lineWidth = 1; K.path(c, [[x, y], [x + 13, y - 4]]); c.stroke(); }
        }
        c.restore();
    }
    if (s.view === "message") {
        K.little(c, s.time, 5, 6, K.lin(c, 6, 28, STEEL), "#000000", 5); K.right(c, s.ampm, 124, 18, W);
        K.sender(c, s, 5, 42, 118, o.sun ? "#ffc850" : "#a8ccff"); K.lines(c, s.message, 5, 64, W, 118, 5);
    } else if (s.view === "call") {
        K.mid(c, "INCOMING CALL", 64, 10, W);
        K.title(c, s.caller, 64, 44, 118, 44, 25, K.lin(c, 28, 58, ["#ffffff", "#e4ecf8", "#b4c2da", "#ffffff"]), { edge: "#000820", wide: 4, flat: W });
        K.mid(c, s.number, 64, 70, W);
    } else if (s.view === "alarm") {
        steel(c, s.time, 30); K.mid(c, s.ampm, 64, 10, W);
        if (s.beat) pill(c, K.clip(s.alarm, 108), 74);
    } else if (s.view === "music") {
        K.bars(c, s, 5, 5, W, "#666677"); K.right(c, K.clock(s), 123, 5, W);
        K.title(c, s.song, 64, 61, 118, 50, 20, K.lin(c, 38, 84, ["#ffffff", "#dbe4f2", "#b8c6dc", "#ffffff"]), { edge: "#000820", wide: 4, flat: W });
        K.mid(c, K.clip(s.artist, 118), 64, 102, W); K.ends(c, s, 121, W);
    } else {
        var on = s.view === "power";
        K.bars(c, s, 5, 5, W, "#666677"); K.right(c, on ? K.clock(s) : s.battery + "%", 123, 5, W);
        if (!on) K.mark(c, s, 28, 5, W);
        steel(c, on ? s.battery + "%" : s.time, 60);
        if (!on) K.right(c, s.ampm, 64 + K.width(s.time, s.time.length > 4 ? 21 : 25, s.time.length > 4 ? 6 : 7, 3) / 2, 98, W);
        pill(c, on ? K.power(s) : K.short(s.date), !on && s.ampm ? 111 : 99);
    }
}
