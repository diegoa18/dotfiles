import QtQuick

Rectangle {
    id: root

    property string token: ""
    property color strokeColor: Theme.fg
    property int iconSize: 13

    readonly property bool isIcon: iconSvgBody(token) !== ""

    implicitHeight: 22
    implicitWidth: Math.max(22, contentLoader.implicitWidth + (isIcon ? 10 : 12))
    radius: 6
    color: Theme.glassControl
    border.width: 1
    border.color: Theme.borderSubtle

    function hexRgb(c) {
        const r = Math.round(c.r * 255).toString(16).padStart(2, "0");
        const g = Math.round(c.g * 255).toString(16).padStart(2, "0");
        const b = Math.round(c.b * 255).toString(16).padStart(2, "0");
        return "#" + r + g + b;
    }

    function iconSvgBody(name) {
        switch (name) {
        case "super":
            // Command loop (⌘) lineart
            return '<path d="M15 6v12a3 3 0 1 0 3-3H6a3 3 0 1 0 3 3V6a3 3 0 1 0-3 3h12a3 3 0 1 0-3-3"/>';
        case "shift":
            // Hollow up arrow (⇧)
            return '<path d="M12 4l7 8h-4v8H9v-8H5l7-8z"/>';
        case "ctrl":
            // Up chevron (⌃)
            return '<path d="M6 15l6-7 6 7"/>';
        case "alt":
            // Option symbol (⌥)
            return '<path d="M3 6h5l6 12h7M14 6h7"/>';
        case "space":
            // Bottom bracket (␣)
            return '<path d="M4 13v3a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-3"/>';
        case "return":
            // Enter arrow (⏎)
            return '<path d="M18 6v6a2 2 0 0 1-2 2H6m0 0l4-4m-4 4l4 4"/>';
        case "tab":
            // Tab arrow (⇥)
            return '<path d="M4 12h12m0 0l-4-4m4 4l-4 4M20 6v12"/>';
        case "esc":
            // Circle with exit arrow (⎋)
            return '<path d="M12 5a7 7 0 1 1-7 7"/><path d="M5 5l6 6"/><path d="M5 9V5h4"/>';
        case "backspace":
            // Backspace outline (⌫)
            return '<path d="M9 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H9l-6-6 6-6z"/><path d="M13 10l4 4m0-4l-4 4"/>';
        case "print":
            // Minimal viewfinder / screenshot frame
            return '<path d="M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2"/><circle cx="12" cy="12" r="2.5"/>';
        case "left":
            return '<path d="M17 12H7m0 0l4-4m-4 4l4 4"/>';
        case "right":
            return '<path d="M7 12h10m0 0l-4-4m4 4l-4 4"/>';
        case "up":
            return '<path d="M12 17V7m0 0l-4 4m4-4l4 4"/>';
        case "down":
            return '<path d="M12 7v10m0 0l-4-4m4 4l4-4"/>';
        case "arrows":
            // 4-way minimal directional arrows
            return '<path d="M12 3v18M3 12h18M9 6l3-3 3 3M9 18l3 3 3-3M6 9l-3 3 3 3M18 9l3 3-3 3"/>';
        case "lmb":
            // Mouse outline with left button divider & indicator
            return '<rect x="6" y="3" width="12" height="18" rx="6"/><path d="M12 3v7M6 10h12"/><circle cx="9.2" cy="6.8" r="1.1"/>';
        case "rmb":
            // Mouse outline with right button divider & indicator
            return '<rect x="6" y="3" width="12" height="18" rx="6"/><path d="M12 3v7M6 10h12"/><circle cx="14.8" cy="6.8" r="1.1"/>';
        case "vol-up":
            return '<path d="M5 10v4h4l5 4V6l-5 4H5z"/><path d="M17.5 9.5a3.5 3.5 0 0 1 0 5"/><path d="M20 7.5a6.5 6.5 0 0 1 0 9"/>';
        case "vol-down":
            return '<path d="M5 10v4h4l5 4V6l-5 4H5z"/><path d="M17.5 9.5a3.5 3.5 0 0 1 0 5"/>';
        case "vol-mute":
            return '<path d="M5 10v4h4l5 4V6l-5 4H5z"/><path d="M17 9.5l4 5m0-5l-4 5"/>';
        case "play":
            return '<path d="M6 6.5l7 5.5-7 5.5V6.5zM16 7v10M19.5 7v10"/>';
        case "prev":
            return '<path d="M6 7v10M18 7l-8 5 8 5V7z"/>';
        case "next":
            return '<path d="M18 7v10M6 7l8 5-8 5V7z"/>';
        case "bright-up":
            return '<circle cx="12" cy="12" r="3.5"/><path d="M12 3v2.5M12 18.5V21M3 12h2.5M18.5 12H21M5.6 5.6l1.8 1.8M16.6 16.6l1.8 1.8M18.4 5.6l-1.8 1.8M7.4 16.6l-1.8 1.8"/>';
        case "bright-down":
            return '<circle cx="12" cy="12" r="3.5"/><path d="M12 5v1.5M12 17.5V19M5 12h1.5M17.5 12H19"/>';
        case "keyboard":
            return '<rect x="3" y="6" width="18" height="12" rx="2.5"/><path d="M7 10h.01M10.3 10h.01M13.7 10h.01M17 10h.01M8 14h8"/>';
        default:
            return "";
        }
    }

    function buildSvgUri(name, colorVal) {
        const body = iconSvgBody(name);
        if (!body)
            return "";
        const hex = hexRgb(colorVal);
        const svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="' +
            hex + '" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">' +
            body + "</svg>";
        return "data:image/svg+xml;utf8," + encodeURIComponent(svg);
    }

    // Subtle specular top hairline inside keycap
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: 3
        anchors.rightMargin: 3
        height: 1
        color: Theme.rimSide
        opacity: 0.75
    }

    Item {
        id: contentLoader
        anchors.centerIn: parent
        implicitWidth: root.isIcon ? root.iconSize : labelText.implicitWidth
        implicitHeight: root.isIcon ? root.iconSize : labelText.implicitHeight

        Image {
            anchors.centerIn: parent
            visible: root.isIcon
            width: root.iconSize
            height: root.iconSize
            source: root.isIcon ? root.buildSvgUri(root.token, root.strokeColor) : ""
            sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        Text {
            id: labelText
            anchors.centerIn: parent
            visible: !root.isIcon
            text: root.token
            font.family: Theme.fontUi
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.strokeColor
        }
    }
}
