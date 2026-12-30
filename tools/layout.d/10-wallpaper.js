// ---------- wallpaper
// The dynamic one. install.d/25-wallpapers.sh then puts back your own choice
// when Lunaria was already installed.
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    allDesktops[i].wallpaperPlugin = "org.lunaria.dynamic";
}
