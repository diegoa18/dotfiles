import QtQuick
import Quickshell
import Quickshell.Hyprland

WaybarPopup {
    id: root

    preferredPopupWidth: 170
    preferredPopupHeight: 178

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

    Keys.onEscapePressed: {
        Qt.quit()
    }

    Rectangle {
        anchors.fill: parent

        radius: 10

        color: Theme.bgGlass

        GlassRim {}
        border.width: 1
        border.color: Theme.borderSubtle

        Column {
            anchors.fill: parent
            anchors.margins: 6

            spacing: 2

            Repeater {
                model: [
                    { label: "Suspend", command: "systemctl suspend" },
                    { label: "Logout", command: "loginctl terminate-user $USER" },
                    { label: "Reboot", command: "systemctl reboot" },
                    { label: "Shutdown", command: "systemctl poweroff" }
                ]

                delegate: Rectangle {
                    width: parent.width
                    height: 40

                    radius: 7

                    color: mouseArea.containsMouse
                        ? Theme.hover
                        : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter

                        text: modelData.label

                        color: Theme.fg
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: mouseArea

                        anchors.fill: parent
                        hoverEnabled: true

                        onClicked: {
                            Quickshell.execDetached([
                                "sh",
                                "-c",
                                modelData.command
                            ])

                            Qt.quit()
                        }
                    }
                }
            }
        }
    }
}
