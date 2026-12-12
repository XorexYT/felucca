panels().forEach(function (panel) {
    if (panel.location === "top") panel.height = 28;
    if (panel.location === "bottom") panel.hiding = "windowscover";
});
