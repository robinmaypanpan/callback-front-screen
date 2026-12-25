.pragma library
.import "sketch.js" as K
// A PC desktop of 2001: green hills, blue windows and a bar along the bottom,
// with Commodore's stripes on its button.

function pace(view) { return view === "clock" || view === "message" ? null : view === "alarm" ? [250, 0] : [120, 0]; }

var W = "#ffffff", NAVY = "#0a2c80";
function flag(c, s, x, y) { for (var i = 0; i < 5; ++i) for (var k = 0; k < 9; ++k) K.rect(c, x + k, Math.round(y + i * 1.8 + Math.sin(k / 2 + 1) * 0.8), 1, 2, K.stripe(s, i)); }
function nice(date) { return date.replace(/[A-Z]{2,}/g, function(w) { return w.charAt(0) + w.slice(1).toLowerCase(); }); }
function big(c, text, x, y, room, size, color) { var o = { family: K.PLAIN, drop: 0, heavy: 0.045 }; K.face(c, text, x, y, K.shrink(c, text, room, size, o), color, o); }

function hills(c) {
    var r = K.random(31), all = [[26, 30, 30], [92, 20, 38], [70, 58, 26], [14, 72, 22], [112, 70, 26]];
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 112, ["#2a66d8", "#6fa8f4", "#cfe6ff"]));
    for (var n = 0; n < 5; ++n) for (var i = 0; i < 7; ++i) { var a = 0.25 + r() * 0.3, p = all[n], x = p[0] + (r() - 0.5) * p[2], y = p[1] + (r() - 0.5) * 7, w = 5 + r() * p[2] * 0.3; K.oval(c, x, y, w, 2 + r() * 3.4, "rgba(255,255,255," + a + ")"); }
    c.fillStyle = K.lin(c, 92, 144, ["#7fb648", "#3f8a22"]); c.beginPath(); c.moveTo(0, 110); c.bezierCurveTo(30, 96, 60, 100, 128, 122); c.lineTo(128, 160); c.lineTo(0, 160); c.fill();
    c.fillStyle = K.lin(c, 104, 144, ["#a4d050", "#4f9a26"]); c.beginPath(); c.moveTo(0, 136); c.bezierCurveTo(40, 130, 80, 104, 128, 102); c.lineTo(128, 160); c.lineTo(0, 160); c.fill();
}
function bar(c, s) {
    K.rect(c, 0, 143, 128, 17, K.lin(c, 143, 160, ["#5a9cff", [0.12, "#2f6ff0"], [0.85, "#2258d4"], [1, "#1840a0"]]));
    c.fillStyle = K.lin(c, 143, 160, ["#8ad878", [0.15, "#45ac40"], [0.8, "#37962f"], [1, "#1f6c1e"]]);
    c.beginPath(); c.moveTo(0, 143); c.lineTo(47, 143); c.bezierCurveTo(52, 148, 52, 155, 47, 160); c.lineTo(0, 160); c.fill();
    flag(c, s, 3, 147);
    var o = { family: K.PLAIN, style: "italic", align: "left", drop: 0, heavy: 0.05 }, z = K.shrink(c, "start", 30, 14, o);
    K.face(c, "start", 16, 157, z, "rgba(0,50,0,.7)", o); K.face(c, "start", 15, 156, z, W, o);
    var armed = s.view === "clock" && s.armed, x = armed ? 53 : s.view === "clock" ? 56 : 125 - K.measure(K.clock(s)) - 5, i;
    K.rect(c, x, 143, 128 - x, 17, K.lin(c, 143, 160, ["#5cc8ff", "#12a0ec", "#0c80d0"])); K.rect(c, x, 143, 1, 17, "#0a58b0");
    if (s.view !== "clock") { K.right(c, K.clock(s), 125, 148, W); return; }
    for (i = 0; i < 5; ++i) K.rect(c, x + (armed ? 3 : 6) + i * 4, 154 - i * 2, 3, 2 + i * 2, i < s.bars ? W : "#0a64b4");
    if (armed) K.mark(c, s, 77, 148, W);
    var b = 112; // the battery, right of its percentage
    K.rect(c, b, 147, 12, 9, W); K.rect(c, b + 12, 149, 2, 5, W); K.rect(c, b + 1, 148, 10, 7, "#0a4c9c"); K.rect(c, b + 2, 149, Math.max(1, Math.round(s.battery * 0.08)), 5, s.battery > 15 ? "#6cff50" : "#ff5030");
    K.right(c, s.battery + (armed && s.battery > 99 ? "" : "%"), b - 2, 148, W);
}
function pane(c, x, y, w, h, title, body) {
    K.rect(c, x + 3, y + 4, w, h, "rgba(0,0,40,.3)");
    K.box(c, x, y, w, 24, 6); c.fillStyle = "#0a3fd8"; c.fill(); K.rect(c, x, y + 12, w, h - 12, "#0a3fd8");
    K.box(c, x + 1, y + 1, w - 2, 16, 5); c.fillStyle = K.lin(c, y, y + 17, ["#7ab4ff", [0.15, "#2a7cf8"], [0.8, "#0f60ee"], [1, "#0a48c4"]]); c.fill();
    K.px(c, title, x + 6, y + 6, NAVY); K.px(c, title, x + 5, y + 5, W);
    K.box(c, x + w - 16, y + 3, 13, 12, 2); c.fillStyle = W; c.fill(); K.rect(c, x + w - 15, y + 4, 11, 10, K.lin(c, y + 4, y + 14, ["#f08a68", "#d03c14"]));
    cross(c, x + w - 9.5, y + 9, 3, W, 1.6); K.rect(c, x + 3, y + 17, w - 6, h - 20, body || "#ece9d8");
}
function cross(c, x, y, r, color, w) { c.strokeStyle = color; c.lineWidth = w; K.path(c, [[x - r, y - r], [x + r, y + r]]); c.stroke(); K.path(c, [[x + r, y - r], [x - r, y + r]]); c.stroke(); }

