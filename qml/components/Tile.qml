import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string label: ""
    property string icon: ""
    property color tileColor: theme.tileColor1

    signal clicked()

    implicitWidth: 150
    implicitHeight: 71
    color: mouseArea.containsMouse ? Qt.lighter(tileColor, 1.2) : tileColor
    radius: 0

    Behavior on color {
        ColorAnimation { duration: 100; easing.type: Easing.OutQuad }
    }

    // Icon (center) - scales with tile
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -Math.max(4, parent.height * 0.1)
        text: root.icon
        font.family: "Material Icons"
        font.pixelSize: Math.max(16, Math.min(parent.width, parent.height) * 0.4)
        color: "#FFFFFF"
    }

    // Label (bottom-right, small)
    Text {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 8
        anchors.bottomMargin: 6
        text: root.label
        font.family: "M PLUS 1"
        font.weight: Font.Light
        font.pixelSize: Math.max(8, Math.min(parent.width, parent.height) * 0.12)
        color: "#FFFFFF"
        opacity: 0.9
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
