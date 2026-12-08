import QtQuick

Item {
    anchors.fill: parent
    z: 99

    // 1. Baño de luz superior (volumen de cristal tipo iOS / Nava OS)
    Rectangle {
        anchors.fill: parent
        radius: parent.parent ? parent.parent.radius : Theme.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.glassSheen }
            GradientStop { position: 0.35; color: "transparent" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // 2. Reflejo especular difuminado en el borde superior (sin cortes bruscos)
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: 4
        anchors.rightMargin: 4
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.22; color: Theme.rimLight }
            GradientStop { position: 0.78; color: Theme.rimLight }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
