import QtQuick
import QtQuick.Controls
import Qt5Compat.GraphicalEffects
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris

WaybarPopup {
    id: root

    preferredPopupWidth: 280
    preferredPopupHeight: content.implicitHeight + 28

    color: "transparent"

    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: true

    HyprlandFocusGrab {
        id: focusGrab

        windows: [root]
        active: true

        onCleared: Qt.quit()
    }

    readonly property var availablePlayers: Mpris.players.values
    property var player: null

    readonly property bool hasArtwork:
        root.player !== null && root.player.trackArtUrl !== ""

    function selectPlayer() {
        const players = root.availablePlayers

        if (root.player && players.indexOf(root.player) !== -1)
            return

        root.player = players.find(p => p.isPlaying) || players[0] || null
    }

    onAvailablePlayersChanged: root.selectPlayer()
    Component.onCompleted: root.selectPlayer()

    function canRestartTrack(player) {
        if (!player || !player.positionSupported || !player.canSeek)
            return false

        const position = player.position
        return Number.isFinite(position) && position > 5
    }

    function keepOpen() {
        if (!popupHover.hovered)
            hideTimer.restart()
    }

    function previousOrRestart() {
        const player = root.player

        if (root.canRestartTrack(player))
            player.position = 0
        else if (player && player.canGoPrevious)
            player.previous()

        root.keepOpen()
    }

    function togglePlayback() {
        const player = root.player

        if (player && player.canTogglePlaying)
            player.togglePlaying()

        root.keepOpen()
    }

    function nextTrack() {
        const player = root.player

        if (player && player.canGoNext)
            player.next()

        root.keepOpen()
    }

    Timer {
        id: hideTimer

        interval: 3000
        repeat: false
        running: true

        onTriggered: Qt.quit()
    }

    Timer {
        interval: 1000
        repeat: true

        running: root.player !== null
            && root.player.positionSupported
            && root.player.isPlaying

        onTriggered: {
            if (root.player)
                root.player.positionChanged()
        }
    }

    Rectangle {
        anchors.fill: parent

        radius: 10
        color: Theme.bgGlass
        GlassRim {}
        border.width: 1
        border.color: Theme.border

        focus: true
        Keys.onEscapePressed: Qt.quit()

        HoverHandler {
            id: popupHover

            onHoveredChanged: {
                if (hovered)
                    hideTimer.stop()
                else
                    hideTimer.restart()
            }
        }

        Column {
            id: content

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14

            spacing: 12

            Item {
                width: parent.width
                height: width

                Rectangle {
                    anchors.fill: parent

                    color: "#10000000"
                    radius: 8

                    border.width: 1
                    border.color: "#10ffffff"
                }

                Text {
                    anchors.centerIn: parent

                    visible: artwork.status !== Image.Ready

                    text: "♪"
                    color: Theme.fg
                    font.family: "sans-serif"
                    font.pixelSize: 48
                }

                Image {
                    id: artwork

                    anchors.fill: parent

                    source: root.hasArtwork ? root.player.trackArtUrl : ""
                    visible: status === Image.Ready
                    fillMode: Image.PreserveAspectFit

                    asynchronous: true
                    cache: true
                }
            }

            MarqueeText {
                width: parent.width

                text: root.player
                    ? (root.player.trackTitle || "Unknown Title")
                    : "No active player"

                color: Theme.fg
                font.pixelSize: 16
                font.bold: true
            }

            MarqueeText {
                width: parent.width
                visible: root.player !== null

                text: root.player
                    ? (root.player.trackArtist || "Unknown Artist")
                    : ""

                color: Theme.fg
                font.pixelSize: 13
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 16

                PlaybackButton {
                    glyph: "\uf048"
                    hint: root.canRestartTrack(root.player)
                        ? "Restart track" : "Previous track"

                    enabled: root.player !== null
                        && (root.player.canGoPrevious
                            || root.canRestartTrack(root.player))

                    onClicked: root.previousOrRestart()
                }

                PlaybackButton {
                    glyph: root.player && root.player.isPlaying
                        ? "\uf04c" : "\uf04b"
                    hint: root.player && root.player.isPlaying ? "Pause" : "Play"
                    iconSize: 24

                    enabled: root.player !== null && root.player.canTogglePlaying

                    onClicked: root.togglePlayback()
                }

                PlaybackButton {
                    glyph: "\uf051"
                    hint: "Next track"

                    enabled: root.player !== null && root.player.canGoNext

                    onClicked: root.nextTrack()
                }
            }
        }
    }

    component PlaybackButton: ToolButton {
        id: control

        required property string glyph
        required property string hint
        property int iconSize: 20

        implicitWidth: 40
        implicitHeight: 40

        padding: 0
        background: null
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus

        Accessible.name: control.hint

        contentItem: Text {
            text: control.glyph
            font.family: Theme.fontIcon
            font.pixelSize: control.iconSize

            color: !control.enabled ? Theme.fgMuted
                : control.down || control.hovered || control.activeFocus
                    ? Theme.accent : Theme.fg

            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }

        ToolTip.visible: control.hovered
        ToolTip.delay: 400
        ToolTip.text: control.hint
    }

    component MarqueeText: Item {
        id: control
        required property string text
        property font font
        property color color: Theme.fg
        property int delay: 1000

        implicitHeight: mainText.implicitHeight
        clip: true

        readonly property bool tooWide: mainText.implicitWidth > width

        Item {
            id: maskingSource
            anchors.fill: parent
            visible: !control.tooWide

            Text {
                id: mainText
                text: control.text
                font: control.font
                color: control.color
                textFormat: Text.PlainText
                anchors.verticalCenter: parent.verticalCenter

                // Centrado si cabe, a la izquierda para empezar a scrollear si es largo
                x: control.tooWide ? 0 : (control.width - implicitWidth) / 2

                SequentialAnimation on x {
                    running: control.tooWide && control.visible
                    loops: Animation.Infinite

                    PauseAnimation { duration: control.delay }
                    NumberAnimation {
                        from: 0
                        to: control.width - mainText.implicitWidth
                        // ~30 milisegundos por pixel (fluido y calmado)
                        duration: Math.max(0, mainText.implicitWidth - control.width) * 30
                    }
                    PauseAnimation { duration: control.delay }
                    NumberAnimation {
                        from: control.width - mainText.implicitWidth
                        to: 0
                        duration: Math.max(0, mainText.implicitWidth - control.width) * 30
                    }
                }
            }
        }

        LinearGradient {
            id: gradientMask
            anchors.fill: parent
            start: Qt.point(0, 0)
            end: Qt.point(width, 0)
            visible: false
            gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 0.05; color: "black" }
                GradientStop { position: 0.95; color: "black" }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        OpacityMask {
            anchors.fill: parent
            source: maskingSource
            maskSource: gradientMask
            visible: control.tooWide
        }
    }
}
