import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: root

    readonly property var activeScreen: Quickshell.screens[0] ?? null
    readonly property int maxW: activeScreen ? Math.max(640, activeScreen.width - 80) : 960
    readonly property int maxH: activeScreen ? Math.max(480, activeScreen.height - 96) : 640

    implicitWidth: Math.min(940, maxW)
    implicitHeight: Math.min(620, maxH)
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    focusable: true

    HyprlandFocusGrab {
        windows: [root]
        active: true
        onCleared: Qt.quit()
    }

    readonly property var leftSections: [
        {
            title: "APPS & LAUNCHERS",
            items: [
                { label: "App launcher", keys: ["super", "space"] },
                { label: "File search", keys: ["super", "shift", "space"] },
                { label: "Terminal", keys: ["super", "T"] },
                { label: "Scratchpad terminal", keys: ["super", "shift", "T"] },
                { label: "File manager", keys: ["super", "E"] },
                { label: "Project launcher", keys: ["super", "P"] },
                { label: "Clipboard history", keys: ["super", "V"] }
            ]
        },
        {
            title: "WINDOWS",
            items: [
                { label: "Close window", keys: ["alt", "F4"] },
                { label: "Toggle fullscreen", keys: ["super", "F"] },
                { label: "Toggle floating", keys: ["super", "G"] },
                { label: "Focus window", keys: ["super", "arrows"] },
                { label: "Move window", keys: ["super", "shift", "arrows"] },
                { label: "Drag window", keys: ["super", "lmb"] },
                { label: "Resize window", keys: ["super", "rmb"] },
                { label: "Move to next monitor", keys: ["super", "shift", "M"] }
            ]
        },
        {
            title: "CAPTURE & TOOLS",
            items: [
                { label: "Screenshot", keys: ["print"] },
                { label: "Screen OCR", keys: ["super", "shift", "O"] },
                { label: "Color picker", keys: ["super", "shift", "C"] }
            ]
        }
    ]

    readonly property var rightSections: [
        {
            title: "WORKSPACES",
            items: [
                { label: "Switch workspace", keys: ["super", "1–9"] },
                { label: "Move window to workspace", keys: ["super", "shift", "1–9"] },
                { label: "Previous / next workspace", keys: ["super", "alt", "left", "/", "right"] },
                { label: "Move window prev / next", keys: ["super", "alt", "shift", "left", "/", "right"] },
                { label: "Move workspace to monitor", keys: ["super", "ctrl", "M"] }
            ]
        },
        {
            title: "SYSTEM & APPEARANCE",
            items: [
                { label: "Keybinds cheat sheet", keys: ["super", "K"] },
                { label: "Lock screen", keys: ["super", "L"] },
                { label: "Theme switcher", keys: ["super", "C"] },
                { label: "Display & presentation", keys: ["super", "D"] },
                { label: "Random wallpaper", keys: ["super", "W"] },
                { label: "Wallpaper picker", keys: ["super", "shift", "W"] },
                { label: "Toggle night light", keys: ["super", "N"] }
            ]
        },
        {
            title: "MEDIA & HARDWARE",
            items: [
                { label: "Volume up / down", keys: ["vol-up", "/", "vol-down"] },
                { label: "Mute audio", keys: ["vol-mute"] },
                { label: "Play / pause", keys: ["play"] },
                { label: "Previous / next track", keys: ["prev", "/", "next"] },
                { label: "Brightness up / down", keys: ["bright-up", "/", "bright-down"] }
            ]
        }
    ]

    component SectionColumn: Column {
        property var sections: []
        spacing: 16

        Repeater {
            model: sections
            delegate: Column {
                required property var modelData
                width: parent.width
                spacing: 6

                Column {
                    width: parent.width
                    spacing: 5

                    Text {
                        text: modelData.title
                        font.family: Theme.fontUi
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.1
                        color: Theme.fgMuted
                    }

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                Column {
                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: modelData.items
                        delegate: Rectangle {
                            id: bindRow
                            required property var modelData
                            width: parent.width
                            height: 28
                            radius: Theme.radiusSm
                            color: rowHover.hovered ? Theme.hover : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                            HoverHandler {
                                id: rowHover
                            }

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 8

                                Text {
                                    width: Math.max(80, parent.width - keysRow.implicitWidth - 8)
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: modelData.label
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    color: rowHover.hovered ? Theme.fg : Theme.fgSubtle
                                    elide: Text.ElideRight
                                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                                }

                                Row {
                                    id: keysRow
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4

                                    Repeater {
                                        model: modelData.keys
                                        delegate: Row {
                                            required property string modelData
                                            required property int index
                                            readonly property var allKeys: bindRow.modelData.keys
                                            readonly property bool isSlash: modelData === "/"
                                            readonly property bool prevWasSlash: index > 0 && allKeys[index - 1] === "/"
                                            spacing: 4

                                            Text {
                                                visible: index > 0 && !isSlash && !prevWasSlash
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "+"
                                                font.family: Theme.fontUi
                                                font.pixelSize: 10
                                                color: Theme.fgMuted
                                            }

                                            Text {
                                                visible: isSlash
                                                anchors.verticalCenter: parent.verticalCenter
                                                text: "/"
                                                font.family: Theme.fontUi
                                                font.pixelSize: 11
                                                color: Theme.fgMuted
                                            }

                                            Keycap {
                                                visible: !isSlash
                                                anchors.verticalCenter: parent.verticalCenter
                                                token: modelData
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bgGlass
        border.width: Theme.borderWidth
        border.color: Theme.border
        clip: true
        focus: true

        Keys.onEscapePressed: Qt.quit()

        GlassRim {}

        Column {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 14

            // Minimalist header
            Item {
                width: parent.width
                height: 26

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 9

                    Keycap {
                        token: "keyboard"
                        iconSize: 14
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Shortcuts"
                        font.family: Theme.fontUi
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Hyprland"
                        font.family: Theme.fontUi
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Text {
                        text: "Close"
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                        color: Theme.fgMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Keycap {
                        token: "esc"
                        strokeColor: Theme.fgMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // 2-column scrollable body
            Flickable {
                id: viewport
                width: parent.width
                height: parent.height - 26 - 1 - 28
                contentWidth: width
                contentHeight: columnsRow.implicitHeight
                interactive: contentHeight > height
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ScrollBar.vertical: ScrollBar {
                    policy: viewport.contentHeight > viewport.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                }

                Row {
                    id: columnsRow
                    width: viewport.width
                    spacing: 20

                    SectionColumn {
                        id: leftCol
                        width: Math.floor((columnsRow.width - 41) / 2)
                        sections: root.leftSections
                    }

                    Rectangle {
                        width: 1
                        height: Math.max(leftCol.implicitHeight, rightCol.implicitHeight)
                        color: Theme.borderSubtle
                        opacity: 0.7
                    }

                    SectionColumn {
                        id: rightCol
                        width: Math.floor((columnsRow.width - 41) / 2)
                        sections: root.rightSections
                    }
                }
            }
        }
    }
}
