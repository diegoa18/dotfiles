import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

PanelWindow {
    id: root
    anchors { top: true }
    margins { top: 32 }
    implicitWidth: 150
    implicitHeight: 64
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true

    property bool visibleOsd: false
    property string osdType: ""
    property int brightnessValue: 0

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property int volumePercent: Math.round((root.sink?.audio?.volume ?? 0) * 100)
    readonly property color osdColor: root.osdType === "volume" && root.volumePercent > 100 ? Theme.critical : Theme.fg

    PwObjectTracker { objects: [root.sink] }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() { root.showVolumeOsd() }
        function onMutedChanged() { root.showVolumeOsd() }
    }

    function showVolumeOsd() {
        root.osdType = "volume"
        root.visibleOsd = true
        hideTimer.restart()
    }

    IpcHandler {
        target: "brightness"
        function show(value: int): void {
            root.brightnessValue = value
            root.osdType = "brightness"
            root.visibleOsd = true
            hideTimer.restart()
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        repeat: false
        onTriggered: root.visibleOsd = false
    }

    visible: root.visibleOsd

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: Theme.bgGlass
        GlassRim {}
        border.width: 1
        border.color: Theme.border

        Row {
            anchors.centerIn: parent
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (root.osdType === "brightness") return "☀"
                    const audio = root.sink?.audio
                    if (!audio) return ""
                    if (audio.muted) return "󰝟"
                    const percent = Math.round(audio.volume * 100)
                    if (percent < 34) return ""
                    if (percent < 67) return ""
                    return ""
                }
                font.family: root.osdType === "volume" ? Theme.fontIcon : "sans-serif"
                font.pixelSize: 18
                color: root.osdColor
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (root.osdType === "volume") {
                        if (!root.sink || !root.sink.audio) return "Audio"
                        if (root.sink.audio.muted) return "Muted"
                        return Math.round(root.sink.audio.volume * 100) + "%"
                    }
                    if (root.osdType === "brightness") return root.brightnessValue + "%"
                    return ""
                }
                font.family: "sans-serif"
                font.pixelSize: 16
                font.weight: Font.Medium
                color: root.osdColor
            }
        }
    }

    NotificationToasts {}
}
