import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string label: ""

    signal clicked()

    width: 160
    height: 120
    color: mouseArea.containsMouse ? theme.surfaceColor : theme.backgroundColor
    border.color: theme.borderColor
    border.width: 1
    radius: 0

    Behavior on color {
        ColorAnimation { duration: 100; easing.type: Easing.OutQuad }
    }

    Text {
        anchors.centerIn: parent
        text: root.label
        font.family: "M PLUS 1"
        font.weight: Font.Light
        font.pixelSize: 20
        color: theme.textColor
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
