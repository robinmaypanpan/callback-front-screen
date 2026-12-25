.pragma library
.import "sketch.js" as K
// Blue sky, green grass and soap bubbles. The big one holds the time, and its
// water is the battery.

function pace(view) { return view === "message" ? null : view === "clock" ? [150, 50] : view === "call" ? [100, 0] : [150, 0]; }

function bubble(c, x, y, r, level, tick) {
    K.disc(c, x, y, r, "rgba(180,230,255,.28)");
    if (level) {
        c.save(); c.beginPath(); c.arc(x, y, r, 0, K.TAU); c.clip();
        var h = y + r - 2 * r * level, pts = [[x - r, y + r]];
        for (var i = -r; i <= r; i += 2) pts.push([x + i, h + Math.sin(i / 9 + tick / 5) * 2.4]);
        pts.push([x + r, y + r]);
        K.poly(c, pts, K.lin(c, h, y + r, ["#6fe0ff", "#0a78f0", "#0038b0"]));
        c.restore();
    }
    var g = c.createRadialGradient(x, y, r * 0.72, x, y, r);
    g.addColorStop(0, "rgba(255,255,255,0)"); g.addColorStop(1, "rgba(255,255,255,.75)");
    K.disc(c, x, y, r, g); K.ring(c, x, y, r, "#ffffff", 1);
    K.blob(c, x - r * 0.35, y - r * 0.62, r * 0.42, "255,255,255", 0.95, 1.3, 0.6); K.blob(c, x + r * 0.45, y + r * 0.6, r * 0.25, "255,255,255", 0.7);
}

function back(c, s) {
    var r = K.random(21), i;
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 130, ["#0048c8", "#1c94ff", "#d4f2ff"]));
    for (i = 0; i < 12; ++i) { var x = r() * 128, y = 88 + r() * 32; K.blob(c, x, y, 12 + r() * 16, "255,255,255", 0.7, 1.6, 0.7); }
    for (i = 0; i < 9; ++i) { var h = Math.floor(8 + r() * 18); K.rect(c, 76 + i * 6, 128 - h, 5, h + 6, "#9cc0dc"); }
    K.oval(c, 50, 176, 130, 50, K.lin(c, -1, -0.3, ["#8ee838", "#2ea010", "#0c6c08"]));
    if (s.view !== "message") return;
    K.box(c, 5, 34, 118, 98, 14); c.fillStyle = "rgba(255,255,255,.9)"; c.fill(); c.strokeStyle = "#ffffff"; c.lineWidth = 1; c.stroke();
    bubble(c, 108, 142, 13); bubble(c, 86, 148, 7);
}

function front(c, s) {
    var W = "#ffffff", E = { edge: "#003a9c", wide: 4 }, r = K.random(5), call = s.view === "call" || s.view === "alarm", i;
    if (s.view === "message") {
        K.face(c, s.time, 5, 17, 18, W, { edge: "#0040a8", wide: 3, align: "left" }); K.right(c, s.ampm, 123, 14, W);
        K.sender(c, s, 13, 41, 102, "#0870e0"); K.lines(c, s.message, 13, 62, "#0a3060", 103, 6);
        return;
    }
    for (i = 0; i < 8; ++i) {
        var fall = (r() * 160 - s.tick * (call ? 2.4 : 0.5) * (0.6 + r())) % 170, x = 8 + r() * 112, y = (fall + 170) % 170 - 6, b = 2 + r() * 5;
        if (y > 24) bubble(c, x, y, b);
    }
    var water = call ? 0 : s.view === "music" ? s.done : s.view === "power" ? s.fill / 100 * 0.9 : s.battery / 100 * 0.8;
    bubble(c, 64, call ? 74 : 72, call ? 50 + 2 * Math.sin(s.tick / 3) : 50, water, s.tick);
    if (s.view === "call") {
        K.mid(c, "INCOMING CALL", 64, 8, W); K.title(c, s.caller, 64, 68, 90, 46, 25, W, E); K.mid(c, s.number, 64, 95, "#003a9c");
    } else if (s.view === "alarm") {
        K.mid(c, K.clip(s.alarm, 118), 64, 8, s.beat ? W : "#a8d4ff"); K.face(c, s.time, 64, 72, K.shrink(c, s.time, 88, 26), W, E); K.mid(c, s.ampm, 64, 94, "#003a9c");
    } else if (s.view === "music") {
        K.bars(c, s, 5, 5, W, "#4a8ce8"); K.right(c, K.clock(s), 123, 5, W);
        K.title(c, s.song, 64, 66, 90, 46, 17, W, E);
        K.mid(c, K.clip(s.artist, 72), 64, 95, s.done > 0.5 ? W : "#003a9c"); K.mid(c, s.played + (s.length ? " / " + s.length : ""), 64, 144, W);
    } else {
        var on = s.view === "power", big = on ? s.battery + "%" : s.time;
        K.bars(c, s, 5, 5, W, "#4a8ce8"); K.right(c, on ? K.clock(s) : s.battery + "%", 123, 5, W);
        if (!on) K.mark(c, s, 28, 5, W);
        K.face(c, big, 64, 70, K.shrink(c, big, 90, 26), W, E);
        K.mid(c, on ? "" : s.ampm, 64, 92, W); K.mid(c, on ? K.power(s) : s.date, 64, 144, W);
    }
}
