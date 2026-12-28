import QtQuick

Item {
    anchors.fill: parent
    z: 99

    readonly property real r: parent && parent.radius !== undefined ? parent.radius : Theme.radius

    // 1. Baño de luz superior + rebote interno inferior (volumen líquido)
    Rectangle {
        anchors.fill: parent
        radius: r
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.glassSheen }
            GradientStop { position: 0.32; color: "transparent" }
            GradientStop { position: 0.82; color: "transparent" }
            GradientStop { position: 1.0; color: Theme.glassBounce }
        }
    }

    // 2. Reflejo especular principal en el borde superior
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 1
        anchors.leftMargin: Math.max(4, r * 0.5)
        anchors.rightMargin: Math.max(4, r * 0.5)
        height: 1
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.18; color: Theme.rimLight }
            GradientStop { position: 0.82; color: Theme.rimLight }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // 3. Refracción lateral izquierda (luz cayendo por el bisel)
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.leftMargin: 1
        anchors.topMargin: Math.max(4, r * 0.5)
        anchors.bottomMargin: Math.max(4, r * 0.5)
        width: 1
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.rimSide }
            GradientStop { position: 0.45; color: "transparent" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }

    // 4. Refracción lateral derecha (más sutil)
    Rectangle {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.rightMargin: 1
        anchors.topMargin: Math.max(4, r * 0.5)
        anchors.bottomMargin: Math.max(4, r * 0.5)
        width: 1
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.rimSide }
            GradientStop { position: 0.35; color: "transparent" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
