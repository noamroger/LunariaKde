// The time in words, for the "text" clock of the lock screen, the login screen
// and the bar. In code and not in translations/: each language counts in its own
// way, and the login screen has no translations.
.pragma library

const EN = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
    "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"];
const EN_TENS = ["", "", "twenty", "thirty", "forty", "fifty"];

// feminine: they count hours and minutes
const FR = ["", "une", "deux", "trois", "quatre", "cinq", "six", "sept", "huit", "neuf", "dix", "onze", "douze",
    "treize", "quatorze", "quinze", "seize", "dix-sept", "dix-huit", "dix-neuf"];
const FR_TENS = ["", "", "vingt", "trente", "quarante", "cinquante"];
function french(n) {
    const unit = n % 10;
    return n < 20 ? FR[n] : FR_TENS[Math.floor(n / 10)] + (unit === 0 ? "" : unit === 1 ? " et une" : "-" + FR[unit]);
}

// language: (hour, minute) => [first line, second line]
const LANGUAGES = {
    en: (h, m) => [EN[h % 12],
        m === 0 ? "o'clock" : m < 10 ? "oh " + EN[m] : m < 20 ? EN[m]
        : EN_TENS[Math.floor(m / 10)] + (m % 10 ? "-" + EN[m % 10] : "")],
    fr: (h, m) => [h === 0 ? "minuit" : h === 12 ? "midi" : french(h) + (h === 1 ? " heure" : " heures"),
        m === 0 ? "pile" : french(m)]
};

// time(date, "fr_FR") -> ["seize heures", "trente-deux"]; English when the language is not above
function time(date, locale) {
    return (LANGUAGES[String(locale).slice(0, 2)] || LANGUAGES.en)(date.getHours(), date.getMinutes());
}