function back(c, s) {
    if (s.view === "call") {
        K.rect(c, 0, 0, 128, 160, "#5a7edc"); K.blob(c, 10, 30, 80, "170,200,255", 0.75); K.rect(c, 0, 0, 128, 22, "#00309c"); K.rect(c, 0, 136, 128, 24, "#00309c");
        K.rect(c, 0, 22, 128, 2, K.side(c, 0, 128, ["#00309c", "#ffffff", "#00309c"]));
        flag(c, s, 8, 143); K.right(c, K.clock(s), 122, 144, W); K.mid(c, "INCOMING CALL", 64, 8, W); K.mid(c, s.number, 64, 114, "#e4ecff");
        var o = { family: K.PLAIN, heavy: 0.045 }; K.title(c, s.caller, 64, 93, 118, 34, 30, "#143c98", o); K.title(c, s.caller, 63, 92, 118, 34, 30, W, o);
        return;
    }
    hills(c); bar(c, s);
    if (s.view === "clock") {
        pane(c, 4, 18, 120, 100, "Date and Time"); K.rect(c, 10, 39, 108, 54, "#7f9db9"); K.rect(c, 11, 40, 106, 52, W);
        big(c, s.time, 64, 84, 100, 56, NAVY); K.px(c, nice(s.date), 12, 100, "#000000"); K.right(c, s.ampm, 116, 100, "#000000");
    } else if (s.view === "message") {
        K.box(c, 6, 13, 120, 120, 7); c.fillStyle = "rgba(0,0,40,.3)"; c.fill();
        c.strokeStyle = "#000000"; c.lineWidth = 1; K.box(c, 3.5, 9.5, 120, 120, 7); c.fillStyle = "#ffffe1"; c.fill(); c.stroke();
        K.poly(c, [[92, 129], [104, 142], [106, 129]], "#ffffe1"); K.path(c, [[92, 129.5], [104, 142], [106, 129.5]]); c.stroke(); K.rect(c, 93, 127, 12, 3, "#ffffe1");
        K.disc(c, 15, 23, 7, "#2a6ae8"); K.rect(c, 14, 19, 2, 2, W); K.rect(c, 14, 22, 2, 5, W); cross(c, 115, 18, 3, "#888888", 1);
        K.sender(c, s, 27, 16, 80, "#000000", "#2a6ae8"); K.lines(c, s.message, 10, 42, "#000000", 108, 6, 13);
    } else if (s.view === "power") {
        pane(c, 5, 18, 118, 108, s.low ? "Low battery" : s.battery < 100 ? "Charging" : "Charged");
        K.box(c, 13.5, 100.5, 101, 14, 3); c.fillStyle = W; c.fill(); c.strokeStyle = "#888888"; c.lineWidth = 1; c.stroke();
        K.rect(c, 16, 46, 28, 17, "#606878"); K.rect(c, 44, 51, 3, 7, "#707888"); K.rect(c, 18, 48, 24, 13, W); K.rect(c, 19, 49, 22 * s.battery / 100, 11, s.low ? "#e83018" : "#48c838");
        big(c, s.battery + "%", 64, 93, 100, 30, "#103c98");
    } else if (s.view === "alarm") {
        pane(c, 4, 18, 120, 108, K.clip(K.plain(s.title), 94)); big(c, s.time, 64, 76, 100, 44, NAVY); K.mid(c, s.ampm, 64, 83, "#000000");
    } else {
        pane(c, 4, 8, 120, 130, "Now Playing", "#c4d4f4"); K.rect(c, 10, 28, 108, 46, "#000820");
        var all = [[42, 6], [64, 8.5], [86, 6]];
        for (var i = 0; i < 3; ++i) { K.disc(c, all[i][0], 124, all[i][1], K.lin(c, 124 - all[i][1], 124 + all[i][1], ["#a8d0ff", "#1858d8", "#4a90ff"])); K.ring(c, all[i][0], 124, all[i][1], "#0a3490"); }
        if (s.moves) { K.rect(c, 61, 120, 2, 8, W); K.rect(c, 65, 120, 2, 8, W); } else K.poly(c, [[62, 120], [68, 124], [62, 128]], W);
        K.poly(c, [[44, 121], [40, 124], [44, 127]], W); K.poly(c, [[84, 121], [88, 124], [84, 127]], W);
        K.px(c, K.clip(K.plain(s.song), 106), 11, 80, NAVY); K.px(c, K.clip(s.artist, 76), 11, 92, "#40588c");
    }
}

