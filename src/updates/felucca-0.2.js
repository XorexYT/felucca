// Runs once for people upgrading from 0.1: new Control Centre, quieter tray, no Nile wallpaper.
panels().forEach(function (panel) {
    if (panel.location !== "top") return;
    var has = false, tray = null, clock = null;
    panel.widgetIds.forEach(function (id) {
        var w = panel.widgetById(id);
        if (w.type === "org.felucca.controlcentre") has = true;
        if (w.type === "org.kde.plasma.systemtray") tray = w;
        if (w.type === "org.kde.plasma.digitalclock") clock = w;
    });
    if (!has) {
        if (clock) clock.remove();
        panel.addWidget("org.felucca.controlcentre");
        panel.addWidget("org.kde.plasma.digitalclock");
    }
    if (tray) {
        var sys = desktopById(tray.readConfig("SystrayContainmentId"));
        if (sys) {
            sys.currentConfigGroup = ["General"];
            sys.writeConfig("hiddenItems", ["org.kde.plasma.volume", "org.kde.plasma.networkmanagement", "org.kde.plasma.bluetooth", "org.kde.plasma.battery"]);
        }
    }
});
desktops().forEach(function (d) {
    d.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    if (String(d.readConfig("Image")).indexOf("Felucca-Nile") >= 0)
        d.writeConfig("Image", "file:///usr/share/wallpapers/Felucca-Coral/");
});
