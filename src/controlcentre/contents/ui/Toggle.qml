import QtQuick 2.15
import org.kde.plasma.core 2.0 as PlasmaCore

Rectangle {
    id: pill
    property string title
    property string sub
    property string iconName
    property bool active: false
    property bool more: false
    signal clicked
    signal moreClicked
    width: 168; height: 54; radius: 27
    color: active ? Qt.rgba(0.12, 0.84, 0.91, 0.85) : Qt.rgba(1, 1, 1, area.containsMouse ? 0.18 : 0.10)
    border.color: Qt.rgba(1, 1, 1, 0.18)
    PlasmaCore.IconItem {
        id: ic
        x: 16; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20
        source: pill.iconName
    }
    Column {
        anchors { left: ic.right; leftMargin: 10; right: parent.right; rightMargin: pill.more ? 36 : 10; verticalCenter: parent.verticalCenter }
        Text { width: parent.width; text: pill.title; elide: Text.ElideRight; font.bold: true; color: pill.active ? "#06222f" : "#eaf6fb" }
        Text { width: parent.width; text: pill.sub; visible: text !== ""; elide: Text.ElideRight; font.pointSize: 8; color: pill.active ? "#06222f" : "#cfe3ee" }
    }
    MouseArea { id: area; anchors { fill: parent; rightMargin: pill.more ? 38 : 0 } hoverEnabled: true; onClicked: pill.clicked() }
    Item {
        visible: pill.more
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 38
        Rectangle { width: 1; height: 26; anchors.verticalCenter: parent.verticalCenter; color: pill.active ? "#06222f" : "#ffffff"; opacity: 0.25 }
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: 2; text: "›"; font.pixelSize: 24; color: pill.active ? "#06222f" : "#eaf6fb" }
        MouseArea { anchors.fill: parent; onClicked: pill.moreClicked() }
    }
}
