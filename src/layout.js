var top = new Panel;
top.location = "top";
top.height = 28;
top.addWidget("org.kde.plasma.panelspacer");
top.addWidget("org.felucca.controlcentre");
top.addWidget("org.kde.plasma.digitalclock");
top.addWidget("org.kde.plasma.notifications");

var dock = new Panel;
dock.location = "bottom";
dock.height = 58;
dock.hiding = "windowscover";
var menu = dock.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("icon", "/usr/share/felucca/launcher.svg");
var tasks = dock.addWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", ["preferred://filemanager", "preferred://browser", "applications:org.kde.konsole.desktop", "applications:systemsettings.desktop"]);
dock.addWidget("org.kde.plasma.panelspacer");
dock.addWidget("org.kde.plasma.trash");

var all = desktopsForActivity(currentActivity());
for (var i = 0; i < all.length; i++) {
    all[i].wallpaperPlugin = "org.kde.image";
    all[i].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    all[i].writeConfig("Image", "file:///usr/share/wallpapers/Felucca-Coral/");
}
