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

        // Horizontal scrollable tile area
        Flickable {
            id: tileFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: tileGrid.implicitWidth
            contentHeight: tileGrid.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded }

            GridLayout {
                id: tileGrid
                columns: 4
                rowSpacing: 8
                columnSpacing: 8

                // Base tile unit: 100x100
                // 1:1 = 100x100, 1:2 = 100x200 (tall), 2:2 = 200x200 (big square)

                // Column 1: large square + small square
                Tile {
                    label: qsTr("新規作成")
                    icon: "note_add"
                    tileColor: theme.tileColor1
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 200
                    Layout.rowSpan: 2
                    Layout.columnSpan: 2
                    onClicked: root.newFileRequested()
                }

                Tile {
                    label: qsTr("開く")
                    icon: "folder_open"
                    tileColor: theme.tileColor2
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 200
                    Layout.rowSpan: 2
                    Layout.columnSpan: 1
                    onClicked: root.openFileRequested()
                }

                Tile {
                    label: qsTr("フォルダ")
                    icon: "folder"
                    tileColor: theme.tileColor3
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 200
                    Layout.rowSpan: 2
                    Layout.columnSpan: 1
                    onClicked: root.openDirectoryRequested()
                }

                Tile {
                    label: qsTr("最近")
                    icon: "history"
                    tileColor: theme.tileColor4
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 100
                    onClicked: recentDialog.open()
                }

                Tile {
                    label: qsTr("設定")
                    icon: "settings"
                    tileColor: theme.accentColor
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 100
                    onClicked: settingsDialog.open()
                }

                Tile {
                    label: qsTr("Tessera")
                    icon: "edit"
                    tileColor: theme.surfaceColor
                    Layout.preferredWidth: 200
                    Layout.preferredHeight: 100
                    Layout.columnSpan: 2
                    onClicked: { }
                }

                Tile {
                    label: qsTr("Light")
                    icon: "wb_sunny"
                    tileColor: theme.tileColor1
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 100
                    onClicked: theme.applyTheme("Light")
                }

                Tile {
                    label: qsTr("Dark")
                    icon: "brightness_2"
                    tileColor: theme.tileColor2
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 100
                    onClicked: theme.applyTheme("Dark")
                }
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
