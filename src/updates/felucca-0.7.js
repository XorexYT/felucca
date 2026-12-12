// Keeps app indicators (RustDesk, IBus, updates...) out of the bars; the tray keeps notifications.
panels().forEach(function (p) {
    p.widgetIds.forEach(function (id) {
        var w = p.widgetById(id);
        if (w.type === "org.kde.plasma.systemtray") {
            var sys = desktopById(w.readConfig("SystrayContainmentId"));
            if (sys) {
                sys.currentConfigGroup = ["General"];
                sys.writeConfig("disabledStatusNotifiers", ["tray-icon tray app rustdesk","tray_icon_tray_app_rustdesk","rustdesk","RustDesk","ibus-ui-gtk3","Discover Notifier_org.kde.DiscoverNotifier","DiscoverNotifier","Plasma_microphone","nm-applet","blueman","KDE Connect","org.kde.kdeconnect","Klipper","org.kde.klipper","Dropbox","Discord","discord","Steam","steam","Telegram","telegram","Slack","slack"]);
            }
        }
    });
});
