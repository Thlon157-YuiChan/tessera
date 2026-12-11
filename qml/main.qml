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
    property bool closeAllInProgress: false

    onClosing: function(close) {
        if (allowClose)
            return;
        if (document.modified) {
            close.accepted = false;
            closeConfirmDialog.open();
        }
    }

    // Keyboard shortcuts
    Shortcut {
        sequence: "Ctrl+T"
        onActivated: document.newTab()
    }

    Shortcut {
        sequence: "Ctrl+W"
        onActivated: {
            if (document.modified) {
                tabCloseDialog.tabIndex = document.currentIndex;
                tabCloseDialog.open();
            } else {
                document.closeCurrentTab();
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+Q"
        onActivated: {
            closeAllInProgress = true;
            closeNextTab();
        }
    }

    function closeNextTab() {
        // Find the last non-home tab
        if (document.tabCount <= 1) {
            closeAllInProgress = false;
            document.currentIndex = 0;
            return;
        }
        var idx = document.tabCount - 1;
        document.currentIndex = idx;
        if (document.modified) {
            tabCloseDialog.tabIndex = idx;
            tabCloseDialog.open();
        } else {
            document.closeTab(idx);
            // Continue closing
            Qt.callLater(closeNextTab);
        }
    }

    Shortcut {
        sequence: "Ctrl+Tab"
        onActivated: {
            if (document.tabCount > 1) {
                document.currentIndex = (document.currentIndex + 1) % document.tabCount;
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+Shift+Tab"
        onActivated: {
            if (document.tabCount > 1) {
                document.currentIndex = (document.currentIndex - 1 + document.tabCount) % document.tabCount;
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+H"
        onActivated: {
            document.currentIndex = 0;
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

    // Content area (below title bar)
    Item {
        id: contentArea
        anchors.top: titleBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        Loader {
            id: contentLoader
            anchors.fill: parent
            sourceComponent: document.isHomeTab ? startScreenComponent : editorScreenComponent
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

    Dialog {
        id: binaryWarningDialog
        title: qsTr("バイナリファイル")
        width: 320
        height: 160
        standardButtons: Dialog.Ok
        Label {
            text: qsTr("このファイルはバイナリファイルの可能性があります。テキストとして開きますか？")
            font.family: "M PLUS 1"
            font.weight: Font.Light
            wrapMode: Text.WordWrap
        }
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
        onAccepted: {
            document.closeTab(tabCloseDialog.tabIndex);
            if (closeAllInProgress)
                Qt.callLater(closeNextTab);
        }
        onRejected: {
            closeAllInProgress = false;
        }
    }

    Component {
        id: startScreenComponent
        StartScreen {
            onNewFileRequested: {
                document.newTab();
            }
            onOpenFileRequested: {
                var path = fileManager.openDialog();
                if (path) {
                    if (fileManager.isBinaryFile(path)) {
                        binaryWarningDialog.open();
                        return;
                    }
                    var content = fileManager.readFile(path);
                    if (fileManager.lastReadOk) {
                        document.newTab();
                        document.setText(content);
                        document.setFilePath(path);
                        document.setModified(false);
                        recentFiles.add(path);
                        fileSystem.setRootPath(path);
                    } else {
                        openErrorDialog.open();
                    }
                }
            }
            onOpenDirectoryRequested: {
                var dir = fileManager.openDirectoryDialog();
                if (dir) {
                    document.newTab(true);
                    fileSystem.setRootPath(dir);
                }
            }
            onOpenRecentRequested: function(path) {
                if (fileManager.isBinaryFile(path)) {
                    binaryWarningDialog.open();
                    return;
                }
                var content = fileManager.readFile(path);
                if (fileManager.lastReadOk) {
                    document.newTab();
                    document.setText(content);
                    document.setFilePath(path);
                    document.setModified(false);
                    recentFiles.add(path);
                    fileSystem.setRootPath(path);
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
            onBackConfirmed: document.currentIndex = 0
        }
    }
}
