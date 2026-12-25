.pragma library
.import "sketch.js" as K
// Two styles, by look. train (Night train): lights past its window. rings (Radar
// rings): circles on aqua.

function pace(view, look) { return view === "call" ? [100, 0] : view === "alarm" ? [250, 0] : view === "music" ? [150, 0] : view === "clock" || view === "message" ? null : [250, 0]; }

var W = "#ffffff";
function hair(c, x, y, w, h) { c.lineWidth = 1; c.strokeStyle = "rgba(255,255,255,.85)"; c.strokeRect(x + 0.5, y + 0.5, w, h); }
function streaks(c, y, shift) {
    var r = K.random(12), tones = ["120,255,240", "255,255,255", "90,150,255", "190,255,120"];
    for (var i = 0; i < 46; ++i) { var w = 20 + r() * 70, x = (r() * 230 + shift * (0.6 + r())) % 230 - 60, t = tones[Math.floor(r() * 4)], y1 = y + Math.floor(r() * 30); K.rect(c, x, y1, w, 1 + Math.floor(r() * 3), K.side(c, x, x + w, ["rgba(" + t + ",0)", "rgba(" + t + ",.9)", "rgba(" + t + ",0)"])); }
}
function rings(c, y, turn) {
    for (var i = 0; i < 8; ++i) { var a = turn * (i % 2 ? 1 : -1) + i, wide = i % 4 === 2; c.lineWidth = wide ? 4 : 1; c.strokeStyle = wide ? "rgba(255,255,255,.35)" : "rgba(255,255,255,.7)"; c.beginPath(); c.arc(96, y, 14 + i * 11, a, a + (i % 3 ? 4.4 : 5.6)); c.stroke(); }
}
function moving(s) { return s.view === "call" || s.view === "music" || s.view === "alarm"; }

function back(c, s) {
    var m = s.view === "message";
    if (s.look === "rings") {
        K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 160, ["#0c7c9c", "#58ccc8", "#e8fcf0"])); K.blob(c, 100, 20, 60, "20,50,170", 0.7);
        if (!moving(s)) rings(c, m ? 20 : 66, 0);
        var at = [[12, 24], [12, 112], [116, 112]]; for (var i = 0; i < 3; ++i) { K.rect(c, at[i][0] - 3, at[i][1], 7, 1, W); K.rect(c, at[i][0], at[i][1] - 3, 1, 7, W); }
        if (m) K.rect(c, 5, 38, 118, 116, "rgba(250,255,255,.92)");
        return;
    }
    K.rect(c, 0, 0, 128, 160, K.lin(c, 0, 160, ["#020a20", "#04304c", "#021422"])); K.blob(c, 90, m ? 50 : 84, 70, "0,200,220", 0.5, 1.4, 0.5);
    if (!moving(s)) streaks(c, m ? 36 : 70, 0);
    if (m) { K.rect(c, 5, 48, 117, 106, "rgba(0,16,36,.8)"); hair(c, 5, 48, 117, 106); }
}

function front(c, s) {
    var rail = s.look !== "rings", x = rail ? 8 : 12, end = rail ? 120 : 116, dark = rail ? W : "#0a3048", lime = rail ? "#a8ff60" : "#0a3048", cool = rail ? "#88ffff" : W;
    var E = rail ? { align: "left" } : { align: "left", edge: "#0a5a80", wide: 3 };
    if (moving(s)) { if (rail) streaks(c, 70, s.tick * (s.view === "music" ? 4 : 12)); else rings(c, 66, s.tick / (s.view === "alarm" ? 5 : 12)); }
    if (s.view === "message") {
        K.little(c, s.time, x === 8 ? 5 : 10, 7, W); K.right(c, s.ampm, 122, 17, cool);
        K.sender(c, s, 12, rail ? 55 : 46, 104, rail ? "#a8ff60" : "#0a6a90"); K.lines(c, s.message, 12, rail ? 77 : 68, dark, 106, 7);
        return;
    }
    if (rail) { hair(c, 78, 58, 42, 60); K.rect(c, 0, 118, 78, 1, W); }
    if (s.view === "call") {
        K.px(c, "INCOMING CALL", x, 10, cool); K.title(c, s.caller, x, rail ? 41 : 66, 128 - x - 5, rail ? 44 : 56, 28, W, E);
        K.px(c, s.number, x, rail ? 126 : 100, lime); K.px(c, "NOW ARRIVING", x, rail ? 142 : 138, dark);
        return;
    }
    K.bars(c, s, 5, 5, cool, rail ? "#064058" : "#3a9ab0"); K.right(c, s.view === "clock" || s.view === "alarm" ? s.battery + "%" : K.clock(s), 123, 5, cool);
    if (s.view === "music") {
        K.title(c, s.song, x, rail ? 40 : 66, 128 - x - 5, 48, 20, W, E); K.px(c, K.clip(s.artist, rail ? 76 : 104), x, rail ? 126 : 100, lime);
        if (rail) K.right(c, s.played, end, 126, W); else K.ends(c, s, 128, dark, x, end);
        K.progress(c, s, x, rail ? 144 : 142, end - x, 3, lime, rail ? "#0a4a60" : "rgba(10,48,72,.25)");
        return;
    }
    if (s.view === "clock") K.mark(c, s, 28, 5, cool);
    var on = s.view === "power", big = on ? s.battery + "%" : s.time;
    K.numerals(c, big, 64, rail ? 24 : 48, 24, rail ? 32 : 36, 5, W, rail ? null : "#0a5a80");
    if (s.view === "alarm") { K.px(c, K.clip(s.alarm, end - x - 20), x, 126, s.beat ? lime : dark); K.right(c, s.ampm, end, 126, lime); K.rect(c, x, 144, s.beat ? end - x : 0, 3, lime); return; }
    K.px(c, on ? K.power(s) : s.date, x, 126, dark); K.right(c, on ? "" : s.ampm, end, 126, lime);
    K.rect(c, x, rail ? 144 : 142, end - x, 3, rail ? "#0a4a60" : "rgba(10,48,72,.25)"); K.rect(c, x, rail ? 144 : 142, (end - x) * s.fill / 100, 3, lime);
}
