import QtQuick
import QtQuick.Controls
import QtQuick.Window

Rectangle {
    id: root

    property string title: "Tessera"
    property Window window: null

    height: 32
    color: theme.surfaceColor

    // Drag handling
    MouseArea {
        id: dragArea
        anchors.fill: parent
        anchors.rightMargin: 120  // leave space for buttons
        cursorShape: Qt.SizeAllCursor
        onPressed: {
            if (root.window) {
                root.window.startSystemMove();
            }
        }
        onDoubleClicked: {
            if (root.window) {
                if (root.window.visibility === Window.Maximized)
                    root.window.showNormal();
                else
                    root.window.showMaximized();
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: root.title
        font.family: "M PLUS 1"
        font.weight: Font.Light
        font.pixelSize: 14
        color: theme.textColor
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        // Minimize
        Rectangle {
            width: 40
            height: 32
            color: minMouse.containsMouse ? theme.backgroundColor : "transparent"
            Text {
                anchors.centerIn: parent
                text: "─"
                font.pixelSize: 12
                color: theme.textColor
            }
            MouseArea {
                id: minMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: { if (root.window) root.window.showMinimized(); }
            }
        }

        // Maximize / Restore
        Rectangle {
            width: 40
            height: 32
            color: maxMouse.containsMouse ? theme.backgroundColor : "transparent"
            Text {
                anchors.centerIn: parent
                text: (root.window && root.window.visibility === Window.Maximized) ? "❐" : "□"
                font.pixelSize: 12
                color: theme.textColor
            }
            MouseArea {
                id: maxMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (root.window) {
                        if (root.window.visibility === Window.Maximized)
                            root.window.showNormal();
                        else
                            root.window.showMaximized();
                    }
                }
            }
        }

        // Close
        Rectangle {
            width: 40
            height: 32
            color: closeMouse.containsMouse ? "#E81123" : "transparent"
            Text {
                anchors.centerIn: parent
                text: "✕"
                font.pixelSize: 12
                color: closeMouse.containsMouse ? "#FFFFFF" : theme.textColor
            }
            MouseArea {
                id: closeMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: { if (root.window) root.window.close(); }
            }
        }
    }
}
