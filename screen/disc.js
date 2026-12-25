.pragma library
.import "sketch.js" as K
// A silver portable disc player with a gray display.

function pace(view) { return view === "message" ? null : view === "clock" ? [500, 0] : view === "alarm" ? [250, 0] : [100, 0]; }

var INK = "#1c2a18", GHOST = "rgba(40,60,30,.1)";
var SHINE = [[232, 238, 244], [136, 255, 255], [136, 255, 136], [255, 255, 136], [255, 136, 170], [204, 136, 255], [232, 238, 244], [192, 200, 212], [232, 238, 244], [136, 204, 255], [136, 255, 170], [255, 238, 136], [255, 153, 204], [232, 238, 244], [192, 200, 212]];
function shine(i, n) {
    var at = i / n * SHINE.length, a = SHINE[Math.floor(at)], b = SHINE[(Math.floor(at) + 1) % SHINE.length], t = at % 1, o = [];
    for (var k = 0; k < 3; ++k) o.push(Math.round(a[k] + (b[k] - a[k]) * t));
    return "rgb(" + o.join(",") + ")";
}
function lcd(c, x, y, w, h) {
    K.box(c, x - 3, y - 3, w + 6, h + 6, 7); c.fillStyle = "#5a6472"; c.fill(); K.rect(c, x + 4, y + h + 3, w - 8, 1, "#ffffff");
    K.box(c, x, y, w, h, 4); c.fillStyle = K.lin(c, y, y + h, ["#b4c89c", "#d2e2b8"]); c.fill();
}
function disc(c, cx, cy, r, turn, hub) {
    for (var i = 0; i < 60; ++i) { c.fillStyle = shine(i, 60); c.beginPath(); c.moveTo(cx, cy); c.arc(cx, cy, r, turn + i * K.TAU / 60, turn + (i + 1.4) * K.TAU / 60); c.fill(); }
    K.ring(c, cx, cy, r, "#7c8696"); K.ring(c, cx, cy, r * 0.72, "rgba(255,255,255,.6)"); K.ring(c, cx, cy, r * 0.56, "rgba(255,255,255,.6)");
    if (!hub) return;
    K.disc(c, cx, cy, 14, K.lin(c, cy - 14, cy + 14, ["#ffffff", "#97a1b0"])); K.ring(c, cx, cy, 14, "#6c7686"); K.disc(c, cx, cy, 3, "#4a5464");
}

function back(c, s) {
    var r = K.random(3), i, call = s.view === "call";
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 160, ["#f4f7fb", "#aeb7c4", "#dfe5ec"]));
    for (i = 0; i < 160; ++i) K.rect(c, 0, i, 128, 1, r() > 0.5 ? "rgba(255,255,255,.13)" : "rgba(70,80,100,.13)");
    if (s.view === "message") {
        lcd(c, 8, 8, 112, 122); K.rect(c, 12, 41, 104, 1, INK);
        for (i = 0; i < 4; ++i) { K.box(c, 16 + i * 26, 139, 18, 11, 5.5); c.fillStyle = K.lin(c, 138, 152, ["#ffffff", "#8a94a4"]); c.fill(); c.strokeStyle = "#7c8696"; c.lineWidth = 1; c.stroke(); }
        return;
    }
    var cy = call ? 64 : 52, R = call ? 58 : 48;
    K.disc(c, 65, cy + 3, R + 1, "rgba(40,50,70,.35)"); K.disc(c, 64, cy, R, K.lin(c, cy - R, cy + R, ["#ffffff", "#c3cbd6", "#8a94a4", "#e6ebf1"]));
    if (!call) lcd(c, 8, 108, 112, 44);
}

function cells(c, s, y, n, on) { for (var i = 0; i < n; ++i) K.rect(c, 12 + i * 7, y, 5, i < on ? 4 : 1, INK); }

function front(c, s) {
    if (s.view === "message") {
        K.seg(c, s.time, 12 + K.segWidth(s.time, 13, 3) / 2, 14, 13, 22, 3, INK, GHOST); K.right(c, s.ampm, 115, 28, INK);
        K.sender(c, s, 13, 47, 102, INK); K.lines(c, s.message, 13, 69, INK, 103, 5);
        return;
    }
    if (s.view === "call") {
        disc(c, 64, 64, 50, 0.6 + s.tick / 3); lcd(c, 10, 38, 108, 54);
        K.name(c, s.plain.toUpperCase(), 64, 58, 100, 32, INK, 0.5, [[3, 3], [2, 3], [2, 2], [2, 1]]); K.mid(c, s.number, 64, 79, INK);
        K.mid(c, "INCOMING CALL", 64, 138, "#3a4454");
        return;
    }
    var turn = s.view === "clock" ? (s.tick >> 1) * K.TAU / 60 : s.view === "music" ? s.tick / 3 : s.view === "power" ? s.low ? 0 : s.tick / 40 : 0;
    disc(c, 64, 52, 40, 0.6 + turn, true);
    if (s.view === "music") {
        K.px(c, K.clip(K.plain(s.song), 103), 13, 112, INK); K.px(c, K.clip(s.artist, 70), 13, 124, INK); K.right(c, s.time, 115, 124, INK);
        K.px(c, s.played, 13, 139, INK); K.progress(c, s, 45, 142, 70, 3, INK, "rgba(40,60,30,.2)");
        return;
    }
    if (s.view === "alarm") {
        if (s.beat) K.rect(c, 8, 138, 112, 14, INK);
        K.mid(c, K.clip(s.alarm, 104), 64, 141, s.beat ? "#d2e2b8" : INK);
        K.seg(c, s.time, 40, 112, 11, 23, 3, INK, GHOST); K.right(c, s.ampm, 115, 113, INK);
        return;
    }
    var on = s.view === "power";
    K.seg(c, on ? s.battery + "%" : s.time, on ? 34 : 41, 114, !on && s.time.length > 4 ? 9 : 11, 24, 3, INK, GHOST, !on && s.moves && s.tick % 2 === 1);
    K.right(c, on ? s.time : s.ampm, 115, 113, INK); K.right(c, on ? s.ampm : K.short(s.date), 115, 126, INK);
    if (on) K.mid(c, K.power(s), 64, 141, INK); else { cells(c, s, 144, s.armed ? 8 : 10, s.battery / (s.armed ? 12.5 : 10)); K.mark(c, s, 72, 141, INK); K.right(c, s.battery + "%", 115, 141, INK); }
}
