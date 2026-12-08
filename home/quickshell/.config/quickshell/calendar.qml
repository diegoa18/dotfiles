import QtQuick
import Quickshell
import Quickshell.Hyprland

WaybarPopup {
    id: root

    preferredPopupWidth: 296
    preferredPopupHeight: 288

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

    property date displayedDate: new Date()

    function monthName(month) {
        const months = [
            "January", "February", "March", "April",
            "May", "June", "July", "August",
            "September", "October", "November", "December"
        ]
        return months[month]
    }

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate()
    }

    function firstDay(year, month) {
        return (new Date(year, month, 1).getDay() + 6) % 7
    }

    function previousMonth() {
        displayedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth() - 1, 1)
    }

    function nextMonth() {
        displayedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth() + 1, 1)
    }

    function today() {
        displayedDate = new Date()
    }

    Keys.onEscapePressed: Qt.quit()

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bgGlass
        border.width: Theme.borderWidth
        border.color: Theme.borderSubtle

        GlassRim {}

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Header: <  December 2026  >
            Row {
                width: parent.width
                height: 28

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: prevArea.containsMouse ? Theme.hover : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: prevArea.containsMouse ? Theme.fg : Theme.fgMuted
                        font.pixelSize: 18
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                    }

                    MouseArea {
                        id: prevArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.previousMonth()
                    }
                }

                Item {
                    width: parent.width - 56
                    height: parent.height

                    Text {
                        anchors.centerIn: parent
                        text: root.monthName(root.displayedDate.getMonth()) + " " + root.displayedDate.getFullYear()
                        color: titleArea.containsMouse ? Theme.accent : Theme.fg
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                    }

                    MouseArea {
                        id: titleArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.today()
                    }
                }

                Rectangle {
                    width: 28
                    height: 28
                    radius: 14
                    color: nextArea.containsMouse ? Theme.hover : "transparent"
                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: nextArea.containsMouse ? Theme.fg : Theme.fgMuted
                        font.pixelSize: 18
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                    }

                    MouseArea {
                        id: nextArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.nextMonth()
                    }
                }
            }

            // Días de la semana (jerarquía secundaria)
            Grid {
                width: parent.width
                columns: 7
                rows: 1

                Repeater {
                    model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

                    delegate: Text {
                        width: parent.width / 7
                        height: 20
                        text: modelData
                        color: Theme.fgMuted
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // Grilla de días
            Grid {
                id: calendarGrid
                width: parent.width
                height: 192
                columns: 7
                rows: 6

                property int days: root.daysInMonth(root.displayedDate.getFullYear(), root.displayedDate.getMonth())
                property int start: root.firstDay(root.displayedDate.getFullYear(), root.displayedDate.getMonth())

                Repeater {
                    model: 42

                    delegate: Item {
                        width: calendarGrid.width / 7
                        height: calendarGrid.height / 6

                        property int dayIndex: index - calendarGrid.start
                        property bool validDay: dayIndex >= 1 && dayIndex <= calendarGrid.days
                        property bool isToday:
                            validDay &&
                            dayIndex === new Date().getDate() &&
                            root.displayedDate.getMonth() === new Date().getMonth() &&
                            root.displayedDate.getFullYear() === new Date().getFullYear()

                        Rectangle {
                            anchors.centerIn: parent
                            width: 30
                            height: 30
                            radius: 15
                            visible: validDay

                            color: isToday
                                ? Theme.accentBg
                                : mouseArea.containsMouse ? Theme.hover : "transparent"
                            border.width: isToday ? 1 : 0
                            border.color: Theme.accent
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                            Text {
                                anchors.centerIn: parent
                                text: dayIndex
                                color: isToday ? Theme.accent : Theme.fg
                                font.pixelSize: 12
                                font.weight: isToday ? Font.DemiBold : Font.Normal
                            }

                            MouseArea {
                                id: mouseArea
                                anchors.fill: parent
                                hoverEnabled: true
                            }
                        }
                    }
                }
            }
        }
    }
}
