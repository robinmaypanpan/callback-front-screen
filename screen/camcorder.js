.pragma library
.import "sketch.js" as K
// A home video played back, its colors a little apart. A call zooms in on the name.

function pace(view) { return view === "clock" || view === "message" ? [120, 40] : [100, 0]; }

function osd(c, text, x, y, kx, ky, align, color) { K.px(c, text, x - 1, y, "#ff2a50", kx, ky, align); K.px(c, text, x + 1, y, "#1030ff", kx, ky, align); K.px(c, text, x, y, color || "#ffffff", kx, ky, align); }
function stamp(s) { return K.short(s.date) + " " + s.year; }
function battery(c, x, y, level) { c.strokeStyle = "#ffffff"; c.lineWidth = 1; c.strokeRect(x + 0.5, y + 0.5, 18, 8); K.rect(c, x + 19, y + 3, 2, 4, "#ffffff"); for (var i = 0; i < 4; ++i) if (i < level / 25) K.rect(c, x + 2 + i * 4, y + 2, 3, 5, "#ffffff"); }
function corners(c) {
    c.strokeStyle = "#ffffff"; c.lineWidth = 2;
    var all = [[9, 26, 1, 1], [119, 26, -1, 1], [9, 136, 1, -1], [119, 136, -1, -1]];
    for (var i = 0; i < 4; ++i) { var p = all[i]; K.path(c, [[p[0] + 12 * p[2], p[1]], [p[0], p[1]], [p[0], p[1] + 12 * p[3]]]); c.stroke(); }
}
function play(c, word) { osd(c, word, 7, 10); K.poly(c, [[37, 9], [46, 14], [37, 19]], "#ffffff"); }
function record(c, s, word) { if (s.tick % 10 < 6) K.disc(c, 13, 14, 4, "#ff1030"); osd(c, word, 22, 10); }

function back(c, s) {
    var beams = [[4, 20, 0.35], [92, 16, -0.18], [60, 26, 0.1]], i;
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 160, ["#2fc4f4", "#5fe0ff", "#1a9ae0"]));
    for (i = 0; i < 3; ++i) { var b = beams[i]; K.poly(c, [[b[0], 0], [b[0] + b[1], 0], [b[0] + b[1] + b[2] * 160, 160], [b[0] + b[2] * 160 - 6, 160]], K.lin(c, 0, 160, ["rgba(184,255,255,.55)", "rgba(180,240,255,0)"])); }
    K.blob(c, 14, 140, 40, "255,190,170", 0.7); if (s.view === "clock") K.blob(c, 112, 96, 26, "255,170,220", 0.55);
    if (s.view !== "clock") K.rect(c, 0, 0, 128, 160, s.view === "call" ? "rgba(0,16,60,.72)" : "rgba(0,16,60,.66)");
    for (i = 0; i < 160; i += 2) K.rect(c, 0, i, 128, 1, "rgba(0,20,80,.16)");
    K.rect(c, 0, 0, 2, 160, "#000000"); K.rect(c, 126, 0, 2, 160, "#000000");
}

