// Helpers for Open-Meteo data: WMO weather codes, local times of a city.
.pragma library

// WMO code -> [day label, night label, kind, day icon, night icon]
const CODES = {
    0:  ["Sunny", "Clear", "clear", "weather-clear", "weather-clear-night"],
    1:  ["Mostly Sunny", "Mostly Clear", "clear", "weather-few-clouds", "weather-few-clouds-night"],
    2:  ["Partly Sunny", "Partly Cloudy", "partly", "weather-few-clouds", "weather-few-clouds-night"],
    3:  ["Cloudy", "Cloudy", "cloudy", "weather-overcast", "weather-overcast"],
    45: ["Fog", "Fog", "fog", "weather-fog", "weather-fog"],
    48: ["Icy Fog", "Icy Fog", "fog", "weather-fog", "weather-fog"],
    51: ["Light Drizzle", "Light Drizzle", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    53: ["Drizzle", "Drizzle", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    55: ["Heavy Drizzle", "Heavy Drizzle", "rain", "weather-showers", "weather-showers-night"],
    56: ["Freezing Drizzle", "Freezing Drizzle", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    57: ["Freezing Drizzle", "Freezing Drizzle", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    61: ["Light Rain", "Light Rain", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    63: ["Rain", "Rain", "rain", "weather-showers", "weather-showers-night"],
    65: ["Heavy Rain", "Heavy Rain", "rain", "weather-showers", "weather-showers-night"],
    66: ["Freezing Rain", "Freezing Rain", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    67: ["Freezing Rain", "Freezing Rain", "rain", "weather-freezing-rain", "weather-freezing-rain"],
    71: ["Light Snow", "Light Snow", "snow", "weather-snow-scattered", "weather-snow-scattered-night"],
    73: ["Snow", "Snow", "snow", "weather-snow", "weather-snow"],
    75: ["Heavy Snow", "Heavy Snow", "snow", "weather-snow", "weather-snow"],
    77: ["Snow Grains", "Snow Grains", "snow", "weather-snow", "weather-snow"],
    80: ["Showers", "Showers", "rain", "weather-showers-scattered", "weather-showers-scattered-night"],
    81: ["Showers", "Showers", "rain", "weather-showers", "weather-showers-night"],
    82: ["Heavy Showers", "Heavy Showers", "rain", "weather-showers", "weather-showers-night"],
    85: ["Snow Showers", "Snow Showers", "snow", "weather-snow-scattered", "weather-snow-scattered-night"],
    86: ["Snow Showers", "Snow Showers", "snow", "weather-snow", "weather-snow"],
    95: ["Thunderstorm", "Thunderstorm", "storm", "weather-storm", "weather-storm-night"],
    96: ["Thunderstorm", "Thunderstorm", "storm", "weather-storm", "weather-storm-night"],
    99: ["Thunderstorm", "Thunderstorm", "storm", "weather-storm", "weather-storm-night"]
};

function info(code) {
    return CODES[code] || CODES[3];
}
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
const WEEKDAYS = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
function weekday(ms, offset) { return WEEKDAYS[wall(ms, offset).getUTCDay()]; }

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
