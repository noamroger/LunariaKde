.pragma library
// Which picture to show, from the time and the height of the sun.
// Times are minutes after midnight, local time. Tested by tools/check-sun.js.

var DAY = 1440;
function mod(x) { return ((x % DAY) + DAY) % DAY; }

// {sunrise, sunset} on that date, or {always: "day" | "night"} near the poles
function times(date, latitude, longitude) {
    var rad = Math.PI / 180;
    var n = Math.floor((Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) - Date.UTC(date.getFullYear(), 0, 0)) / 86400000);
    var g = 2 * Math.PI / 365 * (n - 1 + 0.5);
    // equation of time (minutes) and declination of the sun (NOAA formulas)
    var eq = 229.18 * (0.000075 + 0.001868 * Math.cos(g) - 0.032077 * Math.sin(g)
                       - 0.014615 * Math.cos(2 * g) - 0.040849 * Math.sin(2 * g));
    var decl = 0.006918 - 0.399912 * Math.cos(g) + 0.070257 * Math.sin(g) - 0.006758 * Math.cos(2 * g)
             + 0.000907 * Math.sin(2 * g) - 0.002697 * Math.cos(3 * g) + 0.00148 * Math.sin(3 * g);
    var lat = latitude * rad;
    var cos = Math.cos(90.833 * rad) / (Math.cos(lat) * Math.cos(decl)) - Math.tan(lat) * Math.tan(decl);
    if (cos <= -1) return { always: "day" };
    if (cos >= 1) return { always: "night" };
    var half = Math.acos(cos) / rad * 4;
    var noon = 720 - 4 * longitude - eq - date.getTimezoneOffset();
    return { sunrise: mod(noon - half), sunset: mod(noon + half) };
}

// {from, to, mix}: picture "to" drawn over picture "from" with the opacity mix.
// The evening sky builds up before sunset and turns to night after it, the
// morning goes straight from night to day.
function moment(now, sun) {
    if (sun.always) return { from: sun.always, to: sun.always, mix: 0 };
    var day = mod(sun.sunset - sun.sunrise);
    var k = Math.min(1, day / 240, (DAY - day) / 240);     // very short days or nights
    var steps = [[-45, 30, "night", "day"], [day / k - 75, day / k - 20, "day", "evening"],
                 [day / k + 20, day / k + 75, "evening", "night"]];
    var t = mod(now - sun.sunrise + 45 * k) / k - 45;      // since the first light, in stretched minutes
    var last = "night";
    for (var i = 0; i < steps.length; i++) {
        var s = steps[i];
        if (t < s[0]) break;
        if (t < s[1]) {
            var x = (t - s[0]) / (s[1] - s[0]);
            return { from: s[2], to: s[3], mix: x * x * (3 - 2 * x) };
        }
        last = s[3];
    }
    return { from: last, to: last, mix: 0 };
}

function current(date, place, hours) {
    var sun = hours || place.latitude > 90
        ? { sunrise: hours ? hours.sunrise : 450, sunset: hours ? hours.sunset : 1170 }
        : times(date, place.latitude, place.longitude);
    return moment(date.getHours() * 60 + date.getMinutes() + date.getSeconds() / 60, sun);
}
