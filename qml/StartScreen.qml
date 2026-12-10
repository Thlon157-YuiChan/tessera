import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "components"

Item {
    id: root

    signal newFileRequested()
    signal openFileRequested()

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
                onClicked: root.newFileRequested()
            }
            Tile {
                label: qsTr("開く")
                onClicked: root.openFileRequested()
            }
            Tile {
                label: qsTr("設定")
                onClicked: settingsDialog.open()
            }
        }
    }

    Dialog {
        width: 320
        height: 160
        id: settingsDialog
        title: qsTr("設定")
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
