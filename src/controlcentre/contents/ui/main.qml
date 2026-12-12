import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15 as QQC2
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore

Item {
    id: root
    property bool wifi: false
    property string ssid: ""
    property bool bt: false
    property bool night: false
    property bool quiet: false
    property bool muted: false
    property int volume: 0
    property int brightness: 0
    property int brightnessMax: 0
    property string profile: ""
    property string battery: ""
    property bool charging: false
    property string kb: ""
    property string page: "main"
    property var wifiList: []
    property var btList: []
    property string pendingSsid: ""
    property var passField: null
    function shq(t) { return "'" + String(t).replace(/'/g, "'\\''") + "'" }
    readonly property string wifiQuery: "nmcli -t -f IN-USE,SIGNAL,SECURITY,SSID dev wifi list; echo ---; nmcli -t -f NAME con show"
    readonly property string btQuery: "bluetoothctl devices Paired; echo ---; bluetoothctl devices Connected"
    readonly property string batteryIcon: "battery-" + ("000" + (Math.round((parseInt(battery) || 0) / 10) * 10)).slice(-3) + (charging ? "-charging" : "")

    readonly property string pm: "qdbus org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/BrightnessControl org.kde.Solid.PowerManagement.Actions.BrightnessControl."
    readonly property string query:
        "echo wifi=$(nmcli radio wifi); " +
        "echo \"ssid=$(nmcli -t -f active,ssid dev wifi list --rescan no | sed -n 's/^yes://p' | head -1)\"; " +
        "echo bt=$(rfkill -rn -o SOFT list bluetooth | head -1); " +
        "echo night=$(kreadconfig5 --file kwinrc --group NightColor --key Active); " +
        "echo quiet=$(kreadconfig5 --file plasmanotifyrc --group DoNotDisturb --key Until); " +
        "echo muted=$(pactl get-sink-mute @DEFAULT_SINK@ | awk '{print $2}'); " +
        "echo volume=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -o '[0-9]*%' | head -1 | tr -d %); " +
        "echo brightness=$(" + pm + "brightness); " +
        "echo brightnessMax=$(" + pm + "brightnessMax); " +
        "echo profile=$(powerprofilesctl get 2>/dev/null); " +
        "echo battery=$(cat /sys/class/power_supply/BAT*/capacity 2>/dev/null | head -1); " +
        "echo bstatus=$(cat /sys/class/power_supply/BAT*/status 2>/dev/null | head -1); " +
        "echo kb=$(qdbus org.kde.keyboard /Layouts org.kde.KeyboardLayouts.getCurrentLayout 2>/dev/null | grep -v ^Error)"

    PlasmaCore.DataSource {
        id: sh
        engine: "executable"
        onNewData: {
            disconnectSource(sourceName)
            if (sourceName === root.query) root.parse(data.stdout)
            else if (sourceName === root.wifiQuery) root.parseWifi(data.stdout)
            else if (sourceName === root.btQuery) root.parseBt(data.stdout)
            else refresh.restart()
        }
        function run(cmd) { connectSource(cmd) }
    }
    function parse(out) {
        var v = {}
        out.split("\n").forEach(function(l) { var i = l.indexOf("="); if (i > 0) v[l.slice(0, i)] = l.slice(i + 1) })
        wifi = v.wifi === "enabled"
        ssid = v.ssid || ""
        bt = v.bt === "unblocked"
        night = v.night === "true"
        var u = (v.quiet || "").split(",").map(Number)
        quiet = u.length === 6 && new Date(u[0], u[1] - 1, u[2], u[3], u[4], u[5]) > new Date()
        muted = v.muted === "yes"
        volume = parseInt(v.volume) || 0
        brightness = parseInt(v.brightness) || 0
        brightnessMax = parseInt(v.brightnessMax) || 0
        profile = v.profile || ""
        battery = v.battery || ""
        charging = v.bstatus === "Charging" || v.bstatus === "Full"
        kb = v.kb || ""
    }
    function refreshNow() { sh.run(query) }
    function parseWifi(out) {
        var halves = out.split("\n---\n"), known = {}, seen = {}, list = []
        ;(halves[1] || "").split("\n").forEach(function (n) { if (n) known[n] = true })
        halves[0].split("\n").forEach(function (l) {
            var m = /^([^:]*):([^:]*):([^:]*):(.*)$/.exec(l)
            if (!m) return
            var ssid = m[4].replace(/\\:/g, ":")
            if (!ssid) return
            var item = { ssid: ssid, inuse: m[1] === "*", signal: parseInt(m[2]) || 0, sec: m[3], known: !!known[ssid] }
            if (seen[ssid] === undefined) { seen[ssid] = list.length; list.push(item) }
            else if (item.inuse || item.signal > list[seen[ssid]].signal) {
                item.inuse = item.inuse || list[seen[ssid]].inuse; list[seen[ssid]] = item
            }
        })
        list.sort(function (a, b) { return (b.inuse - a.inuse) || (b.signal - a.signal) })
        wifiList = list
    }
    function parseBt(out) {
        var halves = out.split("\n---\n"), conn = {}, list = []
        ;(halves[1] || "").split("\n").forEach(function (l) { var m = /^Device ([0-9A-Fa-f:]{17}) /.exec(l); if (m) conn[m[1]] = true })
        halves[0].split("\n").forEach(function (l) {
            var m = /^Device ([0-9A-Fa-f:]{17}) (.*)$/.exec(l)
            if (m) list.push({ mac: m[1], name: m[2], connected: !!conn[m[1]] })
        })
        list.sort(function (a, b) { return (b.connected - a.connected) })
        btList = list
    }
    function openWifi() { page = "wifi"; pendingSsid = ""; sh.run("nmcli dev wifi rescan"); sh.run(wifiQuery); wifiAgain.restart() }
    function openBt() { page = "bt"; sh.run(btQuery) }
    function pickWifi(it) {
        if (it.inuse) sh.run("nmcli con down id " + shq(it.ssid))
        else if (it.known) sh.run("nmcli con up id " + shq(it.ssid))
        else if (it.sec === "") sh.run("nmcli dev wifi connect " + shq(it.ssid))
        else { pendingSsid = it.ssid; if (passField) { passField.text = ""; passField.forceActiveFocus() } return }
        wifiAgain.restart()
    }
    function submitPass() {
        if (!passField || passField.text === "") return
        sh.run("nmcli dev wifi connect " + shq(pendingSsid) + " password " + shq(passField.text))
        passField.text = ""; pendingSsid = ""; wifiAgain.restart()
    }
    function pickBt(it) { sh.run("bluetoothctl " + (it.connected ? "disconnect " : "connect ") + it.mac); btAgain.restart() }
    Timer { id: wifiAgain; interval: 3500; onTriggered: { root.sh_wifi() } }
    Timer { id: btAgain; interval: 3000; onTriggered: sh.run(root.btQuery) }
    function sh_wifi() { sh.run(wifiQuery); refreshNow() }
    Timer { id: refresh; interval: 700; onTriggered: root.refreshNow() }
    Timer { interval: 30000; repeat: true; running: true; onTriggered: root.refreshNow() }
    Timer { interval: 5000; repeat: true; running: plasmoid.expanded; onTriggered: root.refreshNow() }
    Component.onCompleted: refreshNow()
    Connections { target: plasmoid; function onExpandedChanged() { if (plasmoid.expanded) root.refreshNow(); else root.page = "main" } }

    Plasmoid.preferredRepresentation: Plasmoid.compactRepresentation
    Plasmoid.toolTipMainText: "Control Centre"

    Plasmoid.compactRepresentation: MouseArea {
        Layout.minimumWidth: status.width + 20
        onClicked: plasmoid.expanded = !plasmoid.expanded
        Rectangle {
            anchors.centerIn: parent; width: status.width + 16; height: Math.min(parent.height - 4, 28); radius: height / 2
            color: Qt.rgba(1, 1, 1, plasmoid.expanded ? 0.22 : 0.10)
        }
        Row {
            id: status
            anchors.centerIn: parent; spacing: 7
            PlasmaCore.IconItem { width: 16; height: 16; source: root.bt ? "preferences-system-bluetooth" : ""; visible: root.bt }
            PlasmaCore.IconItem { width: 16; height: 16; source: root.wifi ? "network-wireless" : "network-wireless-disconnected" }
            PlasmaCore.IconItem { width: 16; height: 16; source: root.muted ? "audio-volume-muted" : "audio-volume-high" }
            Row {
                spacing: 3; visible: root.battery !== ""
                PlasmaCore.IconItem { width: 16; height: 16; source: root.batteryIcon }
                Text { anchors.verticalCenter: parent.verticalCenter; color: "#eaf6fb"; font.pixelSize: 12; font.bold: true; text: root.battery + "%" }
            }
        }
    }

    Plasmoid.fullRepresentation: Item {
        Layout.minimumWidth: 360; Layout.preferredWidth: 360; Layout.maximumWidth: 360
        Layout.minimumHeight: (root.page === "main" ? body.implicitHeight : root.page === "wifi" ? wifiBody.implicitHeight : btBody.implicitHeight) + 12
        Layout.preferredHeight: Layout.minimumHeight; Layout.maximumHeight: Layout.minimumHeight
        Column {
            id: body
            visible: root.page === "main"
            x: 6; y: 6; width: parent.width - 12; spacing: 12
            RowLayout {
                width: parent.width; spacing: 8
                Text { Layout.fillWidth: true; color: "#eaf6fb"; font.bold: true; text: root.battery !== "" ? "Battery " + root.battery + "%" + (root.charging ? " \u00b7 charging" : "") : "Felucca" }
                Round { iconName: "configure"; onClicked: sh.run("systemsettings") }
                Round { iconName: "system-lock-screen"; onClicked: sh.run("loginctl lock-session") }
                Round { iconName: "system-shutdown"; onClicked: sh.run("qdbus org.kde.ksmserver /KSMServer org.kde.KSMServerInterface.logout -1 -1 -1") }
            }
            RowLayout {
                width: parent.width; spacing: 10
                Round { iconName: root.muted ? "audio-volume-muted" : "audio-volume-high"; onClicked: sh.run("pactl set-sink-mute @DEFAULT_SINK@ toggle") }
                QQC2.Slider {
                    Layout.fillWidth: true; from: 0; to: 100; value: root.volume
                    onMoved: { root.volume = value; sh.run("pactl set-sink-volume @DEFAULT_SINK@ " + Math.round(value) + "%") }
                }
            }
            RowLayout {
                width: parent.width; spacing: 10; visible: root.brightnessMax > 0
                Round { iconName: "video-display-brightness" }
                QQC2.Slider {
                    Layout.fillWidth: true; from: 1; to: Math.max(root.brightnessMax, 2); value: root.brightness
                    onMoved: { root.brightness = value; sh.run(root.pm + "setBrightnessSilent " + Math.round(value)) }
                }
            }
            Grid {
                columns: 2; spacing: 10; anchors.horizontalCenter: parent.horizontalCenter
                Toggle {
                    title: "Wi-Fi"; sub: root.wifi ? root.ssid : "Off"; iconName: "network-wireless"; active: root.wifi; more: true
                    onMoreClicked: root.openWifi()
                    onClicked: sh.run("nmcli radio wifi " + (root.wifi ? "off" : "on"))
                }
                Toggle {
                    title: "Bluetooth"; sub: root.bt ? "On" : "Off"; iconName: "preferences-system-bluetooth"; active: root.bt; more: true
                    onMoreClicked: root.openBt()
                    onClicked: sh.run("rfkill " + (root.bt ? "block" : "unblock") + " bluetooth")
                }
                Toggle {
                    title: "Night Light"; sub: root.night ? "On" : "Off"; iconName: "redshift-status-on"; active: root.night
                    onClicked: sh.run("kwriteconfig5 --file kwinrc --group NightColor --key Active " + (root.night ? "false" : "true") + "; kwriteconfig5 --file kwinrc --group NightColor --key Mode Constant; qdbus org.kde.KWin /KWin reconfigure")
                }
                Toggle {
                    title: "Quiet"; sub: root.quiet ? "On" : "Off"; iconName: "notifications-disabled"; active: root.quiet
                    onClicked: sh.run(root.quiet ? "kwriteconfig5 --notify --file plasmanotifyrc --group DoNotDisturb --key Until --delete"
                                                 : "kwriteconfig5 --notify --file plasmanotifyrc --group DoNotDisturb --key Until \"$(date -d '+1 year' +%Y,%-m,%-d,%-H,%-M,%-S)\"")
                }
                Toggle {
                    title: "Power Mode"; sub: root.profile; iconName: "preferences-system-power-management"; visible: root.profile !== ""
                    active: root.profile === "performance"
                    onClicked: sh.run("powerprofilesctl set " + (root.profile === "balanced" ? "power-saver" : root.profile === "power-saver" ? "performance" : "balanced") + " || powerprofilesctl set balanced")
                }
                Toggle {
                    title: "Keyboard"; sub: root.kb; iconName: "input-keyboard"; visible: root.kb !== ""
                    onClicked: sh.run("qdbus org.kde.keyboard /Layouts org.kde.KeyboardLayouts.switchToNextLayout")
                }
                Toggle {
                    title: "Wi-Fi Networks"; sub: "Choose…"; iconName: "network-connect"
                    onClicked: sh.run("systemsettings kcm_networkmanagement")
                }
            }
        }

        Column {
            id: wifiBody
            visible: root.page === "wifi"
            x: 6; y: 6; width: parent.width - 12; spacing: 10
            RowLayout {
                width: parent.width; spacing: 8
                Round { iconName: "go-previous"; onClicked: root.page = "main" }
                Text { Layout.fillWidth: true; color: "#eaf6fb"; font.bold: true; font.pixelSize: 15; text: "Wi-Fi" }
                Round { iconName: "view-refresh"; onClicked: { sh.run("nmcli dev wifi rescan"); root.sh_wifi(); wifiAgain.restart() } }
            }
            Text { visible: !root.wifi; color: "#cfe3ee"; text: "Wi-Fi is off. Turn it on from the main page." }
            Flickable {
                width: parent.width; height: Math.min(wifiCol.implicitHeight, 280); contentHeight: wifiCol.implicitHeight; clip: true
                Column {
                    id: wifiCol; width: parent.width; spacing: 6
                    Repeater {
                        model: root.wifiList
                        delegate: Rectangle {
                            width: wifiCol.width; height: 44; radius: 16
                            color: modelData.inuse ? Qt.rgba(0.12, 0.84, 0.91, 0.30) : Qt.rgba(1, 1, 1, rowArea.containsMouse ? 0.18 : 0.08)
                            PlasmaCore.IconItem {
                                x: 12; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18
                                source: modelData.signal > 66 ? "network-wireless-signal-excellent" : modelData.signal > 33 ? "network-wireless-signal-good" : "network-wireless-signal-weak"
                            }
                            Text { x: 40; width: parent.width - 100; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; color: "#eaf6fb"; font.bold: modelData.inuse; text: modelData.ssid }
                            PlasmaCore.IconItem { visible: modelData.sec !== ""; anchors { right: parent.right; rightMargin: 38; verticalCenter: parent.verticalCenter } width: 14; height: 14; source: "object-locked" }
                            Text { visible: modelData.inuse; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } color: "#1fd6e8"; font.pixelSize: 16; text: "\u2713" }
                            MouseArea { id: rowArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.pickWifi(modelData) }
                        }
                    }
                }
            }
            Text { visible: root.wifi && root.wifiList.length === 0; color: "#cfe3ee"; text: "Looking for networks\u2026" }
            Rectangle {
                visible: root.pendingSsid !== ""
                width: parent.width; height: 44; radius: 22; color: Qt.rgba(0.04, 0.16, 0.27, 0.55); border.color: pass.activeFocus ? "#1fd6e8" : Qt.rgba(1, 1, 1, 0.3)
                TextInput {
                    id: pass
                    anchors { fill: parent; leftMargin: 16; rightMargin: 50 }
                    verticalAlignment: TextInput.AlignVCenter; clip: true; color: "white"; echoMode: TextInput.Password
                    onAccepted: root.submitPass()
                    Component.onCompleted: root.passField = pass
                    Text { anchors.verticalCenter: parent.verticalCenter; color: Qt.rgba(1, 1, 1, 0.6); visible: parent.text === ""; text: "Password for " + root.pendingSsid }
                }
                Rectangle {
                    width: 34; height: 34; radius: 17; color: "#1fd6e8"; anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
                    Text { anchors.centerIn: parent; text: "\u2192"; color: "#06222f"; font.bold: true; font.pixelSize: 18 }
                    MouseArea { anchors.fill: parent; onClicked: root.submitPass() }
                }
            }
            Toggle { width: parent.width; height: 44; title: "Network settings\u2026"; iconName: "preferences-system-network"; onClicked: sh.run("systemsettings kcm_networkmanagement") }
        }

        Column {
            id: btBody
            visible: root.page === "bt"
            x: 6; y: 6; width: parent.width - 12; spacing: 10
            RowLayout {
                width: parent.width; spacing: 8
                Round { iconName: "go-previous"; onClicked: root.page = "main" }
                Text { Layout.fillWidth: true; color: "#eaf6fb"; font.bold: true; font.pixelSize: 15; text: "Bluetooth" }
                Round { iconName: "view-refresh"; onClicked: sh.run(root.btQuery) }
            }
            Text { visible: !root.bt; color: "#cfe3ee"; text: "Bluetooth is off. Turn it on from the main page." }
            Flickable {
                width: parent.width; height: Math.min(btCol.implicitHeight, 280); contentHeight: btCol.implicitHeight; clip: true
                Column {
                    id: btCol; width: parent.width; spacing: 6
                    Repeater {
                        model: root.btList
                        delegate: Rectangle {
                            width: btCol.width; height: 44; radius: 16
                            color: modelData.connected ? Qt.rgba(0.12, 0.84, 0.91, 0.30) : Qt.rgba(1, 1, 1, btArea.containsMouse ? 0.18 : 0.08)
                            PlasmaCore.IconItem { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: "preferences-system-bluetooth" }
                            Text { x: 40; width: parent.width - 120; anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; color: "#eaf6fb"; font.bold: modelData.connected; text: modelData.name }
                            Text { anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter } color: modelData.connected ? "#1fd6e8" : "#cfe3ee"; font.pointSize: 8; text: modelData.connected ? "Connected" : "Not connected" }
                            MouseArea { id: btArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.pickBt(modelData) }
                        }
                    }
                }
            }
            Text { visible: root.bt && root.btList.length === 0; color: "#cfe3ee"; text: "No paired devices yet." }
            Toggle { width: parent.width; height: 44; title: "Add a device\u2026"; iconName: "list-add"; onClicked: sh.run("systemsettings kcm_bluetooth") }
        }
    }
}
