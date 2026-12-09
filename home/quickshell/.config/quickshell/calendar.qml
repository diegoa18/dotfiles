import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

WaybarPopup {
    id: root

    preferredPopupWidth: 580
    preferredPopupHeight: 392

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

    property date nowDate: new Date()
    property date displayedDate: new Date()
    property date selectedDate: new Date()
    property bool pickerOpen: false

    property var tasksByDate: ({})
    property var weatherData: ({ ok: false })
    property var timerState: ({ active: false })
    property int timerRemainingSec: 0

    readonly property string helperBin: Quickshell.env("HOME") + "/.local/bin/calendar-helper"

    readonly property var shortMonths: [
        "Jan", "Feb", "Mar", "Apr", "May", "Jun",
        "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
    ]

    readonly property var fullMonths: [
        "January", "February", "March", "April",
        "May", "June", "July", "August",
        "September", "October", "November", "December"
    ]

    readonly property var worldZones: [
        { label: "UTC", tz: "UTC" },
        { label: "NYC", tz: "America/New_York" },
        { label: "TYO", tz: "Asia/Tokyo" }
    ]

    function pad2(n) {
        return n < 10 ? "0" + n : "" + n
    }

    function dateKey(d) {
        return d.getFullYear() + "-" + pad2(d.getMonth() + 1) + "-" + pad2(d.getDate())
    }

    function sameDay(a, b) {
        return a.getFullYear() === b.getFullYear() &&
               a.getMonth() === b.getMonth() &&
               a.getDate() === b.getDate()
    }

    function isAtToday() {
        return displayedDate.getFullYear() === nowDate.getFullYear() &&
               displayedDate.getMonth() === nowDate.getMonth() &&
               sameDay(selectedDate, nowDate)
    }

    function daysInMonth(year, month) {
        return new Date(year, month + 1, 0).getDate()
    }

    function firstDay(year, month) {
        return new Date(year, month, 1).getDay()
    }

    function previousMonth() {
        displayedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth() - 1, 1)
    }

    function nextMonth() {
        displayedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth() + 1, 1)
    }

    function goToday() {
        const d = new Date()
        displayedDate = d
        selectedDate = d
        pickerOpen = false
    }

    function selectDay(day) {
        selectedDate = new Date(displayedDate.getFullYear(), displayedDate.getMonth(), day)
    }

    function selectedDayTasks() {
        const list = tasksByDate[dateKey(selectedDate)]
        return Array.isArray(list) ? list : []
    }

    function dayTaskSummary(day) {
        const key = displayedDate.getFullYear() + "-" + pad2(displayedDate.getMonth() + 1) + "-" + pad2(day)
        const list = tasksByDate[key]
        if (!Array.isArray(list) || list.length === 0)
            return 0
        for (let i = 0; i < list.length; i++) {
            if (!list[i].done)
                return 2 // has pending tasks
        }
        return 1 // all done
    }

    function formatSelectedHeading() {
        const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
        return days[selectedDate.getDay()] + ", " + shortMonths[selectedDate.getMonth()] + " " + selectedDate.getDate()
    }

    function formatCountdown(sec) {
        const m = Math.floor(sec / 60)
        const s = sec % 60
        return pad2(m) + ":" + pad2(s)
    }

    function formatWorldTime(tz) {
        if (tz === "UTC")
            return pad2(nowDate.getUTCHours()) + ":" + pad2(nowDate.getUTCMinutes())
        try {
            return new Intl.DateTimeFormat("en-GB", {
                timeZone: tz,
                hour: "2-digit",
                minute: "2-digit",
                hour12: false
            }).format(nowDate)
        } catch (e) {
            return "--:--"
        }
    }

    function syncTimerCountdown() {
        if (timerState && timerState.active && timerState.end_ms) {
            const diff = Math.ceil((timerState.end_ms - Date.now()) / 1000)
            if (diff > 0) {
                timerRemainingSec = diff
            } else {
                timerRemainingSec = 0
                timerState = { active: false }
            }
        } else {
            timerRemainingSec = 0
        }
    }

    function runTaskCmd(args) {
        if (taskProc.running)
            return
        taskProc.command = [helperBin].concat(args)
        taskProc.running = true
    }

    function startQuickTimer(mins) {
        if (timerProc.running || !mins || mins <= 0)
            return
        timerProc.command = [helperBin, "timer-start", String(mins), mins + "m Timer"]
        timerProc.running = true
    }

    function stopQuickTimer() {
        if (timerProc.running)
            return
        timerProc.command = [helperBin, "timer-stop"]
        timerProc.running = true
    }

    function addCurrentTask() {
        const text = taskInput.text.trim()
        if (!text)
            return
        taskInput.text = ""
        runTaskCmd(["task-add", dateKey(selectedDate), text])
    }

    Process {
        id: stateProc
        running: true
        command: [root.helperBin, "state"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const data = JSON.parse(this.text)
                    if (data.tasks)
                        root.tasksByDate = data.tasks
                    if (data.weather)
                        root.weatherData = data.weather
                    if (data.timer) {
                        root.timerState = data.timer
                        root.syncTimerCountdown()
                    }
                    if (data.weather_stale && !weatherProc.running)
                        weatherProc.running = true
                } catch (e) {}
            }
        }
    }

    Process {
        id: weatherProc
        running: false
        command: [root.helperBin, "weather"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const w = JSON.parse(this.text)
                    if (w && w.ok)
                        root.weatherData = w
                } catch (e) {}
            }
        }
    }

    Process {
        id: taskProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.tasksByDate = JSON.parse(this.text)
                } catch (e) {}
            }
        }
    }

    Process {
        id: timerProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.timerState = JSON.parse(this.text)
                    root.syncTimerCountdown()
                } catch (e) {}
            }
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            root.nowDate = new Date()
            root.syncTimerCountdown()
        }
    }

    Keys.onEscapePressed: {
        if (root.pickerOpen) {
            root.pickerOpen = false
        } else {
            Qt.quit()
        }
    }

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

            // Top Weather & Date Bar
            Row {
                width: parent.width
                height: 28
                spacing: 8

                Row {
                    width: parent.width - todayBtnWrap.width - 8
                    height: parent.height
                    spacing: 8

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.weatherData.ok ? root.weatherData.icon : "󰖐"
                        color: Theme.accent
                        font.family: Theme.fontIcon
                        font.pixelSize: 16
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.weatherData.ok
                            ? (root.weatherData.temp + "°C · " + root.weatherData.desc)
                            : "Loading weather..."
                        color: Theme.fg
                        font.family: Theme.fontUi
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: root.weatherData.ok
                        text: root.weatherData.ok
                            ? (root.weatherData.city + " · Feels " + root.weatherData.feels + "° · H " + root.weatherData.max + "° L " + root.weatherData.min + "°")
                            : ""
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }

                Item {
                    id: todayBtnWrap
                    width: root.isAtToday() ? 0 : 54
                    height: 24
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root.isAtToday()

                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radiusSm
                        color: todayBtnArea.containsMouse ? Theme.hover : Theme.accentBg
                        border.width: 1
                        border.color: Theme.borderSubtle
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                        Text {
                            anchors.centerIn: parent
                            text: "Today"
                            color: Theme.accent
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }

                        MouseArea {
                            id: todayBtnArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.goToday()
                        }
                    }
                }
            }

            // Hairline separator
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Main two-column area: Calendar (left) + Agenda (right)
            Row {
                width: parent.width
                height: parent.height - 88
                spacing: 14

                // LEFT: Calendar / Quick Month-Year Picker
                Column {
                    width: 268
                    height: parent.height
                    spacing: 10

                    // Month Header
                    Row {
                        width: parent.width
                        height: 26

                        Rectangle {
                            width: 26
                            height: 26
                            radius: 13
                            color: prevArea.containsMouse ? Theme.hover : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                            Text {
                                anchors.centerIn: parent
                                text: "‹"
                                color: prevArea.containsMouse ? Theme.fg : Theme.fgMuted
                                font.pixelSize: 17
                            }

                            MouseArea {
                                id: prevArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.pickerOpen) {
                                        root.displayedDate = new Date(root.displayedDate.getFullYear() - 1, root.displayedDate.getMonth(), 1)
                                    } else {
                                        root.previousMonth()
                                    }
                                }
                            }
                        }

                        Item {
                            width: parent.width - 52
                            height: parent.height

                            Rectangle {
                                anchors.centerIn: parent
                                width: titleLabel.implicitWidth + 16
                                height: 24
                                radius: Theme.radiusSm
                                color: titleArea.containsMouse || root.pickerOpen ? Theme.hover : "transparent"
                                Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                                Text {
                                    id: titleLabel
                                    anchors.centerIn: parent
                                    text: root.pickerOpen
                                        ? ("" + root.displayedDate.getFullYear())
                                        : (root.fullMonths[root.displayedDate.getMonth()] + " " + root.displayedDate.getFullYear())
                                    color: titleArea.containsMouse || root.pickerOpen ? Theme.accent : Theme.fg
                                    font.family: Theme.fontUi
                                    font.pixelSize: 13
                                    font.weight: Font.DemiBold
                                }
                            }

                            MouseArea {
                                id: titleArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.pickerOpen = !root.pickerOpen
                            }
                        }

                        Rectangle {
                            width: 26
                            height: 26
                            radius: 13
                            color: nextArea.containsMouse ? Theme.hover : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                            Text {
                                anchors.centerIn: parent
                                text: "›"
                                color: nextArea.containsMouse ? Theme.fg : Theme.fgMuted
                                font.pixelSize: 17
                            }

                            MouseArea {
                                id: nextArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (root.pickerOpen) {
                                        root.displayedDate = new Date(root.displayedDate.getFullYear() + 1, root.displayedDate.getMonth(), 1)
                                    } else {
                                        root.nextMonth()
                                    }
                                }
                            }
                        }
                    }

                    // Month Picker Grid (visible when header clicked)
                    Grid {
                        visible: root.pickerOpen
                        width: parent.width
                        height: parent.height - 36
                        columns: 3
                        rows: 4
                        rowSpacing: 8
                        columnSpacing: 8

                        Repeater {
                            model: root.shortMonths

                            delegate: Rectangle {
                                width: (parent.width - 16) / 3
                                height: (parent.height - 24) / 4
                                radius: Theme.radiusSm
                                readonly property bool isCurMonth: index === root.displayedDate.getMonth()
                                color: isCurMonth
                                    ? Theme.accentBg
                                    : (mArea.containsMouse ? Theme.hover : "transparent")
                                border.width: isCurMonth ? 1 : 0
                                border.color: Theme.accent
                                Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: isCurMonth ? Theme.accent : Theme.fg
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                    font.weight: isCurMonth ? Font.DemiBold : Font.Normal
                                }

                                MouseArea {
                                    id: mArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.displayedDate = new Date(root.displayedDate.getFullYear(), index, 1)
                                        root.pickerOpen = false
                                    }
                                }
                            }
                        }
                    }

                    // Weekday Names
                    Grid {
                        visible: !root.pickerOpen
                        width: parent.width
                        columns: 7
                        rows: 1

                        Repeater {
                            model: ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

                            delegate: Text {
                                width: parent.width / 7
                                height: 18
                                text: modelData
                                color: Theme.fgMuted
                                font.family: Theme.fontUi
                                font.pixelSize: 11
                                font.weight: Font.Medium
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    // Days Grid
                    Grid {
                        id: calendarGrid
                        visible: !root.pickerOpen
                        width: parent.width
                        height: parent.height - 64
                        columns: 7
                        rows: 6

                        property int days: root.daysInMonth(root.displayedDate.getFullYear(), root.displayedDate.getMonth())
                        property int start: root.firstDay(root.displayedDate.getFullYear(), root.displayedDate.getMonth())

                        Repeater {
                            model: 42

                            delegate: Item {
                                width: calendarGrid.width / 7
                                height: calendarGrid.height / 6

                                property int dayIndex: index - calendarGrid.start + 1
                                property bool validDay: dayIndex >= 1 && dayIndex <= calendarGrid.days
                                property bool isToday:
                                    validDay &&
                                    dayIndex === root.nowDate.getDate() &&
                                    root.displayedDate.getMonth() === root.nowDate.getMonth() &&
                                    root.displayedDate.getFullYear() === root.nowDate.getFullYear()
                                property bool isSelected:
                                    validDay &&
                                    dayIndex === root.selectedDate.getDate() &&
                                    root.displayedDate.getMonth() === root.selectedDate.getMonth() &&
                                    root.displayedDate.getFullYear() === root.selectedDate.getFullYear()
                                property int taskState: validDay ? root.dayTaskSummary(dayIndex) : 0

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 30
                                    height: 30
                                    radius: 15
                                    visible: validDay

                                    color: isToday
                                        ? Theme.accentBg
                                        : isSelected
                                            ? Theme.hover
                                            : mouseArea.containsMouse ? Theme.hover : "transparent"
                                    border.width: isToday || isSelected ? 1 : 0
                                    border.color: isToday ? Theme.accent : Theme.fgMuted
                                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                                    Text {
                                        anchors.centerIn: parent
                                        anchors.verticalCenterOffset: taskState > 0 ? -2 : 0
                                        text: dayIndex
                                        color: isToday ? Theme.accent : Theme.fg
                                        font.family: Theme.fontUi
                                        font.pixelSize: 12
                                        font.weight: isToday || isSelected ? Font.DemiBold : Font.Normal
                                    }

                                    Rectangle {
                                        visible: taskState > 0
                                        width: 4
                                        height: 4
                                        radius: 2
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 3
                                        color: taskState === 2 ? Theme.accent : Theme.fgDisabled
                                    }

                                    MouseArea {
                                        id: mouseArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.selectDay(dayIndex)
                                    }
                                }
                            }
                        }
                    }
                }

                // Vertical Divider
                Rectangle {
                    width: 1
                    height: parent.height
                    color: Theme.borderSubtle
                }

                // RIGHT: Day Agenda / Local Tasks
                Column {
                    width: parent.width - 268 - 29
                    height: parent.height
                    spacing: 8

                    Row {
                        width: parent.width
                        height: 22

                        Text {
                            width: parent.width - 36
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.formatSelectedHeading()
                            color: Theme.fg
                            font.family: Theme.fontUi
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        Text {
                            width: 36
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignRight
                            text: root.selectedDayTasks().length > 0
                                ? (root.selectedDayTasks().length + "")
                                : ""
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
                    }

                    // Quick add task input
                    Rectangle {
                        width: parent.width
                        height: 30
                        radius: Theme.radiusSm
                        color: taskInput.activeFocus ? Theme.hover : "transparent"
                        border.width: 1
                        border.color: taskInput.activeFocus ? Theme.accent : Theme.border
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                        Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            text: "Add task and press Enter..."
                            color: Theme.fgDisabled
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                            visible: taskInput.text.length === 0
                        }

                        TextInput {
                            id: taskInput
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            color: Theme.fg
                            selectionColor: Theme.accentBg
                            selectedTextColor: Theme.fg
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                            clip: true
                            Keys.onReturnPressed: root.addCurrentTask()
                            Keys.onEnterPressed: root.addCurrentTask()
                            Keys.onEscapePressed: {
                                if (text.length > 0) {
                                    text = ""
                                } else {
                                    focus = false
                                    Qt.quit()
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.IBeamCursor
                            onPressed: function(mouse) {
                                taskInput.forceActiveFocus()
                                mouse.accepted = false
                            }
                        }
                    }

                    // Task list
                    Item {
                        width: parent.width
                        height: parent.height - 68

                        Text {
                            anchors.centerIn: parent
                            visible: root.selectedDayTasks().length === 0
                            text: "No tasks for this day"
                            color: Theme.fgDisabled
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }

                        ListView {
                            id: taskList
                            anchors.fill: parent
                            clip: true
                            spacing: 4
                            model: root.selectedDayTasks()

                            delegate: Rectangle {
                                width: taskList.width
                                height: 28
                                radius: Theme.radiusSm
                                color: rowArea.containsMouse || delArea.containsMouse ? Theme.hover : "transparent"
                                Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    Rectangle {
                                        width: 14
                                        height: 14
                                        radius: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: modelData.done ? Theme.accentBg : "transparent"
                                        border.width: 1
                                        border.color: modelData.done ? Theme.accent : Theme.fgMuted

                                        Text {
                                            anchors.centerIn: parent
                                            visible: modelData.done
                                            text: "✓"
                                            color: Theme.accent
                                            font.pixelSize: 10
                                            font.weight: Font.Bold
                                        }
                                    }

                                    Text {
                                        width: parent.width - 44
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.text
                                        color: modelData.done ? Theme.fgDisabled : Theme.fgSubtle
                                        font.family: Theme.fontUi
                                        font.pixelSize: 11
                                        font.strikeout: modelData.done
                                        elide: Text.ElideRight
                                    }

                                    Item {
                                        width: 18
                                        height: 24
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.centerIn: parent
                                            text: "×"
                                            color: delArea.containsMouse ? Theme.critical : Theme.fgDisabled
                                            font.pixelSize: 13
                                        }

                                        MouseArea {
                                            id: delArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.runTaskCmd([
                                                "task-delete",
                                                root.dateKey(root.selectedDate),
                                                modelData.id
                                            ])
                                        }
                                    }
                                }

                                MouseArea {
                                    id: rowArea
                                    anchors.fill: parent
                                    anchors.rightMargin: 24
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.runTaskCmd([
                                        "task-toggle",
                                        root.dateKey(root.selectedDate),
                                        modelData.id
                                    ])
                                }
                            }
                        }
                    }
                }
            }

            // Hairline separator
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Bottom Bar: Quick Timer (left) + World Clocks (right)
            Row {
                width: parent.width
                height: 26
                spacing: 8

                // Quick Timer
                Row {
                    width: parent.width - worldRow.width - 8
                    height: parent.height
                    spacing: 6

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "󰔛"
                        color: root.timerState.active ? Theme.accent : Theme.fgMuted
                        font.family: Theme.fontIcon
                        font.pixelSize: 13
                    }

                    // Active timer view
                    Row {
                        visible: root.timerState.active === true
                        height: parent.height
                        spacing: 8

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.formatCountdown(root.timerRemainingSec)
                            color: Theme.accent
                            font.family: Theme.fontUi
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }

                        Rectangle {
                            width: 48
                            height: 20
                            radius: Theme.radiusSm
                            anchors.verticalCenter: parent.verticalCenter
                            color: stopArea.containsMouse ? Theme.hover : "transparent"
                            border.width: 1
                            border.color: stopArea.containsMouse ? Theme.critical : Theme.border
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                            Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                            Text {
                                anchors.centerIn: parent
                                text: "Stop"
                                color: stopArea.containsMouse ? Theme.critical : Theme.fgSubtle
                                font.family: Theme.fontUi
                                font.pixelSize: 10
                            }

                            MouseArea {
                                id: stopArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.stopQuickTimer()
                            }
                        }
                    }

                    // Presets + custom minutes
                    Row {
                        visible: !root.timerState.active
                        height: parent.height
                        spacing: 4

                        Repeater {
                            model: [5, 15, 25]

                            delegate: Rectangle {
                                width: 32
                                height: 20
                                radius: Theme.radiusSm
                                anchors.verticalCenter: parent.verticalCenter
                                color: presetArea.containsMouse ? Theme.hover : "transparent"
                                border.width: 1
                                border.color: presetArea.containsMouse ? Theme.fgMuted : Theme.border
                                Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }
                                Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData + "m"
                                    color: presetArea.containsMouse ? Theme.fg : Theme.fgSubtle
                                    font.family: Theme.fontUi
                                    font.pixelSize: 10
                                }

                                MouseArea {
                                    id: presetArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.startQuickTimer(modelData)
                                }
                            }
                        }

                        Rectangle {
                            width: 42
                            height: 20
                            radius: Theme.radiusSm
                            anchors.verticalCenter: parent.verticalCenter
                            color: customTimerInput.activeFocus ? Theme.hover : "transparent"
                            border.width: 1
                            border.color: customTimerInput.activeFocus ? Theme.accent : Theme.border
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                            Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                            Text {
                                anchors.centerIn: parent
                                text: "min"
                                color: Theme.fgDisabled
                                font.family: Theme.fontUi
                                font.pixelSize: 10
                                visible: customTimerInput.text.length === 0
                            }

                            TextInput {
                                id: customTimerInput
                                anchors.fill: parent
                                horizontalAlignment: TextInput.AlignHCenter
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg
                                font.family: Theme.fontUi
                                font.pixelSize: 10
                                maximumLength: 3
                                validator: IntValidator { bottom: 1; top: 999 }
                                Keys.onReturnPressed: {
                                    const m = parseInt(text, 10)
                                    if (!isNaN(m) && m > 0) {
                                        text = ""
                                        focus = false
                                        root.startQuickTimer(m)
                                    }
                                }
                                Keys.onEnterPressed: {
                                    const m = parseInt(text, 10)
                                    if (!isNaN(m) && m > 0) {
                                        text = ""
                                        focus = false
                                        root.startQuickTimer(m)
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.IBeamCursor
                                onPressed: function(mouse) {
                                    customTimerInput.forceActiveFocus()
                                    mouse.accepted = false
                                }
                            }
                        }
                    }
                }

                // World Clocks
                Row {
                    id: worldRow
                    height: parent.height
                    spacing: 10

                    Repeater {
                        model: root.worldZones

                        delegate: Row {
                            height: parent.height
                            spacing: 4

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.label
                                color: Theme.fgMuted
                                font.family: Theme.fontUi
                                font.pixelSize: 10
                                font.weight: Font.Medium
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.formatWorldTime(modelData.tz)
                                color: Theme.fgSubtle
                                font.family: Theme.fontUi
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }
}
