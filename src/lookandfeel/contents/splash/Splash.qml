import Qt.labs.platform 1.1
import QtQuick 2.15
import QtQuick.Shapes 1.15

Rectangle {
    id: root
    color: "#0b2a45"
    property int stage
    Image {
        anchors.fill: parent; fillMode: Image.PreserveAspectCrop; opacity: 0.9
        source: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/felucca/wallpaper.svg"
            onStatusChanged: if (status === Image.Error) source = "file:///usr/share/wallpapers/Felucca-Coral/contents/images/3200x1800.svg"
        sourceSize: Qt.size(root.width, root.height)
    }
    Rectangle { anchors.fill: parent; color: "#0b2a45"; opacity: 0.35 }
    Column {
        id: content
        anchors.centerIn: parent; spacing: 18; opacity: 0
        Item {
            anchors.horizontalCenter: parent.horizontalCenter; width: 136; height: 136
            Shape {
                scale: 4; transformOrigin: Item.TopLeft
                ShapePath {
                    strokeColor: "#1FD6E8"; strokeWidth: 3.5; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                    PathSvg { path: "M3 19C9 8 15 9 19 15s9 6 12 0M5 25c5-6 9-6 13-3s8 3 11 0" }
                }
            }
        }
        Text { anchors.horizontalCenter: parent.horizontalCenter; text: "Felucca"; color: "white"; font.pixelSize: 40; font.weight: Font.Light }
    }
    NumberAnimation { target: content; property: "opacity"; to: 1; duration: 700; running: true }
}
