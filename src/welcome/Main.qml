import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Layouts 1.15

Window {
    id: win
    width: 760; height: 540; minimumWidth: 760; minimumHeight: 540
    visible: true
    title: "Welcome to Felucca"
    color: "#0b2a45"

    property int page: 0
    property var walls: backend.wallpapers()
    property string chosen: "Felucca-Coral"
    property bool covered: true
    function wallUrl(id) {
        for (var i = 0; i < walls.length; i++) if (walls[i].id === id) return walls[i].url
        return ""
    }

    Image { anchors.fill: parent; source: win.wallUrl(win.chosen); fillMode: Image.PreserveAspectCrop; sourceSize.width: 1520 }
    Rectangle { anchors.fill: parent; color: "#061827"; opacity: 0.55 }
    Rectangle {
        anchors { fill: parent; margins: 24; bottomMargin: 92 }
        radius: 26; color: Qt.rgba(1, 1, 1, 0.12); border.color: Qt.rgba(1, 1, 1, 0.28)
    }

    component Heading: Text { color: "white"; font.pixelSize: 30; font.bold: true; Layout.alignment: Qt.AlignHCenter }
    component Body: Text { color: "#dcecf5"; font.pixelSize: 15; wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter; Layout.fillWidth: true }
    component Choice: Rectangle {
        property string title
        property string detail
        property bool sel: false
        signal picked
        Layout.fillWidth: true; Layout.preferredHeight: 76; radius: 18
        color: sel ? Qt.rgba(0.12, 0.84, 0.91, 0.30) : Qt.rgba(1, 1, 1, 0.10)
        border.width: sel ? 2 : 1; border.color: sel ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.25)
        Column {
            anchors { left: parent.left; right: parent.right; margins: 20; verticalCenter: parent.verticalCenter }
            spacing: 4
            Text { color: "white"; font.pixelSize: 16; font.bold: true; text: title }
            Text { color: "#dcecf5"; font.pixelSize: 13; text: detail }
        }
        MouseArea { anchors.fill: parent; onClicked: parent.picked() }
    }
    component Pill: Rectangle {
        property string label
        property bool primary: false
        signal pressed
        width: Math.max(120, t.width + 44); height: 40; radius: 20
        color: primary ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.16)
        activeFocusOnTab: true
        border.width: activeFocus ? 2 : 0; border.color: "white"
        Keys.onReturnPressed: pressed()
        Keys.onSpacePressed: pressed()
        Text { id: t; anchors.centerIn: parent; text: label; font.bold: true; color: primary ? "#06222f" : "white" }
        MouseArea { anchors.fill: parent; onClicked: parent.pressed() }
    }

    StackLayout {
        anchors { fill: parent; margins: 56; bottomMargin: 116 }
        currentIndex: win.page

        ColumnLayout {
            spacing: 16
            Item { Layout.fillHeight: true }
            Image { source: "file:///usr/share/felucca/launcher.svg"; sourceSize.width: 84; sourceSize.height: 84; Layout.alignment: Qt.AlignHCenter }
            Heading { text: "Welcome to Felucca" }
            Body { text: "A calm, glassy desktop. Here is where things are." }
            Body { text: "Window buttons are on the left.\nThe Control Centre is the pill at the top right: Wi-Fi, Bluetooth, sound, brightness and battery.\nYour apps and the launcher are in the bar at the bottom." }
            Item { Layout.fillHeight: true }
        }

        ColumnLayout {
            spacing: 14
            Heading { text: "Pick a wallpaper" }
            Body { text: "It is used on your desktop, lock screen and startup screen." }
            GridLayout {
                columns: 3; rowSpacing: 12; columnSpacing: 12; Layout.alignment: Qt.AlignHCenter
                Repeater {
                    model: win.walls
                    delegate: Column {
                        spacing: 5
                        Rectangle {
                            width: 186; height: 108; color: "transparent"; radius: 8
                            border.width: 3; border.color: win.chosen === modelData.id ? "#1fd6e8" : "transparent"
                            Image { anchors { fill: parent; margins: 4 } source: modelData.url; sourceSize.width: 360; asynchronous: true; fillMode: Image.PreserveAspectCrop }
                            MouseArea { anchors.fill: parent; onClicked: { win.chosen = modelData.id; backend.setWallpaper(modelData.id) } }
                        }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: modelData.name; color: "white"; font.pixelSize: 13 }
                    }
                }
            }
            Item { Layout.fillHeight: true }
        }

        ColumnLayout {
            spacing: 16
            Heading { text: "The bottom bar" }
            Body { text: "Choose what happens when a window is maximised." }
            Choice { title: "Give windows the whole screen"; detail: "The bar comes back when you move the pointer to the bottom edge."; sel: win.covered
                     onPicked: { win.covered = true; backend.setDockCovered(true) } }
            Choice { title: "Keep the bar visible"; detail: "Maximised windows stop above it."; sel: !win.covered
                     onPicked: { win.covered = false; backend.setDockCovered(false) } }
            Item { Layout.fillHeight: true }
        }

        ColumnLayout {
            spacing: 16
            Item { Layout.fillHeight: true }
            Heading { text: "You're ready" }
            Body { text: "Open “Welcome to Felucca” from the launcher to change these again." }
            Item { Layout.fillHeight: true }
        }
    }

    Pill { anchors { left: parent.left; bottom: parent.bottom; margins: 26 } label: "Back"; visible: win.page > 0; onPressed: win.page-- }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 42 }
        spacing: 8
        Repeater { model: 4; delegate: Rectangle { width: 8; height: 8; radius: 4; color: index === win.page ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.35) } }
    }
    Pill {
        anchors { right: parent.right; bottom: parent.bottom; margins: 26 }
        primary: true; label: win.page === 3 ? "Start using Felucca" : "Next"
        focus: true
        onPressed: win.page === 3 ? backend.finish() : win.page++
    }
}
