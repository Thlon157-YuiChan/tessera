import QtQuick
import QtQuick.Controls
import QtQuick.Window

Rectangle {
    id: root

    property string title: "Tessera"
    property Window window: null

    height: 36
    color: theme.titleBarColor

    // Drag area (empty space)
    MouseArea {
        anchors.fill: parent
        anchors.rightMargin: 140  // leave space for window controls
        cursorShape: Qt.SizeAllCursor
        onPressed: {
            if (root.window) root.window.startSystemMove();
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

    Row {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: windowControls.left
        spacing: 0
        clip: true

        Repeater {
            model: document ? document.tabTitles : []
            Rectangle {
                width: Math.min(tabLabel.implicitWidth + 28, 180)
                height: 32
                anchors.verticalCenter: parent.verticalCenter
                color: document.currentIndex === index ? theme.accentColor : "transparent"
                border.color: document.currentIndex === index ? theme.accentColor : "transparent"
                border.width: 1
                radius: 0

                Row {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        id: tabLabel
                        text: modelData.replace(" *", "")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        color: document.currentIndex === index ? "#FFFFFF" : theme.textColor
                        elide: Text.ElideRight
                        width: Math.min(implicitWidth, 140)
                    }

                    // Modified indicator
                    Rectangle {
                        width: 6
                        height: 6
                        radius: 3
                        color: theme.accentColor
                        visible: modelData.indexOf(" *") >= 0
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: document.currentIndex = index
                    onDoubleClicked: {
                        if (document.modified && document.currentIndex === index) {
                            tabCloseDialog.tabIndex = index;
                            tabCloseDialog.open();
                        } else {
                            document.closeTab(index);
                        }
                    }
                }
            }
        }

        // New tab button
        Rectangle {
            width: 28
            height: 28
            anchors.verticalCenter: parent.verticalCenter
            color: newTabMouse.containsMouse ? theme.backgroundColor : "transparent"
            radius: 0

            Text {
                anchors.centerIn: parent
                text: "+"
                font.pixelSize: 16
                color: theme.textColor
            }

            MouseArea {
                id: newTabMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: document.newTab()
            }
        }
    }

    // Window controls
    Row {
        id: windowControls
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        spacing: 0

        // Minimize
        Rectangle {
            width: 40
            height: parent.height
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
            height: parent.height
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
            height: parent.height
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

    // Fallback title when no tabs
    Text {
        anchors.centerIn: parent
        visible: !document || document.tabCount === 0
        text: root.title
        font.family: "M PLUS 1"
        font.weight: Font.Light
        font.pixelSize: 14
        color: theme.textColor
    }

    Dialog {
        id: tabCloseDialog
        property int tabIndex: -1
        title: qsTr("未保存の変更")
        width: 320
        height: 160
        standardButtons: Dialog.Yes | Dialog.No
        Label {
            text: qsTr("未保存の変更があります。破棄して閉じますか？")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
        onAccepted: document.closeTab(tabCloseDialog.tabIndex)
    }
}
