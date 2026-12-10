import QtQuick
import QtQuick.Controls

Rectangle {
    id: root
    height: 32
    color: theme.surfaceColor

    property string title: "Tessera"

    Text {
        anchors.centerIn: parent
        text: root.title
        font.family: "M PLUS 1"
        font.weight: Font.Light
        font.pixelSize: 14
        color: theme.textColor
    }
}
