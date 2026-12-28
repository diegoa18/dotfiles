import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

PanelWindow {
    id: root

    implicitWidth: 820
    implicitHeight: 540
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell"
    focusable: true

    property var allWallpapers: []
    property var filteredWallpapers: []
    property string currentPath: ""
    property string searchQuery: ""
    property bool loading: true

    HyprlandFocusGrab {
        windows: [root]
        active: true
        onCleared: Qt.quit()
    }

    function updateFilter() {
        const q = root.searchQuery.trim().toLowerCase();
        if (q === "") {
            root.filteredWallpapers = root.allWallpapers;
        } else {
            root.filteredWallpapers = root.allWallpapers.filter(w =>
                w.name.toLowerCase().indexOf(q) !== -1
            );
        }
        if (grid.count > 0) {
            let activeIdx = 0;
            for (let i = 0; i < root.filteredWallpapers.length; i++) {
                if (root.filteredWallpapers[i].path === root.currentPath) {
                    activeIdx = i;
                    break;
                }
            }
            grid.currentIndex = activeIdx;
        }
    }

    function applyWallpaper(path) {
        if (!path) return;
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/set-wallpaper", path]);
        Qt.quit();
    }

    function applyRandom() {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/random-wallpaper"]);
        Qt.quit();
    }

    Process {
        id: loader
        running: true
        command: [
            "python3", "-c",
            "import json, os\n" +
            "d = os.path.join(os.environ.get('XDG_PICTURES_DIR', os.path.expanduser('~/Pictures')), 'wallpaper')\n" +
            "exts = ('.jpg', '.jpeg', '.png', '.webp')\n" +
            "cur = os.path.realpath(os.path.join(d, 'current')) if os.path.exists(os.path.join(d, 'current')) else ''\n" +
            "items = []\n" +
            "os.makedirs(d, exist_ok=True)\n" +
            "for f in sorted(os.listdir(d), key=str.lower):\n" +
            "    p = os.path.join(d, f)\n" +
            "    if f != 'current' and os.path.isfile(p) and f.lower().endswith(exts):\n" +
            "        items.append({'name': f, 'label': os.path.splitext(f)[0], 'path': p, 'url': 'file://' + p})\n" +
            "print(json.dumps({'current': cur, 'items': items}))\n"
        ]

        stdout: StdioCollector {
            id: collector
        }

        onExited: {
            try {
                const data = JSON.parse(collector.text);
                root.currentPath = data.current || "";
                root.allWallpapers = data.items || [];
                root.updateFilter();
            } catch (e) {}
            root.loading = false;
            searchInput.forceActiveFocus();
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius
        color: Theme.bgGlass
        border.width: Theme.borderWidth
        border.color: Theme.borderSubtle
        clip: true

        GlassRim {}

        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            // Header minimalista
            Row {
                width: parent.width
                height: 34
                spacing: 12

                Row {
                    height: parent.height
                    spacing: 8

                    Text {
                        text: "Wallpapers"
                        font.family: Theme.fontUi
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        color: Theme.fg
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: root.filteredWallpapers.length
                        font.family: Theme.fontUi
                        font.pixelSize: 12
                        color: Theme.fgMuted
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Buscador discreto
                Rectangle {
                    width: parent.width - 216
                    height: 32
                    radius: Theme.radiusSm
                    color: Theme.hover
                    border.width: 1
                    border.color: searchInput.activeFocus ? Theme.border : "transparent"
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: "󰍉"
                            font.family: Theme.fontIcon
                            font.pixelSize: 14
                            color: Theme.fgMuted
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Item {
                            width: parent.width - 22
                            height: parent.height

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Search..."
                                font.family: Theme.fontUi
                                font.pixelSize: 12
                                color: Theme.fgMuted
                                visible: searchInput.text === ""
                            }

                            TextInput {
                                id: searchInput
                                anchors.fill: parent
                                verticalAlignment: TextInput.AlignVCenter
                                color: Theme.fg
                                font.family: Theme.fontUi
                                font.pixelSize: 12
                                selectionColor: Theme.border
                                clip: true
                                focus: true

                                onTextChanged: {
                                    root.searchQuery = text;
                                    root.updateFilter();
                                }

                                Keys.onEscapePressed: Qt.quit()
                                Keys.onReturnPressed: {
                                    if (grid.currentIndex >= 0 && grid.currentIndex < root.filteredWallpapers.length) {
                                        root.applyWallpaper(root.filteredWallpapers[grid.currentIndex].path);
                                    }
                                }
                                Keys.onEnterPressed: Keys.onReturnPressed(event)
                                Keys.onRightPressed: {
                                    if (grid.currentIndex < grid.count - 1) grid.currentIndex++;
                                }
                                Keys.onLeftPressed: {
                                    if (grid.currentIndex > 0) grid.currentIndex--;
                                }
                                Keys.onDownPressed: {
                                    if (grid.currentIndex + 3 < grid.count) grid.currentIndex += 3;
                                    else if (grid.count > 0) grid.currentIndex = grid.count - 1;
                                }
                                Keys.onUpPressed: {
                                    if (grid.currentIndex - 3 >= 0) grid.currentIndex -= 3;
                                    else if (grid.count > 0) grid.currentIndex = 0;
                                }
                            }
                        }
                    }
                }

                // Botón Random (estilo ghost)
                Rectangle {
                    width: 84
                    height: 32
                    radius: Theme.radiusSm
                    color: randMouse.containsMouse ? Theme.hover : "transparent"
                    border.width: 1
                    border.color: randMouse.containsMouse ? Theme.border : Theme.borderSubtle
                    anchors.verticalCenter: parent.verticalCenter
                    Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                    Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                    Row {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "󰒟"
                            font.family: Theme.fontIcon
                            font.pixelSize: 13
                            color: Theme.fgSubtle
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Text {
                            text: "Random"
                            font.family: Theme.fontUi
                            font.pixelSize: 12
                            color: Theme.fgSubtle
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    MouseArea {
                        id: randMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.applyRandom()
                    }
                }
            }

            // Separador fino
            Rectangle {
                width: parent.width
                height: 1
                color: Theme.borderSubtle
            }

            // Estado vacío / cargando
            Item {
                width: parent.width
                height: parent.height - 60
                visible: root.loading || root.filteredWallpapers.length === 0

                Text {
                    anchors.centerIn: parent
                    text: root.loading ? "Loading wallpapers..." : "No wallpapers match your search"
                    font.family: Theme.fontUi
                    font.pixelSize: 13
                    color: Theme.fgMuted
                }
            }

            // Cuadrícula limpia (3 columnas, 16:9)
            GridView {
                id: grid
                width: parent.width
                height: parent.height - 60
                visible: !root.loading && root.filteredWallpapers.length > 0
                cellWidth: Math.floor(width / 3)
                cellHeight: 168
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.filteredWallpapers
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

                delegate: Item {
                    width: grid.cellWidth
                    height: grid.cellHeight

                    property bool isSelected: GridView.isCurrentItem
                    property bool isActive: modelData.path === root.currentPath

                    Rectangle {
                        id: card
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: Theme.radiusSm
                        color: cardMouse.containsMouse || isSelected ? Theme.hover : "transparent"
                        border.width: 1
                        border.color: isSelected
                            ? Theme.fgSubtle
                            : (isActive ? Theme.border : "transparent")
                        Behavior on color { ColorAnimation { duration: Theme.animDuration } }
                        Behavior on border.color { ColorAnimation { duration: Theme.animDuration } }

                        Column {
                            anchors.fill: parent
                            anchors.margins: 6
                            spacing: 6

                            // Miniatura 16:9
                            Rectangle {
                                width: parent.width
                                height: parent.height - 22
                                radius: 6
                                color: Theme.glassControl
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    source: modelData.url
                                    fillMode: Image.PreserveAspectCrop
                                    sourceSize.width: 360
                                    sourceSize.height: 202
                                    asynchronous: true
                                    cache: true
                                }

                                // Indicador discreto de fondo activo
                                Rectangle {
                                    visible: isActive
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 6
                                    height: 18
                                    width: activeRow.implicitWidth + 12
                                    radius: 9
                                    color: Theme.bgGlass
                                    border.width: 1
                                    border.color: Theme.border

                                    Row {
                                        id: activeRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Rectangle {
                                            width: 5
                                            height: 5
                                            radius: 3
                                            color: Theme.fgSubtle
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            text: "Active"
                                            font.family: Theme.fontUi
                                            font.pixelSize: 10
                                            font.weight: Font.Medium
                                            color: Theme.fgSubtle
                                        }
                                    }
                                }
                            }

                            // Nombre del archivo
                            Text {
                                width: parent.width
                                text: modelData.label
                                font.family: Theme.fontUi
                                font.pixelSize: 11
                                font.weight: isSelected || isActive ? Font.DemiBold : Font.Normal
                                color: isSelected || isActive ? Theme.fg : Theme.fgMuted
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: grid.currentIndex = index
                            onClicked: root.applyWallpaper(modelData.path)
                        }
                    }
                }
            }
        }
    }
}
