// Text of times, countdowns and time zones.
.pragma library

// hourFormat: 0 the system's region, 1 12 hours, 2 24 hours
function timeFormat(locale, shortFormat, hourFormat, seconds) {
    let f = hourFormat === 1 ? "h:mm AP" : hourFormat === 2 ? "HH:mm" : locale.timeFormat(shortFormat).replace(/.ss?/, "");
    if (seconds && f.indexOf("s") < 0) f = f.replace(/mm/, "mm:ss");
    return f;
}

// 83000 -> "1:23", 3683000 -> "1:01:23"; the last second counts until it ends
function countdown(ms) {
    const s = Math.max(0, Math.ceil(ms / 1000));
    const h = Math.floor(s / 3600);
    const m = Math.floor(s / 60) % 60;
    const pad = (n) => (n < 10 ? "0" : "") + n;
    return (h > 0 ? h + ":" + pad(m) : m) + ":" + pad(s % 60);
}

// a length in words, for the notification: "1 h 30 min", "45 s"
function duration(ms) {
    const s = Math.round(ms / 1000);
    const parts = [];
    if (s >= 3600) parts.push(Math.floor(s / 3600) + " h");
    if (Math.floor(s / 60) % 60) parts.push(Math.floor(s / 60) % 60 + " min");
    if (s % 60) parts.push(s % 60 + " s");
    return parts.join(" ");
}

// "America/Argentina/Buenos_Aires" -> "Buenos Aires"; "" when the zone has no city
function city(zone) {
    if (zone.indexOf("/") < 0 || zone.indexOf("Etc/") === 0) return "";
    return zone.split("/").pop().replace(/_/g, " ");
}

// the whole days between two dates, whatever their times
function dayGap(from, to) {
    return Math.round((Date.UTC(to.getFullYear(), to.getMonth(), to.getDate())
                     - Date.UTC(from.getFullYear(), from.getMonth(), from.getDate())) / 86400000);
}

const SMALL = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
    "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"];
const TENS = ["", "", "twenty", "thirty", "forty", "fifty"];

// the "text" clock style, as in lockscreen/Clock.qml
function words(d) {
    const m = d.getMinutes();
    const minutes = m === 0 ? "o'clock" : m < 10 ? "oh " + SMALL[m] : m < 20 ? SMALL[m]
        : TENS[Math.floor(m / 10)] + (m % 10 ? "-" + SMALL[m % 10] : "");
    return SMALL[d.getHours() % 12] + " " + minutes;
}