function front(c, s) {
    var r = K.random(s.tick % 6 + 3), top = s.tick * 2 % 220 - 20, i, k;
    if (s.moves) for (i = 0; i < 30; ++i) { var white = r() > 0.5, x = r() * 128, y = top + Math.floor(r() * 6); K.rect(c, x, y, 3 + r() * 14, 1, white ? "rgba(255,255,255,.7)" : "rgba(0,40,120,.4)"); }
    if (s.view === "clock") {
        play(c, "PLAY"); battery(c, 100, 10, s.battery);
        K.mark(c, s, 85, 10, "#ff2a50"); K.mark(c, s, 87, 10, "#1030ff"); K.mark(c, s, 86, 10, "#ffffff");
        var long = K.measure(s.time) * 4 > 116; osd(c, s.time, 62, 60, long ? 3 : 4, 6, 0.5); osd(c, s.ampm, 62 + K.measure(s.time) * (long ? 3 : 4) / 2, 108, 1, 1, 1); osd(c, stamp(s), 7, 144);
        return;
    }
    if (s.view === "call") {
        var p = s.tick % 20 / 20, e = 1 - Math.pow(1 - Math.min(1, p * 1.8), 3), name = s.plain.toUpperCase();
        for (i = 0; i < 22; ++i) {
            var a = i * K.TAU / 22 + i % 3 * 0.1, r0 = 34 + (s.tick * 7 + i * 23) % 70;
            c.strokeStyle = i % 3 ? "rgba(255,255,255,.75)" : "rgba(120,230,255,.9)"; c.lineWidth = i % 4 ? 1 : 2;
            K.path(c, [[64 + Math.cos(a) * r0, 78 + Math.sin(a) * r0], [64 + Math.cos(a) * (r0 + 16), 78 + Math.sin(a) * (r0 + 16)]]); c.stroke();
        }
        // As large as fits; a long name is set on more lines and doesn't zoom as far.
        var f = K.fit(name, 112, 62, [[4, 5], [3, 4], [2, 3], [2, 2]]) || { lines: K.wrap(name, 112, 2), kx: 1, ky: 2 };
        for (k = 3; k >= 0; --k) {
            var z = Math.max(1, Math.round(1 + (f.kx - 1) * Math.max(0, e - k * 0.17))), zy = Math.max(1, Math.round(z * f.ky / f.kx)), step = 8 * zy + 3, y0 = Math.round(78 - (f.lines.length * step - 3) / 2);
            c.globalAlpha = k ? 0.22 : 1;
            for (i = 0; i < f.lines.length; ++i) osd(c, f.lines[i], 64, y0 + i * step, z, zy, 0.5);
        }
        c.globalAlpha = 1;
        record(c, s, "REC"); osd(c, s.time, 121, 10, 1, 1, 1); corners(c); K.mid(c, s.number, 64, 116, "#ffffff");
        osd(c, "W", 12, 144); osd(c, "T", 117, 144, 1, 1, 1); K.rect(c, 24, 147, 80, 3, "rgba(255,255,255,.35)"); K.rect(c, 24 + e * 74, 143, 5, 11, "#ffe040");
        return;
    }
    corners(c);
    if (s.view === "message") {
        osd(c, "PAUSE", 7, 10); K.rect(c, 45, 10, 3, 8, "#ffffff"); K.rect(c, 50, 10, 3, 8, "#ffffff"); osd(c, s.time, 121, 10, 1, 1, 1);
        K.sender(c, s, 16, 34, 96, "#ffffff", "#ffe040"); K.lines(c, s.message, 16, 58, "#ffffff", 98, 6, 12); osd(c, stamp(s), 7, 144); battery(c, 99, 143, s.battery);
    } else if (s.view === "music") {
        play(c, "PLAY"); osd(c, s.time, 121, 10, 1, 1, 1);
        K.name(c, K.plain(s.song).toUpperCase(), 64, 55, 98, 36, "#ffffff", 0.5, [[2, 2]]); osd(c, K.clip(s.artist, 96), 64, 80, 1, 1, 0.5);
        for (k = 0; k < 2; ++k) { osd(c, k ? "R" : "L", 18, 98 + k * 14); var n = Math.round(K.level(s, k * 3) * 12); for (i = 0; i < 12; ++i) K.rect(c, 28 + i * 7, 98 + k * 14, 5, 8, i >= n ? "rgba(255,255,255,.2)" : i > 9 ? "#ff3040" : i > 7 ? "#ffe040" : "#7dff50"); }
        osd(c, s.played, 7, 144); if (s.length) osd(c, s.length, 121, 144, 1, 1, 1);
    } else if (s.view === "alarm") {
        record(c, s, "ALARM"); osd(c, s.time, 64, 48, s.time.length > 4 ? 3 : 4, 6, 0.5); osd(c, s.ampm, 111, 34, 1, 1, 1);
        if (s.beat) osd(c, K.clip(s.alarm, 96), 64, 114, 1, 1, 0.5); osd(c, stamp(s), 7, 144);
    } else {
        osd(c, s.low ? "BATTERY" : "CHARGE", 7, 10); osd(c, s.time, 121, 10, 1, 1, 1); osd(c, s.battery + "%", 64, 36, s.battery > 99 ? 3 : 4, 5, 0.5);
        c.strokeStyle = "#ffffff"; c.lineWidth = 3; c.strokeRect(24, 86, 74, 30); K.rect(c, 100, 95, 5, 12, "#ffffff");
        for (i = 0; i < 5; ++i) if (i < s.fill / 20 && !(s.low && s.tick % 10 > 5)) K.rect(c, 28 + i * 13.6, 90, 11.6, 22, s.low ? "#ff3040" : "#7dff50");
        osd(c, K.power(s), 64, 144, 1, 1, 0.5);
    }
}
