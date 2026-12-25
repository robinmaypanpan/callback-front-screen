.pragma library
// What the drawn styles share: numerals, lettering, shading, and the shader that
// corrects colors for the panel. ES5 only, and no Canvas arcTo or ellipse with a
// rotation: the phone has Qt 5.6.
.import "dots.js" as Dots

// Center lines in a box one wide and one high; "o" closes the line.
var STROKES = {
    "0": ["o .5,0 1,0 1,1 0,1 0,0"],
    "1": ["- .5,0 .5,1"],
    "2": ["- 0,.2 0,0 1,0 1,.5 0,.5 0,1 1,1"],
    "3": ["- 0,0 1,0 1,.49 .3,.49", "- .3,.49 1,.49 1,1 0,1"],
    "4": ["- .04,0 .04,.62 1,.62", "- .86,0 .86,1"],
    "5": ["- .95,0 0,0 0,.44 1,.44 1,1 0,1"],
    "6": ["- .92,0 0,0 0,1 1,1 1,.44 0,.44"],
    "7": ["- 0,0 1,0 .4,1"],
    "8": ["o .5,0 .94,0 .94,.48 .06,.48 .06,0", "o .5,.48 1,.48 1,1 0,1 0,.48"],
    "9": ["- .08,1 1,1 1,0 0,0 0,.56 1,.56"],
    "%": ["- .95,.02 .05,.98", "- .05,.14 .06,.14", "- .94,.86 .95,.86"],
    "-": ["- .1,.5 .9,.5"],
    ":": ["- .5,.26 .5,.27", "- .5,.74 .5,.75"]
};

// How wide a character is, for numerals `wide` across.
function advance(c, wide, stroke) { return c === ":" ? stroke : c === "1" ? stroke + 4 : wide; }
function width(text, wide, stroke, gap) {
    var n = 0;
    for (var i = 0; i < text.length; ++i) n += advance(text.charAt(i), wide, stroke) + (i ? gap : 0);
    return n;
}

// The line on to b, rounded there with radius r toward c. Not arcTo: the phone's
// Qt (5.6) draws that wrong.
function corner(ctx, a, b, c, r) {
    var ab = apart(a, b), bc = apart(b, c);
    var ux = (a[0] - b[0]) / ab, uy = (a[1] - b[1]) / ab, vx = (c[0] - b[0]) / bc, vy = (c[1] - b[1]) / bc;
    var turn = Math.PI - Math.acos(Math.max(-1, Math.min(1, ux * vx + uy * vy)));
    var far = r * Math.tan(turn / 2), near = far - r * 4 / 3 * Math.tan(turn / 4);
    ctx.lineTo(b[0] + ux * far, b[1] + uy * far);
    ctx.bezierCurveTo(b[0] + ux * near, b[1] + uy * near, b[0] + vx * near, b[1] + vy * near, b[0] + vx * far, b[1] + vy * far);
}

function trace(ctx, line, x, y, w, h) {
    var part = line.split(" "), closed = part[0] === "o", pts = part.slice(1).map(function(s) { var a = s.split(","); return [x + a[0] * w, y + a[1] * h]; });
    if (closed) pts.push(pts[0]);
    ctx.beginPath();
    ctx.moveTo(pts[0][0], pts[0][1]);
    for (var i = 1; i < pts.length - 1; ++i) {
        var a = pts[i - 1], b = pts[i], c = pts[i + 1];
        var r = Math.min(w * 0.3, 0.5 * apart(a, b), 0.5 * apart(b, c));
        corner(ctx, a, b, c, r);
    }
    ctx.lineTo(pts[pts.length - 1][0], pts[pts.length - 1][1]);
}
function apart(a, b) { return Math.sqrt((a[0] - b[0]) * (a[0] - b[0]) + (a[1] - b[1]) * (a[1] - b[1])); }

