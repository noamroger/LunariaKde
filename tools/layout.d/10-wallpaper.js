// ---------- wallpaper
// "data" matters: without it userDataPath() is the home folder. A wallpaper
// that does not exist can leave Plasma waiting for it forever, with a black
// desktop and no bar.
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.wallpaperPlugin = "org.kde.image";
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    d.writeConfig("Image", "file://" + userDataPath("data") + "/wallpapers/@WALLPAPER@");
}
