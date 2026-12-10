import QtQuick
import QtQuick.Controls

ApplicationWindow {
    id: window
    width: 900
    height: 600
    visible: true
    title: document.filePath ? document.filePath : "Tessera"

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

    Dialog {
        width: 320
        height: 160
        id: closeConfirmDialog
        title: qsTr("未保存の変更")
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
        width: 320
        height: 160
        id: openErrorDialog
        title: qsTr("開くエラー")
        standardButtons: Dialog.Ok
        Label {
            text: qsTr("ファイルの読み込みに失敗しました。")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
    }

    StackView {
        id: stack
        anchors.fill: parent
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

    Component {
        id: startScreenComponent
        StartScreen {
            onNewFileRequested: {
                document.clear();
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
                        stack.push(editorScreenComponent);
                    } else {
                        openErrorDialog.open();
                    }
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
