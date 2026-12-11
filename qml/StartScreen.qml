import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

Item {
    id: root

    signal newFileRequested()
    signal openFileRequested()
    signal openDirectoryRequested()
    signal openRecentRequested(string path)

    Rectangle {
        anchors.fill: parent
        color: theme.backgroundColor
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 24

        Text {
            text: "Tessera"
            font.family: "M PLUS 1"
            font.weight: Font.Light
            font.pixelSize: 48
            color: theme.textColor
            Layout.alignment: Qt.AlignHCenter
        }

        GridLayout {
            columns: 3
            rowSpacing: 16
            columnSpacing: 16
            Layout.alignment: Qt.AlignHCenter

            Tile {
                label: qsTr("新規作成")
                tileColor: theme.tileColor1
                onClicked: root.newFileRequested()
            }
            Tile {
                label: qsTr("開く")
                tileColor: theme.tileColor2
                onClicked: root.openFileRequested()
            }
            Tile {
                label: qsTr("フォルダ")
                tileColor: theme.tileColor4
                onClicked: root.openDirectoryRequested()
            }
            Tile {
                label: qsTr("最近")
                tileColor: theme.tileColor3
                onClicked: recentDialog.open()
            }
            Tile {
                label: qsTr("設定")
                tileColor: theme.tileColor4
                onClicked: settingsDialog.open()
            }
        }
    }

    // Recent files dialog
    Dialog {
        id: recentDialog
        title: qsTr("最近開いたファイル")
        width: 400
        height: 300
        standardButtons: Dialog.Close

        ScrollView {
            anchors.fill: parent
            ListView {
                model: recentFiles.files
                delegate: ItemDelegate {
                    width: parent ? parent.width : 380
                    text: modelData
                    font.family: "M PLUS 1"
                    font.weight: Font.Light
                    onClicked: {
                        root.openRecentRequested(modelData);
                        recentDialog.close();
                    }
                }
            }
        }
    }

    Dialog {
        id: settingsDialog
        title: qsTr("設定")
        width: 320
        height: 200
        standardButtons: Dialog.Close
        ColumnLayout {
            spacing: 12
            Text {
                text: qsTr("テーマ")
                font.family: "M PLUS 1"
                font.weight: Font.Light
                font.pixelSize: 14
                color: theme.textColor
            }
            RowLayout {
                spacing: 8
                Button {
                    text: "Dark"
                    font.family: "M PLUS 1"
                    font.weight: Font.Light
                    onClicked: theme.applyTheme("Dark")
                }
                Button {
                    text: "Light"
                    font.family: "M PLUS 1"
                    font.weight: Font.Light
                    onClicked: theme.applyTheme("Light")
                }
            }
        }
    }
}
