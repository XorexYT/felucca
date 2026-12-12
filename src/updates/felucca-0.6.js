// Moves the tray from the top bar to the dock; the Control Centre covers Wi-Fi, volume, battery and keyboard.
var topPanel = null, dockPanel = null;
panels().forEach(function (p) {
    if (p.location === "top") topPanel = p;
    if (p.location === "bottom") dockPanel = p;
});
if (topPanel && dockPanel) {
    var oldTray = null, trash = null;
    topPanel.widgetIds.forEach(function (id) {
        var w = topPanel.widgetById(id);
        if (w.type === "org.kde.plasma.systemtray") oldTray = w;
    });
    dockPanel.widgetIds.forEach(function (id) {
        var w = dockPanel.widgetById(id);
        if (w.type === "org.kde.plasma.trash") trash = w;
    });
    if (oldTray) {
        oldTray.remove();
        if (trash) trash.remove();
        var tray = dockPanel.addWidget("org.kde.plasma.systemtray");
        var sys = desktopById(tray.readConfig("SystrayContainmentId"));
        if (sys) {
            sys.currentConfigGroup = ["General"];
            sys.writeConfig("hiddenItems", ["org.kde.plasma.volume", "org.kde.plasma.networkmanagement", "org.kde.plasma.bluetooth", "org.kde.plasma.battery", "org.kde.plasma.keyboardlayout", "org.kde.plasma.clipboard", "org.kde.plasma.mediacontroller", "org.kde.kscreen", "org.kde.plasma.manage-inputmethod", "org.kde.plasma.devicenotifier"]);
        }
        dockPanel.addWidget("org.kde.plasma.trash");
    }
}