// Colors as the panel should get them: it shows dark colors too light. Its blues jump
// from dark to medium at 14 to 20, so those between are dithered; from there they climb
// slowly (sending them darker turned aqua green and grays yellow on the phone). Grays
// (k) are sent as near-even red, green and blue.
var SEEN = "\n#ifdef GL_ES\nprecision highp float;\n#endif\n"
    + "varying vec2 qt_TexCoord0;\nuniform float qt_Opacity;\nuniform sampler2D source;\nuniform vec2 size;\n"
    + "float b2(vec2 a) { a = floor(a); return fract(a.x / 2.0 + a.y * a.y * 0.75); }\n"
    + "float bayer(vec2 a) { return b2(0.5 * a) * 0.25 + b2(a); }\n"
    + "void main() {\n"
    + "  vec3 c = clamp(texture2D(source, qt_TexCoord0).rgb, 0.0, 1.0);\n"
    + "  float hi = max(c.r, max(c.g, c.b)), lo = min(c.r, min(c.g, c.b));\n"
    + "  float k = smoothstep(-0.12, 0.0, c.b - max(c.r, c.g)) * (1.0 - smoothstep(0.18, 0.4, (hi - lo) / max(hi, 0.01))) * smoothstep(0.2, 0.5, hi);\n"
    + "  float v = c.b * 255.0, t = bayer(qt_TexCoord0 * size);\n"
    + "  float b = v <= 14.0 ? v : v < 140.0 ? floor(14.0 + (v - 14.0) / 21.0 + t) : 20.0 + (v - 140.0) * 235.0 / 115.0;\n"
    + "  b = mix(b, pow(max(c.r, c.g), 2.083) * 255.0, 0.8 * k);\n"
    + "  gl_FragColor = vec4(pow(c.r, 2.083), pow(c.g, 2.083), b / 255.0, 1.0) * qt_Opacity;\n"
    + "}\n";

// Lettering in the phone's front screen characters, each only as wide as it is.
function edges(glyph) {
    var all = 0;
    for (var y = 0; y < 8; ++y) all |= parseInt(glyph.substr(y * 2, 2), 16);
    if (!all) return [0, 3];
    var a = 0, b = 7;
    while (!(all & (128 >> a))) ++a;
    while (!(all & (128 >> b))) --b;
    return [a, b - a + 1];
}
function measure(text) {
    var n = 0;
    for (var i = 0; i < text.length; ++i) n += edges(Dots.glyph(text.charAt(i)))[1] + 1;
    return Math.max(0, n - 1);
}
// At most `lines` lines, each at most `room` dots wide.
function wrap(text, room, lines) {
    var out = [], line = "", words = text.split(" ");
    for (var i = 0; i < words.length; ++i) {
        var w = words[i];
        if (line !== "" && measure(line + " " + w) > room) { out.push(line); line = ""; }
        while (measure(w) > room) {
            var n = w.length - 1;
            while (n > 1 && measure(w.slice(0, n)) > room) --n;
            out.push(w.slice(0, n)); w = w.slice(n);
        }
        line += (line === "" ? "" : " ") + w;
    }
    if (line !== "") out.push(line);
    if (out.length > lines) {
        out = out.slice(0, lines);
        var last = out[lines - 1];
        while (last !== "" && measure(last + "...") > room) last = last.slice(0, -1);
        out[lines - 1] = last.replace(/ +$/, "") + "...";
    }
    return out;
}

var TAU = Math.PI * 2;
// The five stripes, as on the phone.
var STRIPES = ["#ff2020", "#ff7a10", "#ffd400", "#18c038", "#1890ff"];
// On the panel, orange and blue need more green, or they come out red and navy.
var PANEL = ["#ff2020", "#ffa600", "#ffd400", "#18c038", "#20ccff"];
function stripe(s, i) { return (s.panel ? PANEL : STRIPES)[i]; }

// The same "random" numbers every time, so that nothing jumps between paints.
function random(seed) { var s = seed; return function() { s = s * 16807 % 2147483647; return s / 2147483647; } }

// Text in the phone's front screen characters, kx by ky pixels a dot. align: 0
// left, 0.5 middle, 1 right.
function px(ctx, text, x, y, color, kx, ky, align) {
    kx = kx || 1; ky = ky || kx;
    x = Math.round(x - measure(text) * kx * (align || 0));
    ctx.fillStyle = color;
    for (var i = 0; i < text.length; ++i) {
        var g = Dots.glyph(text.charAt(i)), e = edges(g);
        for (var r = 0; r < 8; ++r) {
            var bits = parseInt(g.substr(r * 2, 2), 16);
            for (var a = 0; a < e[1]; ++a) {
                if (!(bits & (128 >> (a + e[0])))) continue;
                var b = a;
                while (b < e[1] && bits & (128 >> (b + e[0]))) ++b;
                ctx.fillRect(x + a * kx, y + r * ky, (b - a) * kx, ky);
                a = b;
            }
        }
        x += (e[1] + 1) * kx;
    }
}
function mid(ctx, text, x, y, color, kx, ky) { px(ctx, text, x, y, color, kx, ky, 0.5); }
function right(ctx, text, x, y, color, kx, ky) { px(ctx, text, x, y, color, kx, ky, 1); }
// One line, cut short with dots if it's too long.
function clip(text, room) {
    if (measure(text) <= room) return text;
    while (text !== "" && measure(text + "...") > room) text = text.slice(0, -1);
    return text.replace(/ +$/, "") + "...";
}
function lines(ctx, text, x, y, color, room, most, step) {
    var all = text === "" ? [] : wrap(text, room, most);
    for (var i = 0; i < all.length; ++i) px(ctx, all[i], x, y + i * (step || 11), color);
}

