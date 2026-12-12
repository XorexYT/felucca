// Felucca lock screen. Password checking is done by KDE's authenticator (PAM);
// Qt.quit() unlocks, so it is only reached after authenticator reports success.
import Qt.labs.platform 1.1
import QtQuick 2.15
import QtGraphicalEffects 1.15

Item {
    id: root
    property string notification
    property bool viewVisible: false
    property bool hadPrompt: false
    property bool canUnlock: false
    signal clearPassword()
    signal suspendToDisk()
    signal suspendToRam()
    width: 1920; height: 1080

    readonly property string who: typeof kscreenlocker_userName !== "undefined" ? kscreenlocker_userName : ""

    function submit() {
        if (canUnlock) { Qt.quit(); return }   // set only by onSucceeded
        if (password.text === "") return
        notification = ""
        authenticator.respond(password.text)
    }
    onClearPassword: password.text = ""

    Connections {
        target: authenticator
        function onSucceeded() {
            if (root.hadPrompt) Qt.quit()
            else root.canUnlock = true
        }
        function onFailed() {
            root.notification = "Wrong password"
            password.text = ""
            root.hadPrompt = false
            shake.restart()
            retry.restart()
        }
        function onInfoMessage(msg) { root.notification = msg }
        function onErrorMessage(msg) { root.notification = msg }
        function onPrompt(msg) { root.notification = msg; root.hadPrompt = true; password.forceActiveFocus() }
        function onPromptForSecret(msg) { root.hadPrompt = true; password.forceActiveFocus() }
    }
    Timer { id: retry; interval: 2000; onTriggered: authenticator.tryUnlock() }
    Component.onCompleted: { password.forceActiveFocus(); authenticator.tryUnlock() }

    Item {
        id: scene
        anchors.fill: parent
        Rectangle { anchors.fill: parent; color: "#3a2a4a" }
        Image {
            anchors.fill: parent; fillMode: Image.PreserveAspectCrop
            source: StandardPaths.writableLocation(StandardPaths.ConfigLocation) + "/felucca/wallpaper.svg"
            onStatusChanged: if (status === Image.Error) source = "file:///usr/share/wallpapers/Felucca-Coral/contents/images/3200x1800.svg"
            sourceSize: Qt.size(root.width, root.height)
        }
        Rectangle { anchors.fill: parent; color: "#0b2a45"; opacity: 0.28 }
    }

    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.09 }
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: parent.now = new Date() }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: root.height * 0.15; font.weight: Font.Light; text: Qt.formatTime(parent.now, "h:mm") }
        Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: root.height * 0.028; text: Qt.formatDate(parent.now, "dddd, MMMM d") }
    }

    Item {
        id: card
        width: 340; height: 270
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.52
        transform: Translate { id: nudge }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: nudge; property: "x"; to: -14; duration: 50 }
            NumberAnimation { target: nudge; property: "x"; to: 14; duration: 90 }
            NumberAnimation { target: nudge; property: "x"; to: 0; duration: 50 }
        }
        // frosted glass: blur the part of the wallpaper behind the card
        ShaderEffectSource { id: behind; anchors.fill: parent; sourceItem: scene; sourceRect: Qt.rect(card.x, card.y, card.width, card.height); visible: false }
        FastBlur { id: frost; anchors.fill: parent; source: behind; radius: 64; visible: false }
        Rectangle { id: shape; anchors.fill: parent; radius: 28; visible: false }
        OpacityMask { anchors.fill: parent; source: frost; maskSource: shape }
        Rectangle { anchors.fill: parent; radius: 28; color: Qt.rgba(1, 1, 1, 0.12); border.color: Qt.rgba(0.75, 0.94, 1, 0.45) }

        Column {
            anchors.centerIn: parent; spacing: 16
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter; width: 84; height: 84; radius: 42
                color: Qt.rgba(0.04, 0.16, 0.27, 0.55); border.color: "#1fd6e8"; border.width: 2
                Text { anchors.centerIn: parent; color: "white"; font.pixelSize: 36; text: root.who.charAt(0).toUpperCase() }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; color: "white"; font.pixelSize: 18; font.bold: true; text: root.who }
            Rectangle {
                width: 260; height: 42; radius: 21
                color: Qt.rgba(0.04, 0.16, 0.27, 0.45); border.color: password.activeFocus ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.3)
                TextInput {
                    id: password
                    anchors { fill: parent; leftMargin: 18; rightMargin: 46 }
                    verticalAlignment: TextInput.AlignVCenter; clip: true
                    echoMode: TextInput.Password; color: "white"; font.pixelSize: 15
                    focus: true
                    onAccepted: root.submit()
                    Keys.onEscapePressed: text = ""
                    Text { anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.6); visible: parent.text === ""; text: root.canUnlock ? "Press Enter to unlock" : "Password" }
                }
                Rectangle {
                    width: 32; height: 32; radius: 16; color: "#1fd6e8"
                    anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                    Text { anchors.centerIn: parent; text: "→"; color: "#06222f"; font.pixelSize: 18; font.bold: true }
                    MouseArea { anchors.fill: parent; onClicked: root.submit() }
                }
            }
            Text { anchors.horizontalCenter: parent.horizontalCenter; width: 300; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; color: "#ffe3c8"; text: root.notification }
        }
    }

    Rectangle {
        width: 44; height: 44; radius: 22; color: Qt.rgba(1, 1, 1, 0.16)
        anchors { right: parent.right; bottom: parent.bottom; margins: 28 }
        Text { anchors.centerIn: parent; text: "⏾"; color: "white"; font.pixelSize: 20 }
        MouseArea { anchors.fill: parent; onClicked: root.suspendToRam() }
    }
}
