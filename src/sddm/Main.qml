// Felucca login screen for SDDM. Passwords are checked by SDDM itself.
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15

Item {
    id: root
    width: 1920; height: 1080
    property string message
    property string selectedUser: ""
    function pick(name) { selectedUser = name; message = ""; password.forceActiveFocus() }

    function submit() {
        message = ""
        sddm.login(selectedUser !== "" ? selectedUser : other.text, password.text, session.currentIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() { root.message = "Wrong user name or password"; password.text = ""; password.forceActiveFocus() }
    }
    Component.onCompleted: password.forceActiveFocus()

    Item {
        id: scene
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "#3a2a4a" }
        Image {
            anchors.fill: parent; fillMode: Image.PreserveAspectCrop
            source: "file:///usr/share/wallpapers/Felucca-Coral/contents/images/3200x1800.svg"
            sourceSize: Qt.size(root.width, root.height)
        }
        Rectangle { anchors.fill: parent; color: "#0b2a45"; opacity: 0.28 }
    }

    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.09 }
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: parent.now = new Date() }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: root.height * 0.13; font.weight: Font.Light; text: Qt.formatTime(parent.now, "h:mm") }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: root.height * 0.028; text: Qt.formatDate(parent.now, "dddd, MMMM d") }
    }

    Item {
        id: card
        width: Math.max(380, people.width + 90); height: 340
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.40
        ShaderEffectSource { id: behind; anchors.fill: parent; sourceItem: scene; sourceRect: Qt.rect(card.x, card.y, card.width, card.height); visible: false }
        FastBlur { id: frost; anchors.fill: parent; source: behind; radius: 64; visible: false }
        Rectangle { id: shape; anchors.fill: parent; radius: 28; visible: false }
        OpacityMask { anchors.fill: parent; source: frost; maskSource: shape }
        Rectangle { anchors.fill: parent; radius: 28; color: Qt.rgba(1, 1, 1, 0.12); border.color: Qt.rgba(0.75, 0.94, 1, 0.45) }

        Column {
            anchors.centerIn: parent; spacing: 18
            Row {
                id: people
                anchors.horizontalCenter: parent.horizontalCenter; spacing: 30
                Repeater {
                    model: userModel
                    delegate: Item {
                        id: tile
                        width: 110; height: 128
                        property bool current: model.name === root.selectedUser
                        Rectangle {
                            id: face
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 84; height: 84; radius: 42
                            color: Qt.rgba(0.04, 0.16, 0.27, tile.current ? 0.7 : 0.45)
                            border.color: tile.current ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.35); border.width: tile.current ? 3 : 1
                            scale: tile.current ? 1.08 : 1.0
                            Behavior on scale { NumberAnimation { duration: 120 } }
                            Text { anchors.centerIn: parent; color: "white"; font.pixelSize: 36; text: model.name.charAt(0).toUpperCase() }
                        }
                        Text {
                            anchors { top: face.bottom; topMargin: 12; horizontalCenter: parent.horizontalCenter }
                            width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                            color: "white"; font.pixelSize: 15; font.bold: tile.current
                            text: model.realName !== "" ? model.realName : model.name
                        }
                        MouseArea { anchors.fill: parent; onClicked: root.pick(model.name) }
                        Component.onCompleted: if (index === userModel.lastIndex) root.pick(model.name)
                    }
                }
            }
            Rectangle {
                visible: userModel.count === 0
                width: 260; height: 42; radius: 21; anchors.horizontalCenter: parent.horizontalCenter
                color: Qt.rgba(0.04, 0.16, 0.27, 0.45); border.color: Qt.rgba(1, 1, 1, 0.3)
                TextInput {
                    id: other
                    anchors { fill: parent; leftMargin: 18; rightMargin: 18 }
                    verticalAlignment: TextInput.AlignVCenter; color: "white"; font.pixelSize: 15
                    onAccepted: password.forceActiveFocus()
                    Text { anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.6); visible: parent.text === ""; text: "User name" }
                }
            }
            Rectangle {
                width: 260; height: 42; radius: 21; anchors.horizontalCenter: parent.horizontalCenter
                color: Qt.rgba(0.04, 0.16, 0.27, 0.45); border.color: password.activeFocus ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.3)
                TextInput {
                    id: password
                    anchors { fill: parent; leftMargin: 18; rightMargin: 46 }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; color: "white"; font.pixelSize: 15
                    echoMode: TextInput.Password
                    onAccepted: root.submit()
                    Text { anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.6); visible: parent.text === ""; text: "Password" }
                }
                Rectangle {
                    width: 32; height: 32; radius: 16; color: "#1fd6e8"
                    anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                    Text { anchors.centerIn: parent; text: "\u2192"; color: "#06222f"; font.pixelSize: 18; font.bold: true }
                    MouseArea { anchors.fill: parent; onClicked: root.submit() }
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; color: "#ffe3c8"; text: root.message }
        }
    }

    ComboBox {
        id: session
        anchors { left: parent.left; bottom: parent.bottom; margins: 28 }
        width: 240; model: sessionModel; textRole: "name"; currentIndex: sessionModel.lastIndex
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
        spacing: 12
        Button { text: "Sleep"; onClicked: sddm.suspend() }
        Button { text: "Restart"; onClicked: sddm.reboot() }
        Button { text: "Shut down"; onClicked: sddm.powerOff() }
    }
}
