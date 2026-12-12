// Removes the system tray (app indicators such as RustDesk) completely; notifications get their own small applet in the top bar.
var has = false;
panels().forEach(function (p) {
    p.widgetIds.forEach(function (id) {
        var w = p.widgetById(id);
        if (w.type === "org.kde.plasma.systemtray") w.remove();
        if (w.type === "org.kde.plasma.notifications") has = true;
    });
});
if (!has) {
    panels().forEach(function (p) {
        if (p.location === "top") p.addWidget("org.kde.plasma.notifications");
    });
}
