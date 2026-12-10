import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    signal backConfirmed()

    Rectangle {
        anchors.fill: parent
        color: theme.backgroundColor
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ファイル名表示
        Rectangle {
            Layout.fillWidth: true
            height: 32
            color: theme.surfaceColor

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 12
                text: document.filePath ? document.filePath : "Tessera"
                font.family: "M PLUS 1"
                font.weight: Font.Light
                font.pixelSize: 14
                color: theme.textColor
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.right: parent.right
                anchors.rightMargin: 12
                text: document.modified ? qsTr("未保存") : ""
                font.family: "M PLUS 1"
                font.weight: Font.Light
                font.pixelSize: 14
                color: theme.accentColor
            }
        }

        // テキスト編集領域
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true

            TextArea {
                id: textArea
                font.family: "M PLUS 1 Code"
                font.pixelSize: 14
                color: theme.textColor
                background: Rectangle { color: theme.backgroundColor }
                Component.onCompleted: text = document.text
                onTextChanged: {
                    if (text !== document.text) {
                        document.setText(text);
                        document.setModified(true);
                    }
                }
                Connections {
                    target: document
                    function onTextChanged() {
                        if (textArea.text !== document.text)
                            textArea.text = document.text;
                    }
                }
            }
        }

        // ボタンバー
        RowLayout {
            Layout.fillWidth: true
            height: 40
            spacing: 8

            Button {
                text: qsTr("戻る")
                font.family: "M PLUS 1"
                font.weight: Font.Light
                onClicked: {
                    if (document.modified) {
                        confirmDialog.open();
                    } else {
                        root.backConfirmed();
                    }
                }
            }

            Button {
                text: qsTr("保存")
                font.family: "M PLUS 1"
                font.weight: Font.Light
                onClicked: {
                    if (document.filePath) {
                        if (fileManager.writeFile(document.filePath, document.text)) {
                            document.setModified(false);
                        } else {
                            saveErrorDialog.open();
                        }
                    } else {
                        var path = fileManager.saveDialog();
                        if (path) {
                            if (fileManager.writeFile(path, document.text)) {
                                document.setFilePath(path);
                                document.setModified(false);
                                recentFiles.add(path);
                            } else {
                                saveErrorDialog.open();
                            }
                        }
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // テーマ切替
            Button {
                text: theme.themeName === "Dark" ? qsTr("Light") : qsTr("Dark")
                font.family: "M PLUS 1"
                font.weight: Font.Light
                onClicked: {
                    theme.applyTheme(theme.themeName === "Dark" ? "Light" : "Dark");
                }
            }
        }
    }

    Dialog {
        width: 320
        height: 160
        id: confirmDialog
        title: qsTr("未保存の変更")
        standardButtons: Dialog.Yes | Dialog.No
        Label {
            text: qsTr("未保存の変更があります。破棄して戻りますか？")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
        onAccepted: root.backConfirmed()
    }

    Dialog {
        width: 320
        height: 160
        id: saveErrorDialog
        title: qsTr("保存エラー")
        standardButtons: Dialog.Ok
        Label {
            text: qsTr("ファイルの保存に失敗しました。")
            font.family: "M PLUS 1"
            font.weight: Font.Light
        }
    }
}
