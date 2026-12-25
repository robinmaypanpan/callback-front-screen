.pragma library
.import "sketch.js" as K
// Clear blue plastic, as on the phone's see-through model: a red display, and a
// cable down to its chips.

function pace(view) { return view === "clock" || view === "message" ? null : view === "alarm" ? [250, 0] : [120, 0]; }

var RED = "#ff3048", GHOST = "#2a0810", SOFT = "#ff98a4", W = "#ffffff";

function traces(c, color, pads, which) {
    var r = K.random(9);
    for (var i = 0; i < 30; ++i) {
        var x = Math.floor(r() * 110), y = Math.floor(r() * 156), a = Math.floor(8 + r() * 34), b = Math.floor(4 + r() * 14), d = r() > 0.5 ? b : -b;
        if (which && !which(i)) continue;
        c.strokeStyle = color; c.lineWidth = 1; K.path(c, [[x + 0.5, y + 0.5], [x + a + 0.5, y + 0.5], [x + a + b + 0.5, y + d + 0.5], [x + a + b + 12.5, y + d + 0.5]]); c.stroke();
        K.rect(c, x - 1, y - 1, 3, 3, pads); K.rect(c, x + a + b + 11, y + d - 1, 3, 3, pads);
    }
}
// Black outside the frame's round corners.
function corners(c) {
    var r = 10.5, k = r * 0.4477, at = [[0, 0, 1, 1], [128, 0, -1, 1], [0, 160, 1, -1], [128, 160, -1, -1]];
    c.fillStyle = "#000000";
    for (var i = 0; i < 4; ++i) {
        var x = at[i][0], y = at[i][1], h = at[i][2], v = at[i][3];
        c.beginPath(); c.moveTo(x, y); c.lineTo(x + h * r, y); c.bezierCurveTo(x + h * k, y, x, y + v * k, x, y + v * r); c.closePath(); c.fill();
    }
}
function back(c, s) {
    K.rect(c, 0, 0, 128, 160, "#0b758a"); traces(c, "#3fd1c0", "#ffd860");
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 160, ["rgba(120,238,206,.34)", "rgba(0,165,171,.36)"]));
    K.box(c, 1.5, 1.5, 125, 157, 9); c.lineWidth = 3; c.strokeStyle = "#a4f5e4"; c.stroke(); K.box(c, 4.5, 4.5, 119, 151, 7); c.lineWidth = 1; c.strokeStyle = "rgba(255,255,255,.55)"; c.stroke();
    K.poly(c, [[5, 5], [50, 5], [5, 74]], "rgba(255,255,255,.13)"); K.poly(c, [[60, 5], [72, 5], [5, 108], [5, 90]], "rgba(255,255,255,.13)");
    var at = [[10, 10], [118, 10], [10, 150], [118, 150]];
    for (var i = 0; i < 4; ++i) { K.disc(c, at[i][0], at[i][1], 3.4, "#e4e0f0"); K.rect(c, at[i][0] - 2, at[i][1], 5, 1, "#50486c"); K.rect(c, at[i][0], at[i][1] - 2, 1, 5, "#50486c"); }
    corners(c);
}
function chip(c, x, y, w, h, text, on) {
    for (var i = 3; i < w - 2; i += 5) K.rect(c, x + i, y - 3, 2, h + 6, "#d4dce4");
    K.rect(c, x, y, w, h, on ? "#b01838" : "#14121a"); K.rect(c, x, y, w, 1, "#38343f"); K.disc(c, x + 3, y + h / 2, 1.5, "#38343f"); K.mid(c, text, x + w / 2 + 1, y + h / 2 - 4, on ? W : "#d8d0e0");
}

function front(c, s) {
    var call = s.view === "call", music = s.view === "music", power = s.view === "power", alarm = s.view === "alarm", message = s.view === "message", i, k;
    if (call) traces(c, "#d8fef3", W, function(n) { return (n + (s.tick >> 1)) % 5 === 0; });
    if (music) traces(c, "#d8fef3", W, function(n) { return n % 5 === (s.tick >> 2) % 5; });
    if (call || music) corners(c);
    K.box(c, 10, 18, 108, message ? 112 : 60, 6); c.fillStyle = "#050508"; c.fill(); c.lineWidth = 1; c.strokeStyle = "rgba(200,254,241,.8)"; c.stroke();
    if (message) {
        K.seg(c, s.time, 15 + K.segWidth(s.time, 12, 3) / 2, 23, 12, 20, 3, RED, GHOST); K.right(c, s.ampm, 112, 35, RED);
        K.sender(c, s, 16, 49, 96, W, RED); K.lines(c, s.message, 16, 69, SOFT, 98, 5); chip(c, 24, 138, 80, 12, s.battery + "%  " + s.bars + "/5");
        return;
    }
    if (call) { K.name(c, s.plain.toUpperCase(), 64, 43, 102, 38, s.tick % 8 < 5 ? RED : W, 0.5, [[3, 4], [2, 3], [2, 2]]); K.mid(c, s.number, 64, 66, SOFT); }
    else if (music) {
        K.name(c, K.plain(s.song).toUpperCase(), 16, 38, 98, 35, RED, 0, [[2, 2]]); K.px(c, K.clip(s.artist, 70), 16, 60, SOFT); K.right(c, s.played, 112, 60, SOFT); K.progress(c, s, 16, 71, 96, 3, RED, GHOST);
    } else {
        if (s.view === "clock") K.mark(c, s, 60, 8, W);
        K.seg(c, power ? s.battery + "%" : s.time, 64, 25, s.time.length > 4 && !power ? 17 : 18, 33, 4, RED, GHOST);
        if (alarm) K.mid(c, K.clip(s.alarm, 98), 64, 65, s.beat ? W : RED); else { K.px(c, power ? K.power(s) : s.date, 16, 65, SOFT); K.right(c, power ? s.low ? "" : s.time : s.ampm, 112, 65, SOFT); }
    }
    K.rect(c, 36, 82, 56, 6, "#e4eaf2");
    for (i = 0; i < 5; ++i) {
        var x0 = 42 + i * 11, x1 = 22 + i * 21;
        for (k = 0; k < 2; ++k) { c.lineWidth = k ? 4 : 6; c.strokeStyle = k ? K.stripe(s, i) : "rgba(0,39,52,.5)"; c.beginPath(); c.moveTo(x0, 88); c.bezierCurveTo(x0, 106, x1, 100, x1, 118); c.stroke(); }
        if (call || music && s.moves || alarm) { var q = (s.tick / 10 + i * 0.2) % 1; K.blob(c, x0 + (x1 - x0) * q, 88 + 30 * q, 7, "255,255,255", 0.95); }
    }
    var names = ["CPU", "SID", s.battery + "%"], at = [[8, 34], [46, 34], [84, 36]];
    for (i = 0; i < 3; ++i) chip(c, at[i][0], 120, at[i][1], 20, names[i], music ? i === 1 && s.moves && s.tick % 6 < 3 : call ? (s.tick >> 1) % 3 === i : power ? i === 2 && s.tick % 10 < 5 : alarm && s.beat);
}
