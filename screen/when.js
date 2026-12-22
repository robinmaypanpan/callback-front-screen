.pragma library
// The clock and date, as the front screen writes them.

var DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
var MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];

function two(n) { return (n < 10 ? "0" : "") + n; }

// zero: "show", "hide", or anything else for the usual: 09:12 on a 24-hour
// clock, 9:12 on a 12-hour one.
function zeroShown(zero, isTwelve) { return zero === "show" || (zero !== "hide" && !isTwelve); }

function time(date, isTwelve, zero) {
    var h = date.getHours();
    if (isTwelve) h = h % 12 || 12;
    return (zeroShown(zero, isTwelve) ? two(h) : h) + ":" + two(date.getMinutes());
}

function ampm(date, isTwelve) { return !isTwelve ? "" : date.getHours() < 12 ? "AM" : "PM"; }

// order: "month" for TUE DEC 22, anything else for TUE 22 DEC.
function day(date, order) {
    var d = two(date.getDate()), m = MONTHS[date.getMonth()];
    return DAYS[date.getDay()] + " " + (order === "month" ? m + " " + d : d + " " + m);
}

// A track's length or position: 3:52, or 1:03:52.
function length(s) {
    var h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60;
    return (h ? h + ":" + two(m) : m) + ":" + two(Math.floor(s) % 60);
}
