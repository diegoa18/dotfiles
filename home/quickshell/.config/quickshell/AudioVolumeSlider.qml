import QtQuick
import QtQuick.Controls

Slider {
    id: slider

    property real audioVolume: 0
    property real maximumVolume: 1.5
    signal volumeRequested(real volume)

    implicitHeight: 24
    padding: 0
    from: 0
    to: maximumVolume
    stepSize: 0.01
    snapMode: Slider.SnapAlways

    readonly property int captureBand: 2
    readonly property int releaseBand: 4
    property bool detentEngaged: false
    property bool keyboardInteraction: false

    function syncFromAudio() {
        value = Math.max(from, Math.min(to, audioVolume))
    }

    function adjustedVolume(candidate) {
        let percent = Math.max(0, Math.min(Math.round(to * 100), Math.round(candidate * 100)))

        if (slider.pressed && !slider.keyboardInteraction) {
            const distance = Math.abs(percent - 100)

            if (slider.detentEngaged && distance > slider.releaseBand)
                slider.detentEngaged = false

            if (!slider.detentEngaged && distance <= slider.captureBand)
                slider.detentEngaged = true

            if (slider.detentEngaged)
                percent = 100
        }

        return percent / 100
    }

    Component.onCompleted: syncFromAudio()

    onAudioVolumeChanged: {
        if (!pressed)
            syncFromAudio()
    }

    onEnabledChanged: {
        if (!pressed)
            syncFromAudio()
    }

    onPressedChanged: {
        if (!pressed) {
            detentEngaged = false
            keyboardInteraction = false
            syncFromAudio()
        }
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
            keyboardInteraction = true
            detentEngaged = false
        }
        event.accepted = false
    }

    Keys.onReleased: function(event) {
        keyboardInteraction = false
        event.accepted = false
    }

    onMoved: {
        const next = adjustedVolume(value)
        value = next
        volumeRequested(next)
    }

    background: Item {
        id: track

        x: slider.leftPadding
        y: slider.topPadding + slider.availableHeight / 2 - height / 2
        width: slider.availableWidth
        height: 6

        readonly property real hundredPosition: width / slider.to

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: Theme.border
        }

        Rectangle {
            width: slider.value > 0
                ? Math.max(track.height, Math.min(slider.value, 1) / slider.to * track.width)
                : 0
            height: track.height
            radius: height / 2
            color: slider.enabled ? Theme.fg : Theme.fgDisabled
            opacity: slider.pressed ? 1.0 : 0.92
        }

        Rectangle {
            x: track.hundredPosition
            width: Math.max(0, slider.value - 1) / slider.to * track.width
            height: track.height
            radius: height / 2
            color: Theme.critical
        }

        Rectangle {
            x: track.hundredPosition - width / 2
            y: -2
            width: 1
            height: 10
            color: "#55ffffff"
        }
    }

    handle: Item {
        implicitWidth: 0
        implicitHeight: 0
    }
}
