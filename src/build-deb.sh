#!/bin/sh
# Builds felucca_<version>_all.deb on Ubuntu 24.04 with Plasma 5.27.
set -e
VER=0.9.2
HERE=$(cd "$(dirname "$0")" && pwd)
R=$(mktemp -d)
U="$R/usr/share"
mkdir -p "$R/DEBIAN" "$R/usr/bin" "$R/usr/lib/felucca" "$U/xsessions" "$U/felucca" "$U/color-schemes" \
  "$U/aurorae/themes/Felucca" "$U/plasma/shells" "$U/plasma/desktoptheme/felucca"
install -m755 "$HERE/startfelucca" "$R/usr/bin/"
install -m755 "$HERE/settings" "$HERE/firstrun" "$HERE/firefox-titlebar" "$R/usr/lib/felucca/"
cp "$HERE/felucca.desktop" "$U/xsessions/"
cp "$HERE/launcher.svg" "$U/felucca/"
cp "$HERE/Felucca.colors" "$U/color-schemes/"
cp "$HERE/Felucca.colors" "$U/plasma/desktoptheme/felucca/colors"
printf '[Desktop Entry]\nName=Felucca\nX-KDE-PluginInfo-Name=felucca\nX-KDE-PluginInfo-Version=%s\nX-Plasma-API=5.0\n' "$VER" > "$U/plasma/desktoptheme/felucca/metadata.desktop"
cp "$HERE"/aurorae/* "$U/aurorae/themes/Felucca/"
# glass: translucent theme graphics, background contrast, see-through title bar
python3 "$HERE/theme/make.py" "$U/plasma/desktoptheme/felucca"
printf '\n[ContrastEffect]\nenabled=true\ncontrast=0.9\nintensity=1.0\nsaturation=1.5\n' >> "$U/plasma/desktoptheme/felucca/metadata.desktop"
sed -i 's/fill="#0B2A45"/fill="#0B2A45" fill-opacity="0.78"/g; s/fill="#163650"/fill="#163650" fill-opacity="0.68"/g' "$U/aurorae/themes/Felucca/decoration.svg"
mkdir -p "$U/plasma/plasmoids" "$U/plasma/look-and-feel"
cp -r "$HERE/controlcentre" "$U/plasma/plasmoids/org.felucca.controlcentre"
cp -r "$HERE/lookandfeel" "$U/plasma/look-and-feel/org.felucca.desktop"
# shutdown/logout screen, OSDs and switchers: reuse Plasma's, so Enter confirms as it does there
BZ=/usr/share/plasma/look-and-feel/org.kde.breeze.desktop/contents
for part in components logout osd systemdialog windowswitcher desktopswitcher; do
  [ -d "$BZ/$part" ] && cp -r "$BZ/$part" "$U/plasma/look-and-feel/org.felucca.desktop/contents/$part"
done
mkdir -p "$U/sddm/themes"; cp -r "$HERE/sddm" "$U/sddm/themes/felucca"
install -m755 "$HERE/felucca-login-screen" "$HERE/welcome/felucca-welcome" "$R/usr/bin/"
mkdir -p "$U/felucca/welcome" "$U/applications" "$U/doc/felucca"
cp "$HERE/welcome/Main.qml" "$U/felucca/welcome/"
cp "$HERE/welcome/org.felucca.welcome.desktop" "$U/applications/"
cp "$HERE/copyright" "$U/doc/felucca/"
for f in "$HERE"/wallpapers/*.svg; do
  n=$(basename "$f" .svg); d="$U/wallpapers/$n"
  mkdir -p "$d/contents/images"; cp "$f" "$d/contents/images/3200x1800.svg"
  printf '{"KPlugin":{"Id":"%s","Name":"%s","License":"CC-BY-SA-4.0"}}\n' "$n" "$(echo "$n" | tr - ' ')" > "$d/metadata.json"
done
S="$U/plasma/shells/org.felucca.desktop"
cp -r /usr/share/plasma/shells/org.kde.plasma.desktop "$S"
rm -rf "$S/contents/updates"
cp "$HERE/layout.js" "$S/contents/layout.js"
mkdir -p "$S/contents/updates"; cp "$HERE"/updates/*.js "$S/contents/updates/"
rm -f "$S/metadata.desktop"
printf '{"KPackageStructure":"Plasma/Shell","KPlugin":{"Id":"org.felucca.desktop","Name":"Felucca","License":"GPL-2.0+","Version":"%s"},"X-Plasma-API":"5.0"}\n' "$VER" > "$S/metadata.json"
cat > "$R/DEBIAN/control" <<CTL
Package: felucca
Version: $VER
Architecture: all
Maintainer: XorexYT <278653548+XorexYT@users.noreply.github.com>
Provides: felucca-desktop
Conflicts: felucca-desktop
Replaces: felucca-desktop
Depends: plasma-desktop (>= 4:5.27), plasma-desktop (<< 4:6), plasma-workspace, kwin-x11, kde-config-gtk-style, libkf5config-bin, dbus-bin, qdbus-qt5, network-manager, pulseaudio-utils, rfkill, plasma-pa, plasma-nm, qml-module-qtgraphicaleffects, libqt5svg5, python3, python3-pyqt5, python3-pyqt5.qtquick, qml-module-qtquick2, qml-module-qtquick-window2, qml-module-qtquick-layouts, qml-module-qt-labs-platform
Recommends: power-profiles-daemon
Section: x11
Priority: optional
Description: Felucca glass desktop environment
 A separate login session with its own layout, window buttons and wallpapers,
 running on the KDE Plasma engine.
CTL
OUT="$HERE/../felucca_${VER}_all.deb"
dpkg-deb --root-owner-group --build "$R" "$OUT" >/dev/null
rm -rf "$R"
echo "BUILT $OUT"
