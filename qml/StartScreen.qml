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
        anchors.margins: 20
        spacing: 12

        Text {
            text: "Tessera"
            font.family: "M PLUS 1"
            font.weight: Font.Light
            font.pixelSize: 42
            color: theme.textColor
        }

        // Horizontal scrollable tile area - column-based layout
        Flickable {
            id: tileFlick
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: tileRow.implicitWidth
            contentHeight: tileRow.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            onContentXChanged: { showTimer.restart(); hScrollBar.opacity = 1; }
            onMovementStarted: { showTimer.stop(); hScrollBar.opacity = 1; }
            onMovementEnded: { showTimer.restart(); }
            ScrollBar.horizontal: ScrollBar {
                id: hScrollBar
                policy: ScrollBar.AsNeeded
                interactive: true
                opacity: 0
                Behavior on opacity { NumberAnimation { duration: 300 } }

                // Show on scroll or mouse hover
                onPositionChanged: { showTimer.restart(); opacity = 1; }
                onSizeChanged: { showTimer.restart(); opacity = 1; }

                Timer {
                    id: showTimer
                    interval: 1500
                    onTriggered: hScrollBar.opacity = 0
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: { showTimer.stop(); hScrollBar.opacity = 1; }
                    onExited: { showTimer.restart(); }
                }
            }

            property real scaleFactor: height / 308
            property real baseUnit: 100 * Math.max(0.3, scaleFactor)

            Row {
                id: tileRow
                spacing: tileFlick.baseUnit * 0.04

                // Column 1: large square + small square
                Column {
                    spacing: tileFlick.baseUnit * 0.04

                    Tile {
                        label: qsTr("新規作成")
                        icon: "note_add"
                        tileColor: theme.tileColor1
                        width: tileFlick.baseUnit * 2
                        height: tileFlick.baseUnit * 2
                        onClicked: root.newFileRequested()
                    }

                    Tile {
                        label: qsTr("Light")
                        icon: "wb_sunny"
                        tileColor: theme.tileColor1
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit
                        onClicked: theme.applyTheme("Light")
                    }
                }

                // Column 2: tall + small + small
                Column {
                    spacing: tileFlick.baseUnit * 0.04

                    Tile {
                        label: qsTr("開く")
                        icon: "folder_open"
                        tileColor: theme.tileColor2
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit * 2
                        onClicked: root.openFileRequested()
                    }

                    Tile {
                        label: qsTr("Dark")
                        icon: "brightness_2"
                        tileColor: theme.tileColor2
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit
                        onClicked: theme.applyTheme("Dark")
                    }
                }

                // Column 3: tall + small + small
                Column {
                    spacing: tileFlick.baseUnit * 0.04

                    Tile {
                        label: qsTr("フォルダ")
                        icon: "folder"
                        tileColor: theme.tileColor3
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit * 2
                        onClicked: root.openDirectoryRequested()
                    }

                    Tile {
                        label: qsTr("最近")
                        icon: "history"
                        tileColor: theme.tileColor4
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit
                        onClicked: recentDialog.open()
                    }
                }

                // Column 4: small + small + tall
                Column {
                    spacing: tileFlick.baseUnit * 0.04

                    Tile {
                        label: qsTr("設定")
                        icon: "settings"
                        tileColor: theme.accentColor
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit
                        onClicked: settingsDialog.open()
                    }

                    Tile {
                        label: qsTr("Tessera")
                        icon: "edit"
                        tileColor: theme.surfaceColor
                        width: tileFlick.baseUnit
                        height: tileFlick.baseUnit * 2
                        onClicked: { }
                    }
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