function front(c, s) {
    var i;
    if (s.view === "call") {
        var at = (s.tick * 6 % 200 - 40) / 128, g = c.createLinearGradient(0, 0, 128, 0);
        g.addColorStop(0, "#f08020"); g.addColorStop(Math.max(0.01, Math.min(0.99, at)), W); g.addColorStop(1, "#f08020"); K.rect(c, 0, 134, 128, 2, g);
        K.box(c, 42, 29, 44, 44, 6); c.fillStyle = s.tick % 10 < 5 ? "#ffc820" : W; c.fill(); K.box(c, 45, 32, 38, 38, 4); c.fillStyle = K.lin(c, 32, 70, ["#ff9a30", "#e04808"]); c.fill();
        K.face(c, s.caller.charAt(0).toUpperCase(), 64, 51, 24, W);
        for (i = 0; i < 3; ++i) K.disc(c, 56 + i * 8, 128, 2.2, (s.tick >> 2) % 3 === i ? W : "#4a68c0");
    } else if (s.view === "power") {
        if (!s.low && s.battery < 100) for (i = 0; i < 3; ++i) { var x = 112 - (s.tick * 2 + i * 16) % 48; K.poly(c, [[x, 48], [x - 6, 56], [x - 2, 56], [x - 5, 63], [x + 3, 54], [x - 1, 54]], "#ffd020"); }
        var n = Math.round(s.fill / 100 * 12);
        for (i = 0; i < n; ++i) K.rect(c, 16 + i * 8.1, 103, 6.4, 9, K.lin(c, 102, 113, s.low ? ["#ffc0b0", [0.5, "#e83018"], [1, "#ff9080"]] : ["#c0f4b0", [0.5, "#38d828"], [1, "#a8f098"]]));
    } else if (s.view === "alarm") {
        K.box(c, 34.5, 98.5, 60, 18, 3); c.fillStyle = s.beat ? "#ffc820" : W; c.fill(); c.strokeStyle = "#003c74"; c.lineWidth = 1; c.stroke(); K.mid(c, s.kind, 65, 104, "#000000");
    } else if (s.view === "music") {
        c.lineWidth = 1.5;
        for (var k = 0; k < 4; ++k) {
            var pts = []; for (i = 0; i <= 108; i += 3) pts.push([10 + i, 51 + Math.sin(i / (7 + k * 2) + s.tick / (2 + k) + k) * K.level(s, k) * 20 * Math.sin(i / 108 * Math.PI)]);
            c.strokeStyle = ["#40ff70", "#30c0ff", "#ffe040", "#ff50a0"][k]; K.path(c, pts); c.stroke();
        }
        K.right(c, s.played, 117, 92, "#40588c"); if (s.length) { K.progress(c, s, 11, 106, 106, 3, "#38c828", "#7088c0"); K.rect(c, 9 + 106 * s.done, 103, 4, 9, W); }
    }
}
