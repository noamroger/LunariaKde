.pragma library
// Shared by the logout screens of every monitor: a key or a click on one of
// them stops the countdown of all.
var callbacks = [];

function onStop(callback) { callbacks.push(callback); }

function stop() { callbacks.forEach(c => { if (c) { c(); } }); }
