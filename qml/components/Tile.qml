import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string label: ""
    property color tileColor: theme.tileColor1

    signal clicked()

    implicitWidth: 150
    implicitHeight: 71
    color: mouseArea.containsMouse ? Qt.lighter(tileColor, 1.2) : tileColor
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
        color: "#FFFFFF"
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
