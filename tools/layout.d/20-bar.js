// ---------- taskbar
var bar = new Panel;
bar.location = "bottom";
bar.height = Math.round(gridUnit * 2.8);
bar.floating = true;
bar.hiding = "none";
try { bar.lengthMode = "fill"; } catch (e) {}

// keeps the first and last items centred in the bar's rounded ends,
// floating or docked
if (has("org.lunaria.edgespacer")) {
    bar.addWidget("org.lunaria.edgespacer");
}
