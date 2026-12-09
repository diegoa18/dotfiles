import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Hyprland

WaybarPopup {
    id: root

    preferredPopupWidth: 320
    preferredPopupHeight: content.implicitHeight + 28
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    aboveWindows: true
    focusable: true
    readonly property int initialBrightness: Number(Quickshell.env("DOTFILES_BRIGHTNESS")) || 50
    readonly property int initialNightTemp: Number(Quickshell.env("DOTFILES_NIGHT_TEMP")) || 6500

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
            spacing: 16

            Text {
                text: "󰃠  Screen"
                color: Theme.fg
                font.pixelSize: 15
                font.bold: true
                padding: 4
            }

            Rectangle { width: parent.width; height: 1; color: Theme.border }

            Column {
                width: parent.width
                spacing: 8

                Row {
                    width: parent.width
                    Text {
                        text: "󰃠"
                        font.family: Theme.fontIcon
                        font.pixelSize: 16
                        color: Theme.fg
                        width: 24
                    }
                    Text {
                        text: "Brightness"
                        color: Theme.fg
                        font.pixelSize: 13
                        width: parent.width - 60
                    }
                    Text {
                        text: Math.round(brightSlider.value) + "%"
                        color: Theme.fgMuted
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignRight
                    }
                }

                Slider {
                    id: brightSlider
                    width: parent.width
                    height: 20
                    padding: 0
                    from: 1
                    to: 100
                    value: root.initialBrightness
                    stepSize: 1

                    background: Rectangle {
                        x: brightSlider.leftPadding
                        y: brightSlider.topPadding + brightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 6
                        width: brightSlider.availableWidth
                        height: implicitHeight
                        radius: height / 2
                        color: Theme.border

                        Rectangle {
                            width: Math.max(height, brightSlider.visualPosition * parent.width)
                            height: parent.height
                            radius: height / 2
                            color: Theme.fg
                            opacity: brightSlider.pressed ? 1.0 : 0.92
                        }
                    }

                    handle: Item {
                        implicitWidth: 0
                        implicitHeight: 0
                    }

                    onMoved: {
                        Quickshell.execDetached(["sh", "-c", "~/.local/bin/screen-manager set-brightness " + Math.round(value)])
                    }
                }
            }

            Column {
                width: parent.width
                spacing: 8

                Row {
                    width: parent.width
                    Text {
                        text: nightSlider.value < 6000 ? "󰖔" : "󰖨"
                        font.family: Theme.fontIcon
                        font.pixelSize: 16
                        color: nightSlider.value < 6000 ? Theme.peach : Theme.fg
                        width: 24
                    }
                    Text {
                        text: "Night Light"
                        color: Theme.fg
                        font.pixelSize: 13
                        width: parent.width - 70
                    }
                    Text {
                        text: nightSlider.value < 6400 ? Math.round(nightSlider.value) + "K" : "Off"
                        color: Theme.fgMuted
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignRight
                    }
                }

                Slider {
                    id: nightSlider
                    width: parent.width
                    height: 20
                    padding: 0
                    from: 3000
                    to: 6500
                    value: root.initialNightTemp
                    stepSize: 100

                    background: Item {
                        x: nightSlider.leftPadding
                        y: nightSlider.topPadding + nightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 6
                        width: nightSlider.availableWidth
                        height: implicitHeight

                        Rectangle {
                            anchors.fill: parent
                            radius: height / 2
                            opacity: 0.25
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0.0; color: Theme.peach }
                                GradientStop { position: 1.0; color: Theme.fg }
                            }
                        }

                        Item {
                            width: Math.max(height, nightSlider.visualPosition * parent.width)
                            height: parent.height
                            clip: true

                            Rectangle {
                                width: nightSlider.availableWidth
                                height: parent.height
                                radius: height / 2
                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop { position: 0.0; color: Theme.peach }
                                    GradientStop { position: 1.0; color: Theme.fg }
                                }
                            }
                        }
                    }

                    handle: Item {
                        implicitWidth: 0
                        implicitHeight: 0
                    }

                    onPressedChanged: {
                        if (!pressed) {
                            var temp = Math.round(value);
                            var action = (temp >= 6400) ? "off" : temp;
                            Quickshell.execDetached(["sh", "-c", "~/.local/bin/screen-manager set-nightlight " + action])
                        }
                    }
                }
            }
        }
    }
}
