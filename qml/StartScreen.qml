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

    // Windows 8 style: left-aligned title + grid of vibrant tiles
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 40
        spacing: 20

        Text {
            text: "Tessera"
            font.family: "M PLUS 1"
            font.weight: Font.Light
            font.pixelSize: 42
            color: theme.textColor
        }

        GridLayout {
            columns: 6
            rowSpacing: 8
            columnSpacing: 8
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignCenter

            // Row 1: Large tiles
            Tile {
                label: qsTr("新規作成")
                icon: "note_add"
                tileColor: theme.tileColor1
                Layout.columnSpan: 2
                Layout.rowSpan: 2
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.minimumHeight: 60
                onClicked: root.newFileRequested()
            }

            Tile {
                label: qsTr("開く")
                icon: "folder_open"
                tileColor: theme.tileColor2
                Layout.columnSpan: 2
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.minimumHeight: 40
                onClicked: root.openFileRequested()
            }

            Tile {
                label: qsTr("フォルダ")
                icon: "folder"
                tileColor: theme.tileColor3
                Layout.columnSpan: 2
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.minimumHeight: 40
                onClicked: root.openDirectoryRequested()
            }

            // Row 2: Medium tiles
            Tile {
                label: qsTr("最近")
                icon: "history"
                tileColor: theme.tileColor4
                Layout.columnSpan: 2
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.minimumHeight: 40
                onClicked: recentDialog.open()
            }

            Tile {
                label: qsTr("設定")
                icon: "settings"
                tileColor: theme.accentColor
                Layout.columnSpan: 2
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 60
                Layout.minimumHeight: 40
                onClicked: settingsDialog.open()
            }

            // Row 3: Wide tiles
            Tile {
                label: qsTr("Tessera")
                icon: "note_add"
                tileColor: theme.surfaceColor
                Layout.columnSpan: 4
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 120
                Layout.minimumHeight: 40
                onClicked: { }
            }

            Tile {
                label: qsTr("Light")
                icon: "wb_sunny"
                tileColor: theme.tileColor1
                Layout.columnSpan: 1
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 40
                Layout.minimumHeight: 40
                onClicked: theme.applyTheme("Light")
            }

            Tile {
                label: qsTr("Dark")
                icon: "brightness_2"
                tileColor: theme.tileColor2
                Layout.columnSpan: 1
                Layout.rowSpan: 1
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 40
                Layout.minimumHeight: 40
                onClicked: theme.applyTheme("Dark")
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

            Text {
                text: qsTr("タイルパレット")
                font.family: "M PLUS 1"
                font.weight: Font.Light
                font.pixelSize: 14
                color: theme.textColor
            }

            RowLayout {
                spacing: 4
                Repeater {
                    model: theme.availableTilePalettes()
                    Button {
                        text: modelData
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 11
                        onClicked: theme.applyTilePalette(modelData)
                    }
                }
            }
        }
    }
}
