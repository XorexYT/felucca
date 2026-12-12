import QtQuick 2.15
import org.kde.plasma.core 2.0 as PlasmaCore

Rectangle {
    id: btn
    property string iconName
    signal clicked
    width: 38; height: 38; radius: 19
    color: Qt.rgba(1, 1, 1, area.containsMouse ? 0.22 : 0.11)
    PlasmaCore.IconItem { anchors.centerIn: parent; width: 18; height: 18; source: btn.iconName }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: btn.clicked() }
}