// A name or title as large as fits in room by high: one to three lines.
function fit(text, room, high, sizes) {
    sizes = sizes || [[4, 5], [3, 4], [2, 3], [2, 2]];
    var words = text.replace(/-/g, "- ").split(" ");
    for (var n = 0; n < sizes.length; ++n) {
        var k = sizes[n], out = [], line = "", wide = 0;
        for (var i = 0; i < words.length; ++i) {
            var next = line === "" ? words[i] : line + (/-$/.test(line) ? "" : " ") + words[i];
            if (line !== "" && measure(next) * k[0] > room) { out.push(line); line = words[i]; } else line = next;
        }
        out.push(line);
        for (i = 0; i < out.length; ++i) wide = Math.max(wide, measure(out[i]) * k[0]);
        if (wide <= room && out.length * (8 * k[1] + 3) - 3 <= high) return { lines: out, kx: k[0], ky: k[1] };
    }
    return null;
}
function name(ctx, text, x, y, room, high, color, align, sizes) {
    var f = fit(text, room, high, sizes), tall = high >= 51 ? 3 : 2;
    if (!f) f = { lines: wrap(text, room, 2), kx: 1, ky: high >= 24 ? tall : 1 };
    var step = 8 * f.ky + 3, top = Math.round(y - (f.lines.length * step - 3) / 2);
    for (var i = 0; i < f.lines.length; ++i) px(ctx, f.lines[i], x, top + i * step, color, f.kx, f.ky, align === undefined ? 0.5 : align);
}

// A gradient from y0 to y1; colors evenly apart, or [where, color].
function lin(ctx, y0, y1, colors) {
    var g = ctx.createLinearGradient(0, y0, 0, y1);
    for (var i = 0; i < colors.length; ++i) {
        var c = colors[i], pair = typeof c !== "string";
        g.addColorStop(pair ? c[0] : i / (colors.length - 1), pair ? c[1] : c);
    }
    return g;
}
function side(ctx, x0, x1, colors) {
    var g = ctx.createLinearGradient(x0, 0, x1, 0);
    for (var i = 0; i < colors.length; ++i) g.addColorStop(i / (colors.length - 1), colors[i]);
    return g;
}
// A soft spot of light; rgb as "255,255,255".
function blob(ctx, x, y, r, rgb, a, sx, sy) {
    ctx.save();
    ctx.translate(x, y); ctx.scale(sx || 1, sy || 1);
    var g = ctx.createRadialGradient(0, 0, 0, 0, 0, r);
    g.addColorStop(0, "rgba(" + rgb + "," + a + ")"); g.addColorStop(1, "rgba(" + rgb + ",0)");
    ctx.fillStyle = g; ctx.fillRect(-r, -r, 2 * r, 2 * r);
    ctx.restore();
}
function disc(ctx, x, y, r, color) { ctx.fillStyle = color; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.fill(); }
function ring(ctx, x, y, r, color, wide) { ctx.strokeStyle = color; ctx.lineWidth = wide || 1; ctx.beginPath(); ctx.arc(x, y, r, 0, TAU); ctx.stroke(); }
function oval(ctx, x, y, rx, ry, color) { ctx.save(); ctx.translate(x, y); ctx.scale(rx, ry); disc(ctx, 0, 0, 1, color); ctx.restore(); }
function rect(ctx, x, y, w, h, color) { ctx.fillStyle = color; ctx.fillRect(x, y, w, h); }
// A box with round corners, as a path.
function box(ctx, x, y, w, h, r) {
    var k = r * 0.4477;
    ctx.beginPath();
    ctx.moveTo(x + r, y); ctx.lineTo(x + w - r, y); ctx.bezierCurveTo(x + w - k, y, x + w, y + k, x + w, y + r);
    ctx.lineTo(x + w, y + h - r); ctx.bezierCurveTo(x + w, y + h - k, x + w - k, y + h, x + w - r, y + h);
    ctx.lineTo(x + r, y + h); ctx.bezierCurveTo(x + k, y + h, x, y + h - k, x, y + h - r);
    ctx.lineTo(x, y + r); ctx.bezierCurveTo(x, y + k, x + k, y, x + r, y);
    ctx.closePath();
}
function poly(ctx, pts, color) { ctx.fillStyle = color; path(ctx, pts); ctx.closePath(); ctx.fill(); }
function path(ctx, pts) { ctx.beginPath(); for (var i = 0; i < pts.length; ++i) if (i) ctx.lineTo(pts[i][0], pts[i][1]); else ctx.moveTo(pts[i][0], pts[i][1]); }

