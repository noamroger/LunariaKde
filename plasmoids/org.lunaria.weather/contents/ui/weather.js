// Helpers for Open-Meteo data: WMO weather codes, local times of a city.
.pragma library

// WMO code -> [day label, night label, kind, day icon, night icon]
const CODES = {
    0:  [QT_TR_NOOP("Sunny"), QT_TR_NOOP("Clear"), "clear", "weather-clear", "weather-clear-night"],
    1:  [QT_TR_NOOP("Mostly Sunny"), QT_TR_NOOP("Mostly Clear"), "clear", "weather-few-clouds", "weather-few-clouds-night"],
    2:  [QT_TR_NOOP("Partly Sunny"), QT_TR_NOOP("Partly Cloudy"), "partly", "weather-few-clouds", "weather-few-clouds-night"],
    3:  [QT_TR_NOOP("Cloudy"), "Cloudy", "cloudy", "weather-overcast", "weather-overcast"],
    45: [QT_TR_NOOP("Fog"), "Fog", "fog", "weather-fog", "weather-fog"],
    48: [QT_TR_NOOP("Icy Fog"), "Icy Fog", "fog", "weather-fog", "weather-fog"],
    51: [QT_TR_NOOP("Light Drizzle"), "Light Drizzle", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    53: [QT_TR_NOOP("Drizzle"), "Drizzle", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    55: [QT_TR_NOOP("Heavy Drizzle"), "Heavy Drizzle", "rain", "weather-showers", "weather-showers-night"],
    56: [QT_TR_NOOP("Freezing Drizzle"), "Freezing Drizzle", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    57: [QT_TR_NOOP("Freezing Drizzle"), "Freezing Drizzle", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    61: [QT_TR_NOOP("Light Rain"), "Light Rain", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    63: [QT_TR_NOOP("Rain"), "Rain", "rain", "weather-showers", "weather-showers-night"],
    65: [QT_TR_NOOP("Heavy Rain"), "Heavy Rain", "rain", "weather-showers", "weather-showers-night"],
    66: [QT_TR_NOOP("Freezing Rain"), "Freezing Rain", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    67: [QT_TR_NOOP("Freezing Rain"), "Freezing Rain", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    71: [QT_TR_NOOP("Light Snow"), "Light Snow", "snow", "weather-snow-scattered", "weather-snow-scattered-night"],
    73: [QT_TR_NOOP("Snow"), "Snow", "snow", "weather-snow", "weather-snow"],
    75: [QT_TR_NOOP("Heavy Snow"), "Heavy Snow", "snow", "weather-snow", "weather-snow"],
    77: [QT_TR_NOOP("Snow Grains"), "Snow Grains", "snow", "weather-snow", "weather-snow"],
    80: [QT_TR_NOOP("Showers"), "Showers", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    81: [QT_TR_NOOP("Showers"), "Showers", "rain", "weather-showers", "weather-showers-night"],
    82: [QT_TR_NOOP("Heavy Showers"), "Heavy Showers", "rain", "weather-showers", "weather-showers-night"],
    85: [QT_TR_NOOP("Snow Showers"), "Snow Showers", "snow", "weather-snow-scattered", "weather-snow-scattered-night"],
    86: [QT_TR_NOOP("Snow Showers"), "Snow Showers", "snow", "weather-snow", "weather-snow"],
    95: [QT_TR_NOOP("Thunderstorm"), "Thunderstorm", "storm", "weather-storm", "weather-storm-night"],
    96: [QT_TR_NOOP("Thunderstorm"), "Thunderstorm", "storm", "weather-storm", "weather-storm-night"],
    99: [QT_TR_NOOP("Thunderstorm"), "Thunderstorm", "storm", "weather-storm", "weather-storm-night"]
};

function info(code) {
    return CODES[code] || CODES[3];
}
// in English: the caller translates it with i18n()
function label(code, isDay) { return info(code)[isDay ? 0 : 1]; }
function kind(code) { return info(code)[2]; }
function icon(code, isDay) { return info(code)[isDay ? 3 : 4]; }

// "2026-12-04T13:00" is a local time of the city: turn it into a real instant
function instant(text, offset) {
    const parts = text.split("T");
    const d = parts[0].split("-").map(Number);
    const t = (parts[1] || "00:00").split(":").map(Number);
    return Date.UTC(d[0], d[1] - 1, d[2], t[0], t[1]) - offset * 1000;
}

// wall clock of the city at an instant, as a Date read with getUTC*()
function wall(ms, offset) { return new Date(ms + offset * 1000); }

function pad(n) { return (n < 10 ? "0" : "") + n; }
function clock(ms, offset) {
    const d = wall(ms, offset);
    return d.getUTCHours() + ":" + pad(d.getUTCMinutes());
}
function hour(ms, offset) { return pad(wall(ms, offset).getUTCHours()); }
function dayMonth(ms, offset) {
    const d = wall(ms, offset);
    return pad(d.getUTCDate()) + "/" + pad(d.getUTCMonth() + 1);
}
function weekday(ms, offset) { return wall(ms, offset).getUTCDay(); }

// Open-Meteo answer -> what the widget shows
function parse(j) {
    const off = j.utc_offset_seconds || 0;
    const c = j.current;
    const r = {
        offset: off,
        temp: c.temperature_2m,
        feels: c.apparent_temperature,
        code: c.weather_code,
        isDay: c.is_day === 1,
        daily: [],
        hourly: [],
        sunrise: [],
        sunset: []
    };
    const d = j.daily;
    for (let i = 0; i < d.time.length; i++) {
        r.daily.push({
            time: instant(d.time[i], off),
            code: d.weather_code[i],
            min: d.temperature_2m_min[i],
            max: d.temperature_2m_max[i]
        });
        if (d.sunrise[i]) r.sunrise.push(instant(d.sunrise[i], off));
        if (d.sunset[i]) r.sunset.push(instant(d.sunset[i], off));
    }
    const h = j.hourly;
    for (let i = 0; i < h.time.length; i++) {
        r.hourly.push({
            time: instant(h.time[i], off),
            temp: h.temperature_2m[i],
            code: h.weather_code[i],
            isDay: h.is_day[i] === 1
        });
    }
    r.high = r.daily.length ? r.daily[0].max : r.temp;
    r.low = r.daily.length ? r.daily[0].min : r.temp;
    return r;
}

// the hours from the current one on
function nextHours(r, now, count) {
    if (!r) return [];
    let i = 0;
    while (i < r.hourly.length - 1 && r.hourly[i].time + 3600000 <= now) i++;
    return r.hourly.slice(i, i + count);
}

// next sunrise or sunset after now
function next(list, now) {
    for (let i = 0; i < list.length; i++) {
        if (list[i] > now) return list[i];
    }
    return list.length ? list[list.length - 1] : 0;
}

function countdown(ms) {
    const m = Math.max(0, Math.round(ms / 60000));
    const h = Math.floor(m / 60);
    return h > 0 ? h + " h " + (m % 60) + " min" : (m % 60) + " min";
}

function deg(v) { return Math.round(v) + "°"; }
