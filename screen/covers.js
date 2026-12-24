.pragma library
// Redraws a cover's pixels for the front screen.

var BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
var C64 = [[0, 0, 0], [255, 255, 255], [159, 78, 68], [106, 191, 198], [160, 87, 163], [92, 171, 94], [80, 69, 155], [201, 212, 135],
           [161, 104, 60], [109, 84, 18], [203, 126, 117], [98, 98, 98], [137, 137, 137], [154, 226, 155], [136, 126, 203], [173, 173, 173]];

// The value to send so that the front screen shows v; t (0 to 1) spreads the
// blue, which has only a few steps between dark and bright.
function toPanel(v) { return Math.round(255 * Math.pow(v / 255, 1 / 0.48)); }
function toPanelBlue(v, t) {
    if (v <= 14) return Math.round(v);
    if (v < 140) return Math.floor(14 + (v - 14) / 21 + t);
    return Math.round(20 + (v - 140) * 235 / 115);
}

function nearest(r, g, b) {
    var best = 0, far = Infinity;
    for (var i = 0; i < 16; ++i) {
        var c = C64[i], x = r - c[0], y = g - c[1], z = b - c[2], d = x * x + y * y + z * z;
        if (d < far) { far = d; best = i; }
    }
    return C64[best];
}

// Grays are sent as near-even red, green and blue, as in SEEN (sketch.js).
function blueFor(r, g, b, t) {
    function ease(from, to, v) { v = Math.max(0, Math.min(1, (v - from) / (to - from))); return v * v * (3 - 2 * v); }
    var top = Math.max(r, g), hi = Math.max(top, b), lo = Math.min(r, g, b), blue = toPanelBlue(b, t);
    var gray = 0.8 * ease(-31, 0, b - top) * (1 - ease(0.18, 0.4, (hi - lo) / Math.max(hi, 1))) * ease(51, 128, hi);
    return Math.round(blue + (toPanel(top) - blue) * gray);
}

// data: RGBA, n by n. two: the dark and light colors for "two", already as sent.
function recolor(data, n, look, onPanel, two) {
    var tone = [];
    for (var v = 0; v < 256; ++v) tone.push(onPanel ? toPanel(v) : v);
    for (var y = 0, i = 0; y < n; ++y)
        for (var x = 0; x < n; ++x, i += 4) {
            var t = BAYER[y % 4 * 4 + x % 4], r = data[i], g = data[i + 1], b = data[i + 2], c;
            if (look === "two") {
                c = 0.3 * r + 0.59 * g + 0.11 * b > (t + 0.5) * 13 ? two[1] : two[0];
                data[i] = c[0]; data[i + 1] = c[1]; data[i + 2] = c[2];
            } else {
                if (look === "c64") {
                    var k = (t / 15 - 0.5) * 60;
                    c = nearest(r + k, g + k, b + k);
                    r = c[0]; g = c[1]; b = c[2];
                }
                data[i] = tone[r]; data[i + 1] = tone[g]; data[i + 2] = onPanel ? blueFor(r, g, b, t / 16) : b;
            }
            data[i + 3] = 255;
        }
}

// The middle square of a w by h picture, as n by n; each dot averages nine.
function shrink(from, w, h, to, n) {
    var side = Math.min(w, h), left = (w - side) / 2, top = (h - side) / 2, step = side / n;
    for (var y = 0, o = 0; y < n; ++y)
        for (var x = 0; x < n; ++x, o += 4) {
            var r = 0, g = 0, b = 0;
            for (var k = 0; k < 9; ++k) {
                var i = 4 * (Math.floor(top + (y + (Math.floor(k / 3) + 0.5) / 3) * step) * w + Math.floor(left + (x + (k % 3 + 0.5) / 3) * step));
                r += from[i]; g += from[i + 1]; b += from[i + 2];
            }
            to[o] = Math.round(r / 9); to[o + 1] = Math.round(g / 9); to[o + 2] = Math.round(b / 9); to[o + 3] = 255;
        }
}

// The app's stand-in cover: slanted stripes.
function sample(to, n) {
    var colors = [[235, 48, 32], [255, 138, 0], [245, 200, 0], [32, 184, 64], [32, 144, 240]];
    for (var y = 0, o = 0; y < n; ++y)
        for (var x = 0; x < n; ++x, o += 4) {
            var c = colors[Math.floor((x + y) * 4 / n) % 5];
            to[o] = c[0]; to[o + 1] = c[1]; to[o + 2] = c[2]; to[o + 3] = 255;
        }
}