// Red-digit style numerals. ghost: the color of the parts that are off.
var SEG = { "0": "abcdef", "1": "bc", "2": "abged", "3": "abgcd", "4": "fgbc", "5": "afgcd", "6": "afgedc", "7": "abc", "8": "abcdefg", "9": "abcdfg" };
function segWidth(text, w, t) { var n = -t - 2; for (var i = 0; i < text.length; ++i) n += (text.charAt(i) === ":" ? t + 2 : w) + t + 2; return n; }
function seg(ctx, text, cx, y, w, h, t, color, ghost, colonOff) {
    var x = Math.round(cx - segWidth(text, w, t) / 2), m = h / 2, q = t / 2;
    for (var i = 0; i < text.length; ++i) {
        var c = text.charAt(i);
        if (c === ":") {
            rect(ctx, x + 1, Math.round(y + h * 0.27), t, t, colonOff ? ghost : color); rect(ctx, x + 1, Math.round(y + h * 0.65), t, t, colonOff ? ghost : color);
            x += 2 * t + 4; continue;
        }
        if (c === "%") {
            rect(ctx, x, y + h * 0.12, t + 1, t + 1, color); rect(ctx, x + w - t - 1, y + h * 0.88 - t - 1, t + 1, t + 1, color);
            ctx.lineWidth = t * 0.8; ctx.strokeStyle = color; path(ctx, [[x + w - 1, y + 1], [x + 1, y + h - 1]]); ctx.stroke();
            x += w + t + 2; continue;
        }
        var parts = { a: [1, 0, 0], g: [1, 0, m - q], d: [1, 0, h - t], f: [0, 0, 0], b: [0, w - t, 0], e: [0, 0, m], c: [0, w - t, m] };
        for (var pass = 0; pass < 2; ++pass)
            for (var k in parts) {
                var on = (SEG[c] || "").indexOf(k) >= 0, p = parts[k], ox = x + p[1], oy = y + p[2], L = p[0] ? w : m;
                if (on !== (pass === 1) || !on && !ghost) continue;
                poly(ctx, p[0] ? [[ox + q + 0.5, oy + q], [ox + t, oy], [ox + L - t, oy], [ox + L - q - 0.5, oy + q], [ox + L - t, oy + t], [ox + t, oy + t]]
                               : [[ox + q, oy + q * 0.6 + 0.5], [ox + t, oy + t * 0.8], [ox + t, oy + L - t * 0.6], [ox + q, oy + L - 0.5], [ox, oy + L - t * 0.6], [ox, oy + t * 0.8]], on ? color : ghost);
            }
        x += w + t + 2;
    }
}

// Rounded numerals; back: an edge around them, or none.
function numerals(ctx, text, cx, y, w, h, t, color, back) {
    var gap = 3, x0 = Math.round(cx - width(text, w, t, gap) / 2);
    ctx.lineCap = "round"; ctx.lineJoin = "round";
    for (var pass = back ? 0 : 1; pass < 2; ++pass) {
        var x = x0;
        ctx.lineWidth = pass ? t : t + 3; ctx.strokeStyle = pass ? color : back;
        for (var i = 0; i < text.length; ++i) {
            var c = text.charAt(i), a = advance(c, w, t), all = STROKES[c] || [];
            for (var n = 0; n < all.length; ++n) { trace(ctx, all[n], x + t / 2, y + t / 2, a - t, h - t); ctx.stroke(); }
            x += a + gap;
        }
    }
    ctx.lineCap = "butt"; ctx.lineJoin = "miter";
}

