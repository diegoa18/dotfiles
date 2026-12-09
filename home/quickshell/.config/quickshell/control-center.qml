import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

WaybarPopup {
    id: root

    preferredPopupWidth: 280
    preferredPopupHeight: content.implicitHeight + 28
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: true

    HyprlandFocusGrab {
        windows: [root]
        active: true
        onCleared: Qt.quit()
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

        Column {
            id: content
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 14
            spacing: 8

            Text {
                text: "Control Center"
                color: Theme.fg
                font.pixelSize: 15
                font.bold: true
                padding: 4
            }

            Rectangle { width: parent.width; height: 1; color: Theme.border }

            Repeater {
                model: [
                    { name: (Quickshell.env("DOTFILES_CC_AUDIO") || "0%"), module: "pulseaudio", icon: "\uf028", action: "audio-popup" },
                    { name: (Quickshell.env("DOTFILES_CC_BATTERY") || "100%"), module: "battery", icon: "\uf240", action: "battery-popup" },
                    { name: (Quickshell.env("DOTFILES_CC_BLUETOOTH") || "Off"), module: "custom/bluetooth", icon: "\uf294", action: "bluetooth-popup" },
                    { name: (Quickshell.env("DOTFILES_CC_BRIGHTNESS") || "50%"), module: "backlight", icon: "󰃠", action: "brightness-popup" },
                    { name: (Quickshell.env("DOTFILES_CC_NETWORK") || "Disconnected"), module: "network", icon: "\uf1eb", action: "network-popup" }
                ]

                delegate: Rectangle {
                    width: parent.width
                    height: 48
                    radius: 8
                    color: mouseArea.containsMouse ? Theme.hover : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                    Row {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 12

                        Text {
                            text: modelData.icon
                            font.family: Theme.fontIcon
                            font.pixelSize: 16
                            color: Theme.accent
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                        }

                        Text {
                            text: modelData.name
                            color: Theme.fg
                            font.pixelSize: 13
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 80
                        }
                    }

                    ToolButton {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 40
                        background: null
                        
                        contentItem: Text {
                            text: "󰐃"
                            font.family: Theme.fontIcon
                            font.pixelSize: 16
                            color: parent.hovered ? Theme.accent : Theme.fg
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        onClicked: {
                            Quickshell.execDetached(["sh", "-c", "~/.local/bin/waybar-pin toggle " + modelData.module])
                        }
                    }

                    MouseArea {
                        id: mouseArea
                        anchors.fill: parent
                        anchors.rightMargin: 40 
                        hoverEnabled: true
                        onClicked: {
                            Quickshell.execDetached(["sh", "-c", "~/.local/bin/" + modelData.action])
                            Qt.quit()
                        }
                    }
                }
            }
        }
    }
}
