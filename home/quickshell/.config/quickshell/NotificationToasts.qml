import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    id: root

    property bool dndEnabled: false
    property var notifRefs: ({})
    property int nextSeq: 0

    readonly property var ephemeralKeywords: ["Wallpaper", "Screenshot", "Volume", "Brightness", "Power profile"]
    property double lastSoundMs: 0
    readonly property var silentApps: [
        "discord", "vesktop", "webcord", "armcord",
        "spotify", "mpv", "vlc", "playerctl",
        "timer", "ocr", "color picker", "theme", "projects"
    ]
    readonly property var silentSummaryKeywords: [
        "theme", "now playing", "color copied", "text copied", "timer finished"
    ]

    ListModel {
        id: toastModel
    }

    Process {
        id: dndCheck
        command: ["sh", "-c", "[ -f \"$HOME/.local/state/dotfiles/dnd\" ] && cat \"$HOME/.local/state/dotfiles/dnd\" || echo false"]
        stdout: StdioCollector {
            onStreamFinished: root.dndEnabled = (text.trim() === "true")
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: dndCheck.running = true
    }

    Timer {
        interval: 250
        running: toastModel.count > 0
        repeat: true
        onTriggered: {
            const now = Date.now();
            for (let i = toastModel.count - 1; i >= 0; i--) {
                const item = toastModel.get(i);
                if (now >= item.expiresAt) {
                    delete root.notifRefs[item.uid];
                    toastModel.remove(i);
                }
            }
        }
    }

    function isEphemeral(summary) {
        for (let i = 0; i < root.ephemeralKeywords.length; i++) {
            if (summary.indexOf(root.ephemeralKeywords[i]) !== -1) return true;
        }
        return false;
    }

    function shouldPlaySound(appName, summary) {
        if (root.isEphemeral(summary)) return false;

        const app = (appName || "").toLowerCase();
        for (let i = 0; i < root.silentApps.length; i++) {
            if (app.indexOf(root.silentApps[i]) !== -1) return false;
        }

        const sum = (summary || "").toLowerCase();
        for (let i = 0; i < root.silentSummaryKeywords.length; i++) {
            if (sum.indexOf(root.silentSummaryKeywords[i]) !== -1) return false;
        }

        const now = Date.now();
        if (now - root.lastSoundMs < 800) return false;
        root.lastSoundMs = now;
        return true;
    }

    function resolveImage(n) {
        const candidate = (n.image && n.image !== "") ? n.image : (n.appIcon || "");
        if (candidate.startsWith("image://") || candidate.startsWith("file://") || candidate.startsWith("http://") || candidate.startsWith("https://")) return candidate;
        if (candidate.startsWith("/")) return "file://" + candidate;
        return "";
    }

    function saveToHistory(n) {
        const payload = JSON.stringify({
            id: Date.now() + Math.floor(Math.random() * 1000),
            appname: n.appName || "System",
            summary: n.summary || "",
            body: (n.body || "").replace(/<[^>]*>?/gm, ""),
            timestamp: Math.floor(Date.now() / 1000)
        });

        Quickshell.execDetached([
            "python3", "-c",
            "import json, os, sys; p = os.path.expanduser('~/.local/state/dotfiles/notifications.json'); " +
            "os.makedirs(os.path.dirname(p), exist_ok=True); " +
            "data = json.load(open(p)) if os.path.exists(p) else []; " +
            "data.insert(0, json.loads(sys.argv[1])); " +
            "json.dump(data[:20], open(p, 'w'))",
            payload
        ]);
    }

    function dismissToast(uid) {
        for (let i = 0; i < toastModel.count; i++) {
            if (toastModel.get(i).uid === uid) {
                if (root.notifRefs[uid]) {
                    root.notifRefs[uid].dismiss();
                    delete root.notifRefs[uid];
                }
                toastModel.remove(i);
                break;
            }
        }
    }

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: n => {
            n.tracked = true;
            root.saveToHistory(n);

            if (root.dndEnabled && n.urgency !== NotificationUrgency.Critical) {
                return;
            }

            const appName = n.appName || "System";
            const summary = n.summary || "";
            const body = (n.body || "").replace(/<[^>]*>?/gm, "");
            const imageUrl = root.resolveImage(n);
            const isCritical = (n.urgency === NotificationUrgency.Critical);
            const timeoutMs = isCritical ? 8000
                            : n.urgency === NotificationUrgency.Low ? 4000 : 6000;
            const expiresAt = Date.now() + timeoutMs;

            if (root.isEphemeral(summary)) {
                for (let i = 0; i < toastModel.count; i++) {
                    const existing = toastModel.get(i);
                    if (existing.summary === summary && existing.appName === appName) {
                        root.notifRefs[existing.uid] = n;
                        toastModel.set(i, {
                            uid: existing.uid,
                            appName: appName,
                            summary: summary,
                            body: body,
                            imageUrl: imageUrl,
                            isCritical: isCritical,
                            expiresAt: expiresAt
                        });
                        return;
                    }
                }
            }

            if (root.shouldPlaySound(appName, summary)) {
                Quickshell.execDetached([Quickshell.env("HOME") + "/.local/bin/play-ui-sound", "notify"]);
            }

            const uid = "t_" + Date.now() + "_" + (root.nextSeq++);
            root.notifRefs[uid] = n;
            toastModel.insert(0, {
                uid: uid,
                appName: appName,
                summary: summary,
                body: body,
                imageUrl: imageUrl,
                isCritical: isCritical,
                expiresAt: expiresAt
            });

            while (toastModel.count > 5) {
                const lastIdx = toastModel.count - 1;
                const lastUid = toastModel.get(lastIdx).uid;
                delete root.notifRefs[lastUid];
                toastModel.remove(lastIdx);
            }
        }
    }

    PanelWindow {
        id: overlay
        visible: toastModel.count > 0
        anchors {
            top: true
            right: true
        }
        margins {
            top: 34
            right: 18
        }
        implicitWidth: 344
        implicitHeight: tray.height
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay

        Rectangle {
            id: tray
            width: 344
            height: trayCol.implicitHeight + 12
            radius: Theme.radius
            color: Theme.bgGlass
            border.width: Theme.borderWidth
            border.color: Theme.borderSubtle
            clip: true

            GlassRim {}

            Column {
                id: trayCol
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 6
                spacing: 2

                Repeater {
                    model: toastModel

                    delegate: Item {
                        width: trayCol.width
                        height: (index > 0 ? 5 : 0) + rowCard.height

                        Rectangle {
                            visible: index > 0
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            height: 1
                            color: Theme.borderSubtle
                        }

                        Rectangle {
                            id: rowCard
                            y: index > 0 ? 5 : 0
                            width: parent.width
                            height: Math.max(textCol.implicitHeight, thumbFrame.visible ? thumbFrame.height : 0) + 20
                            radius: Theme.radiusSm
                            color: rowMouse.containsMouse ? Theme.hover : "transparent"
                            Behavior on color { ColorAnimation { duration: Theme.animDuration } }

                            Rectangle {
                                visible: model.isCritical
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                anchors.leftMargin: 4
                                anchors.topMargin: 8
                                anchors.bottomMargin: 8
                                width: 3
                                radius: 2
                                color: Theme.critical
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.leftMargin: model.isCritical ? 14 : 10
                                anchors.rightMargin: 12
                                spacing: 10

                                Item {
                                    id: thumbFrame
                                    visible: model.imageUrl !== ""
                                    width: 44
                                    height: 44
                                    anchors.verticalCenter: parent.verticalCenter

                                    Image {
                                        id: thumbImg
                                        anchors.fill: parent
                                        source: model.imageUrl
                                        fillMode: Image.PreserveAspectCrop
                                        sourceSize.width: 88
                                        sourceSize.height: 88
                                        asynchronous: true
                                        visible: false
                                    }

                                    Rectangle {
                                        id: thumbMask
                                        anchors.fill: parent
                                        radius: Theme.radiusSm
                                        visible: false
                                        layer.enabled: true
                                    }

                                    MultiEffect {
                                        anchors.fill: thumbImg
                                        source: thumbImg
                                        maskEnabled: true
                                        maskSource: thumbMask
                                    }

                                    Rectangle {
                                        anchors.fill: parent
                                        radius: Theme.radiusSm
                                        color: "transparent"
                                        border.width: 1
                                        border.color: Theme.borderSubtle
                                    }
                                }

                                Column {
                                    id: textCol
                                    width: parent.width - (thumbFrame.visible ? thumbFrame.width + 10 : 0)
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3

                                    Row {
                                        width: parent.width
                                        spacing: 8

                                        Text {
                                            text: model.summary
                                            color: Theme.fg
                                            font.family: Theme.fontUi
                                            font.pixelSize: 13
                                            font.weight: Font.DemiBold
                                            width: appLabel.visible ? parent.width - appLabel.implicitWidth - 8 : parent.width
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            id: appLabel
                                            visible: model.appName !== ""
                                                && model.appName !== "System"
                                                && model.appName !== "notify-send"
                                                && model.appName !== model.summary
                                            text: model.appName
                                            color: Theme.fgMuted
                                            font.family: Theme.fontUi
                                            font.pixelSize: 11
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                    }

                                    Text {
                                        visible: model.body !== ""
                                        text: model.body
                                        color: Theme.fgSubtle
                                        font.family: Theme.fontUi
                                        font.pixelSize: 12
                                        width: parent.width
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 3
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: root.dismissToast(model.uid)
                            }
                        }
                    }
                }
            }
        }
    }
}
