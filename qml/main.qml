import QtQuick
import QtQuick.Controls
import QtQuick.Window

ApplicationWindow {
    id: window
    width: 900
    height: 600
    visible: true
    title: document.filePath ? document.filePath : "Tessera"
    flags: Qt.Window | Qt.FramelessWindowHint

    color: theme.backgroundColor

    property bool allowClose: false

    onClosing: function(close) {
        if (allowClose)
            return;
        if (document.modified) {
            close.accepted = false;
            closeConfirmDialog.open();
        }
    }

    // Title bar
    TitleBar {
        id: titleBar
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        title: window.title
        window: window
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

    // Content area (below title bar)
    Item {
        id: contentArea
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        // Custom tab bar (avoids KDE style issues with TabButton)
        Rectangle {
            id: tabBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 32
            color: theme.surfaceColor

            Row {
                anchors.fill: parent
                anchors.leftMargin: 4
                spacing: 2

                Repeater {
                    model: document.tabTitles
                    Rectangle {
                        width: tabText.implicitWidth + 24
                        height: 28
                        anchors.verticalCenter: parent.verticalCenter
                        color: document.currentIndex === index ? theme.backgroundColor : "transparent"
                        border.color: theme.borderColor
                        border.width: 1
                        radius: 0

                        Text {
                            id: tabText
                            anchors.centerIn: parent
                            anchors.horizontalCenterOffset: -8
                            text: modelData
                            font.family: "M PLUS 1"
                            font.weight: Font.Light
                            font.pixelSize: 12
                            color: theme.textColor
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

                Rectangle {
                    width: 28
                    height: 28
                    anchors.verticalCenter: parent.verticalCenter
                    color: "transparent"
                    border.color: theme.borderColor
                    border.width: 1
                    radius: 0
                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        font.pixelSize: 16
                        color: theme.textColor
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: document.newTab()
                    }
                }
            }
        }

        StackView {
            id: stack
            anchors.top: tabBar.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            initialItem: startScreenComponent

            pushEnter: Transition {
                PropertyAnimation {
                    property: "x"
                    from: window.width
                    to: 0
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }
            pushExit: Transition {
                PropertyAnimation {
                    property: "x"
                    from: 0
                    to: -window.width
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }
            popEnter: Transition {
                PropertyAnimation {
                    property: "x"
                    from: -window.width
                    to: 0
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }
            popExit: Transition {
                PropertyAnimation {
                    property: "x"
                    from: 0
                    to: window.width
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    // Resize handles for frameless window
    // Top
    MouseArea {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 4
        cursorShape: Qt.SizeVerCursor
        onPressed: if (window) window.startSystemResize(Qt.TopEdge)
    }
    // Bottom
    MouseArea {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 4
        cursorShape: Qt.SizeVerCursor
        onPressed: if (window) window.startSystemResize(Qt.BottomEdge)
    }
    // Left
    MouseArea {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 4
        cursorShape: Qt.SizeHorCursor
        onPressed: if (window) window.startSystemResize(Qt.LeftEdge)
    }
    // Right
    MouseArea {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 4
        cursorShape: Qt.SizeHorCursor
        onPressed: if (window) window.startSystemResize(Qt.RightEdge)
    }
    // Top-left corner
    MouseArea {
        anchors.top: parent.top
        anchors.left: parent.left
        width: 8
        height: 8
        cursorShape: Qt.SizeFDiagCursor
        onPressed: if (window) window.startSystemResize(Qt.TopEdge | Qt.LeftEdge)
    }
    // Top-right corner
    MouseArea {
        anchors.top: parent.top
        anchors.right: parent.right
        width: 8
        height: 8
        cursorShape: Qt.SizeBDiagCursor
        onPressed: if (window) window.startSystemResize(Qt.TopEdge | Qt.RightEdge)
    }
    // Bottom-left corner
    MouseArea {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: 8
        height: 8
        cursorShape: Qt.SizeBDiagCursor
        onPressed: if (window) window.startSystemResize(Qt.BottomEdge | Qt.LeftEdge)
    }
    // Bottom-right corner
    MouseArea {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: 8
        height: 8
        cursorShape: Qt.SizeFDiagCursor
        onPressed: if (window) window.startSystemResize(Qt.BottomEdge | Qt.RightEdge)
    }

    Dialog {
        id: closeConfirmDialog
        title: qsTr("未保存の変更")
        width: 320
        height: 160
        standardButtons: Dialog.Yes | Dialog.No
        Label {
            text: qsTr("未保存の変更があります。破棄して閉じますか？")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
        onAccepted: {
            window.allowClose = true;
            window.close();
        }
    }

    Dialog {
        id: openErrorDialog
        title: qsTr("開くエラー")
        width: 320
        height: 160
        standardButtons: Dialog.Ok
        Label {
            text: qsTr("ファイルの読み込みに失敗しました。")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
    }

    Component {
        id: startScreenComponent
        StartScreen {
            onNewFileRequested: {
                document.newTab();
                stack.push(editorScreenComponent);
            }
            onOpenFileRequested: {
                var path = fileManager.openDialog();
                if (path) {
                    var content = fileManager.readFile(path);
                    if (fileManager.lastReadOk) {
                        document.setText(content);
                        document.setFilePath(path);
                        document.setModified(false);
                        recentFiles.add(path);
                        stack.push(editorScreenComponent);
                    } else {
                        openErrorDialog.open();
                    }
                }
            }
            onOpenRecentRequested: function(path) {
                var content = fileManager.readFile(path);
                if (fileManager.lastReadOk) {
                    document.setText(content);
                    document.setFilePath(path);
                    document.setModified(false);
                    recentFiles.add(path);
                    stack.push(editorScreenComponent);
                } else {
                    recentFiles.remove(path);
                    openErrorDialog.open();
                }
            }
        }
    }

    Component {
        id: editorScreenComponent
        EditorScreen {
            onBackConfirmed: stack.pop()
        }
    }
}
