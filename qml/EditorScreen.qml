import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Tessera 1.0

Item {
    id: root

    signal backConfirmed()

    property int explorerWidth: 220
    property bool explorerVisible: document.filePath !== "" || document.directoryMode

    Shortcut {
        sequence: "Ctrl+/"
        onActivated: {
            commandBar.commandVisible = !commandBar.commandVisible;
            if (commandBar.commandVisible)
                commandField.forceActiveFocus();
        }
    }

    function executeCommand(cmd) {
        var parts = cmd.trim().split(/\s+/);
        var action = parts[0].toLowerCase();
        if (action === "theme") {
            if (parts[1] === "dark") theme.applyTheme("Dark");
            else if (parts[1] === "light") theme.applyTheme("Light");
        } else if (action === "save") {
            if (document.filePath) {
                if (fileManager.writeFile(document.filePath, document.text))
                    document.setModified(false);
            } else {
                var path = fileManager.saveDialog();
                if (path && fileManager.writeFile(path, document.text)) {
                    document.setFilePath(path);
                    document.setModified(false);
                    recentFiles.add(path);
                }
            }
        } else if (action === "new") {
            document.clearCurrent();
        } else if (action === "search") {
            searchPanel.searchVisible = true;
            searchField.text = parts.slice(1).join(" ");
            findNext();
        } else if (action === "close") {
            commandBar.commandVisible = false;
        } else if (action === "cd" || action === "opendir") {
            var dir = fileManager.openDirectoryDialog();
            if (dir) {
                document.setDirectoryMode(true);
                fileSystem.setRootPath(dir);
            }
        }
        commandField.text = "";
        commandBar.commandVisible = false;
    }

    // Search/replace functions
    function findNext() {
        var term = searchField.text;
        if (!term) return;
        var text = document.text;
        var start = textArea.selectionEnd > 0 ? textArea.selectionEnd : Math.max(0, textArea.cursorPosition);
        var idx = text.indexOf(term, start);
        if (idx < 0) idx = text.indexOf(term, 0);  // wrap around
        if (idx >= 0) {
            textArea.select(idx, idx + term.length);
        }
    }

    function findPrev() {
        var term = searchField.text;
        if (!term) return;
        var text = document.text;
        var start = textArea.selectionStart > 0 ? textArea.selectionStart - 1 : text.length;
        var idx = text.lastIndexOf(term, start);
        if (idx < 0) idx = text.lastIndexOf(term, text.length);  // wrap around
        if (idx >= 0) {
            textArea.select(idx, idx + term.length);
        }
    }

    function replaceOne() {
        var term = searchField.text;
        var replacement = replaceField.text;
        if (!term) return;
        if (textArea.selectedText === term) {
            var start = textArea.selectionStart;
            var end = textArea.selectionEnd;
            if (start >= 0 && end >= 0) {
                var newText = document.text.substring(0, start) + replacement + document.text.substring(end);
                document.setText(newText);
            }
        }
        findNext();
    }

    function replaceAll() {
        var term = searchField.text;
        var replacement = replaceField.text;
        if (!term) return;
        var newText = document.text.split(term).join(replacement);
        document.setText(newText);
    }

    Rectangle {
        anchors.fill: parent
        color: theme.backgroundColor
    }

    SyntaxHighlighter {
        id: highlighter
    }

    // Connect highlighter to TextArea document and set language
    function updateHighlighter() {
        if (textArea.textDocument) {
            highlighter.setDocument(textArea.textDocument.textDocument);
        }
        highlighter.language = detectLanguage(document.filePath);
    }

    function detectLanguage(path) {
        if (!path) return "plain";
        var ext = path.split('.').pop().toLowerCase();
        if (ext === "cpp" || ext === "h" || ext === "cc" || ext === "cxx") return "cpp";
        if (ext === "qml") return "qml";
        if (ext === "py") return "python";
        return "plain";
    }

    Shortcut {
        sequence: "Ctrl+F"
        onActivated: searchPanel.searchVisible = true
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ツールバー（ファイル名 + 操作ボタン）
        Rectangle {
            Layout.fillWidth: true
            height: 36
            color: theme.surfaceColor

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 4

                Text {
                    text: document.filePath ? document.filePath.split('/').pop() : "Tessera"
                    font.family: "M PLUS 1"
                    font.weight: Font.Light
                    font.pixelSize: 14
                    color: theme.textColor
                    Layout.fillWidth: true
                    elide: Text.ElideMiddle
                }

                Text {
                    text: document.modified ? qsTr("未保存") : ""
                    font.family: "M PLUS 1"
                    font.weight: Font.Light
                    font.pixelSize: 12
                    color: theme.accentColor
                }

                // 戻る
                Rectangle {
                    width: 28
                    height: 28
                    color: backMouse.containsMouse ? theme.backgroundColor : "transparent"
                    radius: 0
                    Text {
                        anchors.centerIn: parent
                        text: "arrow_back"
                        font.family: "Material Icons"
                        font.pixelSize: 16
                        color: theme.textColor
                    }
                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (document.modified) {
                                confirmDialog.open();
                            } else {
                                root.backConfirmed();
                            }
                        }
                    }
                }

                // 保存
                Rectangle {
                    width: 28
                    height: 28
                    color: saveMouse.containsMouse ? theme.backgroundColor : "transparent"
                    radius: 0
                    Text {
                        anchors.centerIn: parent
                        text: "save"
                        font.family: "Material Icons"
                        font.pixelSize: 16
                        color: theme.textColor
                    }
                    MouseArea {
                        id: saveMouse
                        anchors.fill: parent
                        hoverEnabled: true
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
                }

                // テーマ切替
                Rectangle {
                    width: 28
                    height: 28
                    color: themeMouse.containsMouse ? theme.backgroundColor : "transparent"
                    radius: 0
                    Text {
                        anchors.centerIn: parent
                        text: theme.themeName === "Dark" ? "wb_sunny" : "brightness_2"
                        font.family: "Material Icons"
                        font.pixelSize: 16
                        color: theme.textColor
                    }
                    MouseArea {
                        id: themeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            theme.applyTheme(theme.themeName === "Dark" ? "Light" : "Dark");
                        }
                    }
                }
            }
        }

        // 検索/置換パネル
        Rectangle {
            id: searchPanel
            Layout.fillWidth: true
            height: searchVisible ? 72 : 0
            visible: searchVisible
            color: theme.surfaceColor
            clip: true

            property bool searchVisible: false

            Behavior on height {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    TextField {
                        id: searchField
                        Layout.fillWidth: true
                        placeholderText: qsTr("検索")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onAccepted: findNext()
                    }

                    Button {
                        text: qsTr("次へ")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onClicked: findNext()
                    }

                    Button {
                        text: qsTr("前へ")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onClicked: findPrev()
                    }

                    Button {
                        text: qsTr("閉じる")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onClicked: searchPanel.searchVisible = false
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    TextField {
                        id: replaceField
                        Layout.fillWidth: true
                        placeholderText: qsTr("置換")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                    }

                    Button {
                        text: qsTr("置換")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onClicked: replaceOne()
                    }

                    Button {
                        text: qsTr("全置換")
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        onClicked: replaceAll()
                    }
                }
            }
        }

        // テキスト編集領域 + ディレクトリツリー
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // 行番号ガター
            Rectangle {
                id: lineGutter
                Layout.preferredWidth: 40
                Layout.fillHeight: true
                enabled: false
                color: theme.surfaceColor
                border.color: theme.borderColor
                border.width: 1
                clip: true

                property int lineCount: Math.max(1, document.text.split('\n').length)
                property real lineHeight: textArea.contentHeight / Math.max(1, lineCount)

                Column {
                    id: gutterColumn
                    width: parent.width
                    y: textScrollView.contentItem ? -textScrollView.contentItem.contentY : 0
                    spacing: 0

                    Repeater {
                        model: lineGutter.lineCount
                        Text {
                            width: lineGutter.width
                            height: lineGutter.lineHeight
                            text: (index + 1).toString()
                            font.family: "M PLUS 1 Code"
                            font.pixelSize: 14
                            color: theme.secondaryTextColor
                            horizontalAlignment: Text.AlignRight
                            verticalAlignment: Text.AlignVCenter
                            rightPadding: 6
                        }
                    }
                }
            }

            ScrollView {
                id: textScrollView
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                Component.onCompleted: {
                    if (contentItem)
                        contentItem.interactive = false;
                }

            TextArea {
                id: textArea
                wrapMode: TextEdit.NoWrap
                selectByMouse: true
                topPadding: 0
                bottomPadding: 0
                font.family: "M PLUS 1 Code"
                font.pixelSize: 14
                color: theme.textColor
                background: Rectangle { color: theme.backgroundColor }
                Component.onCompleted: {
                    text = document.text;
                    updateHighlighter();
                }
                onTextChanged: {
                    if (text !== document.text) {
                        document.setText(text);
                        document.setModified(true);
                    }
                }

                Keys.onPressed: function(event) {
                    if (event.key === Qt.Key_Slash && (event.modifiers & Qt.ControlModifier)) {
                        commandBar.commandVisible = !commandBar.commandVisible;
                        if (commandBar.commandVisible)
                            commandField.forceActiveFocus();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_PageUp) {
                        // Scroll up by one page
                        var newY = Math.max(0, textScrollView.contentItem.contentY - textScrollView.height);
                        textScrollView.contentItem.contentY = newY;
                        event.accepted = true;
                    } else if (event.key === Qt.Key_PageDown) {
                        // Scroll down by one page
                        var maxY = Math.max(0, textScrollView.contentItem.contentHeight - textScrollView.height);
                        var newY2 = Math.min(maxY, textScrollView.contentItem.contentY + textScrollView.height);
                        textScrollView.contentItem.contentY = newY2;
                        event.accepted = true;
                    }
                }
                Connections {
                    target: document
                    function onFilePathChanged() {
                        updateHighlighter();
                    }
                    function onTextChanged() {
                        if (textArea.text !== document.text)
                            textArea.text = document.text;
                    }
                }
            }
        }

            // スプリッター（幅変更用）
            Rectangle {
                width: explorerVisible ? 4 : 0
                visible: explorerVisible
                Layout.fillHeight: true
                color: splitterMouse.containsMouse ? theme.accentColor : theme.borderColor
                MouseArea {
                    id: splitterMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.SizeHorCursor
                    property int startX: 0
                    property int startWidth: 0
                    onPressed: {
                        startX = mouseX;
                        startWidth = explorerWidth;
                    }
                    onPositionChanged: {
                        if (pressed) {
                            var newWidth = startWidth - (mouseX - startX);
                            if (newWidth >= 120 && newWidth <= 400)
                                explorerWidth = newWidth;
                        }
                    }
                }
            }

            // ディレクトリツリー（右側）
            Rectangle {
                Layout.preferredWidth: explorerVisible ? explorerWidth : 0
                visible: explorerVisible
                Layout.fillHeight: true
                color: theme.surfaceColor
                border.color: theme.borderColor
                border.width: 1
                clip: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    Text {
                        text: fileSystem.rootPath
                        font.family: "M PLUS 1"
                        font.weight: Font.Light
                        font.pixelSize: 12
                        color: theme.textColor
                        Layout.fillWidth: true
                        Layout.margins: 8
                        elide: Text.ElideRight
                        wrapMode: Text.NoWrap
                    }

                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                    TreeView {
                        id: dirTree
                        width: parent.width
                        height: parent.height
                        model: fileSystem.model
                        rootIndex: fileSystem.rootIndex
                        clip: true
                        reuseItems: false
                        contentWidth: width

                        delegate: Item {
                            id: treeDelegate
                            implicitWidth: parent ? parent.width : 220
                            implicitHeight: 24

                            required property int depth
                            required property bool hasChildren
                            required property bool expanded
                            required property int row

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: depth * 16 + 4
                                anchors.rightMargin: 4
                                spacing: 4

                                Text {
                                    text: hasChildren ? (expanded ? "▼" : "▶") : "  "
                                    font.pixelSize: 10
                                    color: theme.textColor
                                    visible: hasChildren || true
                                }

                                Text {
                                    id: treeLabel
                                    text: model.fileName || model.display || ""
                                    font.family: "M PLUS 1"
                                    font.weight: Font.Light
                                    font.pixelSize: 12
                                    color: theme.textColor
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    // Single click: expand/collapse directories
                                    if (hasChildren) {
                                        if (expanded)
                                            dirTree.collapse(index);
                                        else
                                            dirTree.expand(index);
                                    }
                                }
                                onDoubleClicked: {
                                    var path = model.filePath;
                                    if (path && !fileSystem.isDirectory(path)) {
                                        if (fileManager.isBinaryFile(path)) {
                                            binaryWarningDialog.open();
                                            return;
                                        }
                                        var existingIdx = document.findTabByPath(path);
                                        if (existingIdx >= 0) {
                                            document.currentIndex = existingIdx;
                                            fileSystem.setRootPath(path);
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
                                        }
                                    }
                                }
                            }
                        }
                    }
                    }
                }
            }
        }


    }

    // コマンドバー（オーバーレイ、下部に表示）
    Rectangle {
        id: commandBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: commandVisible ? 40 : 0
        visible: commandVisible
        color: theme.surfaceColor
        border.color: theme.borderColor
        border.width: 1
        z: 10
        clip: true

        property bool commandVisible: false

        Behavior on height {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Text {
                text: ">"
                font.family: "M PLUS 1 Code"
                font.pixelSize: 14
                color: theme.accentColor
            }

            TextField {
                id: commandField
                Layout.fillWidth: true
                placeholderText: qsTr("コマンドを入力...")
                font.family: "M PLUS 1 Code"
                font.pixelSize: 12
                onAccepted: executeCommand(text)
                Keys.onEscapePressed: commandBar.commandVisible = false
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
        id: binaryWarningDialog
        title: qsTr("バイナリファイル")
        width: 320
        height: 160
        standardButtons: Dialog.Ok
        Label {
            text: qsTr("このファイルはバイナリファイルの可能性があります。")
            font.family: "M PLUS 1"
            font.weight: Font.Light
            wrapMode: Text.WordWrap
        }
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