// The phone's own wide lettering. size is its height in pixels; edge: a color
// around it, wide pixels wide. x, y: its middle (or its left or right end).
var WIDE = "Microgramma Becker Med Extd", BOLD = "Microgramma Becker Bold Extd", PLAIN = "Sail Sans Pro";
function font(ctx, family, size, style) { ctx.font = (style ? style + " " : "") + Math.max(1, Math.round(size)) + 'px "' + family + '"'; }
function face(ctx, text, x, y, size, color, o) {
    o = o || {};
    font(ctx, o.family || BOLD, size, o.style);
    ctx.textAlign = o.align || "center"; ctx.textBaseline = "alphabetic";
    y += size * (o.drop === undefined ? 0.36 : o.drop);
    if (o.edge) { ctx.lineJoin = "round"; ctx.lineWidth = o.wide || 3; ctx.strokeStyle = o.edge; ctx.strokeText(text, x, y); }
    if (o.heavy) { ctx.lineJoin = "round"; ctx.lineWidth = size * o.heavy; ctx.strokeStyle = color; ctx.strokeText(text, x, y); }
    ctx.fillStyle = color; ctx.fillText(text, x, y);
}
function faceWidth(ctx, text, size, o) { font(ctx, o && o.family || BOLD, size, o && o.style); return ctx.measureText(text).width; }
// The largest size up to `size` at which text is at most room wide.
function shrink(ctx, text, room, size, o) { while (size > 8 && faceWidth(ctx, text, size, o) > room) --size; return size; }
// A title in up to `most` lines, as large as fits in room by high. Falls back to
// the small characters, for text too long or not in the font.
function title(ctx, text, x, y, room, high, size, color, o) {
    o = o || {};
    var words = text.split(" "), at = o.align === "left" ? 0 : 0.5;
    if (/^[\x20-\x7e]+$/.test(text))
        for (var z = size; z >= 12; --z) {
            var out = [], line = "", wide = 0, i;
            for (i = 0; i < words.length; ++i) {
                var next = line === "" ? words[i] : line + " " + words[i];
                if (line !== "" && faceWidth(ctx, next, z, o) > room) { out.push(line); line = words[i]; } else line = next;
            }
            out.push(line);
            for (i = 0; i < out.length; ++i) wide = Math.max(wide, faceWidth(ctx, out[i], z, o));
            var step = Math.round(z * 1.12);
            if (wide > room || out.length * step > high || out.length > (o.most || 2)) continue;
            for (i = 0; i < out.length; ++i) face(ctx, out[i], x, Math.round(y + (i - (out.length - 1) / 2) * step), z, color, o);
            return;
        }
    var spots = o.edge ? [[-1, 0], [1, 0], [0, -1], [0, 1], [1, 1]] : [];
    for (var k = 0; k < spots.length; ++k) name(ctx, Dots.plain(text), x + spots[k][0], y + spots[k][1], room, high, o.edge, at, [[2, 2]]);
    name(ctx, Dots.plain(text), x, y, room, high, o.flat || color, at, [[2, 2]]);
}

function bars(ctx, s, x, y, on, off) { for (var i = 0; i < 5; ++i) { var h = 2 + Math.floor(i * 1.5); rect(ctx, x + i * 4, y + 8 - h, 3, h, i < s.bars ? on : off); } }
function clock(s) { return s.time + (s.ampm ? " " + s.ampm : ""); }
// A level for the i-th of several bars: made up, the phone doesn't tell how loud it is.
function level(s, i) { return 0.3 + 0.7 * Math.abs(Math.sin(s.tick / 3.1 + i * 1.7) * Math.cos(s.tick / 4.7 + i * 0.9)); }
function progress(ctx, s, x, y, w, h, on, off) { if (!s.length) return; rect(ctx, x, y, w, h, off); rect(ctx, x, y, w * s.done, h, on); }
function ends(ctx, s, y, color, x0, x1) { px(ctx, s.played, x0 === undefined ? 5 : x0, y, color); if (s.length) right(ctx, s.length, x1 || 123, y, color); }
function power(s) { return s.low ? "LOW BATTERY" : s.battery < 100 ? "CHARGING" : "CHARGED"; }
// Who a message is from, two dots thick, and how many more are waiting.
function sender(ctx, s, x, y, room, color, extra) {
    var n = s.more ? "+" + s.more : "", w = n ? measure(n) + 6 : 0;
    if (n) right(ctx, n, x + room, y + 4, extra || color);
    if (measure(s.who) * 2 <= room - w) px(ctx, s.who, x, y, color, 2);
    else px(ctx, clip(s.who, room - w), x, y, color, 1, 2);
}
// The numerals with their left edge at x, narrower for a long time.
function little(ctx, text, x, y, color, back, t) { var w = text.length > 4 ? 14 : 16; t = t || 4; numerals(ctx, text, x + width(text, w, t, 3) / 2, y, w, 21, t, color, back); }
// "DEC 23", without the day of the week.
function short(date) { return date.split(" ").slice(1).join(" "); }
function plain(text) { return Dots.plain(text); }
// The alarm clock shown while an alarm is set, if one is.
function mark(ctx, s, x, y, color) {
    if (!s.armed) return;
    var all = Dots.markRuns("clock");
    ctx.fillStyle = color;
    for (var i = 0; i < all.length; ++i) ctx.fillRect(x + all[i][0], y + all[i][1], all[i][2], 1);
}
