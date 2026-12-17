import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../i18n/i18n.js" as I18n

Window {
    id: contextFloatWindow
    width: 700
    height: 600
    minimumWidth: 500
    minimumHeight: 400
    title: I18n.t("toolContextFloat", appSettings.language) + (windowTag.length > 0 ? " - " + windowTag : "") + (alwaysOnTop ? " [" + I18n.t("contextFloatPinned", appSettings.language) + "]" : "")
    flags: alwaysOnTop ? (Qt.Window | Qt.WindowTitleHint | Qt.WindowCloseButtonHint | Qt.WindowStaysOnTopHint) : Qt.Window
    modality: Qt.NonModal
    
    // 窗口标签
    property string windowTag: ""
    
    // 置顶状态
    property bool alwaysOnTop: false
    
    // 撤销/重做栈
    property var undoStack: []
    property var redoStack: []
    property bool isUndoRedo: false
    property int maxUndoSteps: 50
    property var insertPresets: [
        {
            title: I18n.t("contextFloatInsertEightHonors", appSettings.language),
            content: "### 荣辱观\n以认真查阅为荣，以暗猜接口为耻；\n以寻求确认为荣，以模糊执行为耻；\n以人类确认为荣，以盲想业务为耻；\n以复用现有为荣，以创造接口为耻；\n以主动测试为荣，以跳过验证为耻；\n以遵循规范为荣，以破坏架构为耻；\n以诚实无知为荣，以假装理解为耻；\n以谨慎重构为荣，以盲目修改为耻。"
        },
        {
            title: I18n.t("contextFloatInsertChineseAnswer", appSettings.language),
            content: "### 用中文回答\n- 思考过程使用中文显示\n- 选项询问使用中文询问\n- 结果使用中文总结\n- 只要是需要用户看懂的地方都使用中文回答"
        },
        {
            title: I18n.t("contextFloatInsertLocalTools", appSettings.language),
            content: "### 自动检查本地工具\n- 开始执行前先检查当前可用的本地工具、Skill、MCP、插件和项目脚本\n- 优先使用项目已有工具链和本地能力，不要盲目手写重复实现\n- 如果存在更适合的专用工具，先说明用途再调用\n- 工具不可用或权限不足时，明确说明原因并选择稳妥替代方案"
        },
        {
            title: I18n.t("contextFloatInsertEnterpriseImportance", appSettings.language),
            content: "### 企业级重要性\n- 这是线上项目，任何修改都要按生产级标准处理\n- 优先保证稳定性、兼容性、数据安全和可回滚性\n- 不做无关重构，不引入未经确认的破坏性变更\n- 修改后必须进行必要验证，并清楚说明验证结果和残余风险"
        }
    ]
    
    // 默认内容
    property string defaultContent: "牢记项目目标和基本要求，执行当前操作！每句话的时候我都会提醒你，请严格！

### 项目实现目标
[这里总是设计总目标]


### 计划步骤（当前在第X步）
1. 此操作暂无计划，请替我直接进行当前操作的规划

### 架构方式
- 使用XXX和XXX进行开发
- 前端引入XXX
- 后端引入XXX
- 最终CMAKE构建

### 行为约束
- 清晰逻辑，具有一定大局观
- 编辑的代码要有一定的规范、中文、易懂的注释，并且特殊概念要加以说明
- 设计完善的项目控制台日志，方便定位问题和杜绝玄学问题（难以定位的问题）
- 全局代码风格一致
- 全局页面/组件/设计风格一致
- 如果出现不可能、逻辑不自洽的操作时，不要修改代码，转而直接提示此问题无解
- 如果修改过程中顺手发现暗病，确认、报告并修复暗病
- 注意大括号层级关系的管理、双标签封闭情况的管理

### 之前操作
- 帮我...
- 帮我...

### 之前现象
- 前端报错xxx
- 后端报错xxx

### 当前操作
检查项目代码，并...

### 具体要求
- 暂无具体要求

### 其他信息
- 暂无其他信息
"
    
    // 切换置顶状态
    function toggleAlwaysOnTop() {
        alwaysOnTop = !alwaysOnTop
    }
    
    // 复制全部内容
    function copyAll() {
        contextTextArea.selectAll()
        contextTextArea.copy()
        contextTextArea.deselect()
        copyBtn.text = I18n.t("copied", appSettings.language)
        copyTimer.start()
    }
    
    // 添加到撤销栈
    function pushUndo(text) {
        if (isUndoRedo) return
        
        // 限制栈大小
        if (undoStack.length >= maxUndoSteps) {
            undoStack.shift()
        }
        undoStack.push(text)
        redoStack = [] // 清空重做栈
    }
    
    // 撤销
    function undo() {
        if (undoStack.length > 1) {
            isUndoRedo = true
            redoStack.push(undoStack.pop())
            contextTextArea.text = undoStack[undoStack.length - 1]
            isUndoRedo = false
        }
    }
    
    // 重做
    function redo() {
        if (redoStack.length > 0) {
            isUndoRedo = true
            var text = redoStack.pop()
            undoStack.push(text)
            contextTextArea.text = text
            isUndoRedo = false
        }
    }
    
    // 重置为默认内容
    function resetToDefault() {
        contextTextArea.text = defaultContent
    }

    // 插入预设内容到当前光标位置；有选区时替换选区
    function insertAtCursor(text) {
        var originalText = contextTextArea.text
        var hasSelection = contextTextArea.selectionStart !== contextTextArea.selectionEnd
        var start = hasSelection ? Math.min(contextTextArea.selectionStart, contextTextArea.selectionEnd) : contextTextArea.cursorPosition
        var end = hasSelection ? Math.max(contextTextArea.selectionStart, contextTextArea.selectionEnd) : contextTextArea.cursorPosition
        var before = originalText.slice(0, start)
        var after = originalText.slice(end)
        var prefix = before.length > 0 && !before.endsWith("\n") ? "\n\n" : ""
        var suffix = after.length > 0 && !after.startsWith("\n") ? "\n\n" : ""

        contextTextArea.text = before + prefix + text + suffix + after
        contextTextArea.cursorPosition = before.length + prefix.length + text.length
        contextTextArea.forceActiveFocus()
    }
    
    Timer {
        id: copyTimer
        interval: 1500
        onTriggered: copyBtn.text = I18n.t("contextFloatCopyAll", appSettings.language)
    }
    
    // 防抖定时器
    Timer {
        id: undoTimer
        interval: 500
        onTriggered: {
            pushUndo(contextTextArea.text)
        }
    }

    Popup {
        id: insertMenu
        width: 180
        height: insertPresets.length * 42
        padding: 0
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: "white"
            border.color: "#d0d0d0"
            border.width: 1
            radius: 4
        }

        contentItem: Rectangle {
            color: "transparent"

            Column {
                anchors.fill: parent
                anchors.margins: 1

                Repeater {
                    model: insertPresets

                    Rectangle {
                        width: parent.width
                        height: 40
                        radius: 3
                        color: insertPresetMouse.containsMouse ? "#f5f5f5" : "white"

                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            text: modelData.title
                            font.pixelSize: 13
                            color: "#333333"
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: insertPresetMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                insertAtCursor(modelData.content)
                                insertMenu.close()
                            }
                        }
                    }
                }
            }
        }
    }
    
    Component.onCompleted: {
        contextTextArea.text = defaultContent
        pushUndo(defaultContent)
    }
    
    // 快捷键
    Shortcut {
        sequence: "Ctrl+Z"
        onActivated: undo()
    }
    
    Shortcut {
        sequence: "Ctrl+Y"
        onActivated: redo()
    }
    
    Shortcut {
        sequence: "Ctrl+Shift+Z"
        onActivated: redo()
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#f9f9f9"
        
        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 20
            anchors.leftMargin: 20
            anchors.rightMargin: 20
            anchors.bottomMargin: 20
            spacing: 15
            
            // 标题栏
            RowLayout {
                Layout.fillWidth: true
                spacing: 15
                
                Column {
                    Layout.fillWidth: true
                    spacing: 5
                    Text {
                        text: I18n.t("toolContextFloat", appSettings.language)
                        font.pixelSize: 22
                        font.bold: true
                        color: "#333"
                    }
                    Text {
                        text: I18n.t("toolContextFloatDesc", appSettings.language)
                        font.pixelSize: 13
                        color: "#666"
                    }
                }
                
                // 插入按钮
                Button {
                    id: insertBtn
                    text: I18n.t("contextFloatInsert", appSettings.language)
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    onClicked: {
                        var point = insertBtn.mapToItem(contextFloatWindow.contentItem, 0, insertBtn.height + 4)
                        insertMenu.x = point.x
                        insertMenu.y = point.y
                        insertMenu.open()
                    }

                    background: Rectangle {
                        color: parent.hovered ? "#fff0f0" : "#e8e8e8"
                        radius: 4
                        border.color: parent.hovered ? "#ff6b6b" : "#ccc"
                        border.width: 1
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: parent.hovered ? "#d32f2f" : "#333"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                
                // 置顶按钮
                Button {
                    id: pinBtn
                    text: alwaysOnTop ? I18n.t("contextFloatUnpin", appSettings.language) : I18n.t("contextFloatPin", appSettings.language)
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    onClicked: toggleAlwaysOnTop()
                    
                    background: Rectangle {
                        color: alwaysOnTop ? (parent.hovered ? "#e65100" : "#ff6d00") : (parent.hovered ? "#006cbd" : "#0078d4")
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
            
            // 分隔线
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#e0e0e0"
            }
            
            // 提示信息
            RowLayout {
                Layout.fillWidth: true
                spacing: 20
                
                Text {
                    text: "💡 " + I18n.t("contextFloatTip", appSettings.language)
                    Layout.fillWidth: true
                    font.pixelSize: 12
                    color: "#888"
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    maximumLineCount: 2
                }
                
                Text {
                    text: I18n.t("contextFloatCharCount", appSettings.language) + ": " + contextTextArea.length
                    Layout.preferredWidth: 120
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    font.pixelSize: 12
                    color: "#888"
                    horizontalAlignment: Text.AlignRight
                }
            }
            
            // 主编辑区域
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                border.color: contextTextArea.activeFocus ? "#0078d4" : "#d0d0d0"
                border.width: contextTextArea.activeFocus ? 2 : 1
                radius: 6
                
                Flickable {
                    id: flickable
                    anchors.fill: parent
                    anchors.margins: 12
                    contentWidth: width
                    contentHeight: contextTextArea.contentHeight
                    clip: true
                    flickableDirection: Flickable.VerticalFlick
                    
                    TextArea.flickable: TextArea {
                        id: contextTextArea
                        placeholderText: I18n.t("contextFloatPlaceholder", appSettings.language)
                        font.pixelSize: 14
                        font.family: "Consolas, Monaco, Microsoft YaHei, monospace"
                        wrapMode: TextArea.Wrap
                        selectByMouse: true
                        
                        background: null
                        
                        onTextChanged: {
                            if (!isUndoRedo) {
                                undoTimer.restart()
                            }
                        }

                        ContextMenu.menu: Menu {
                            MenuItem {
                                text: I18n.t("contextFloatUndo", appSettings.language)
                                enabled: undoStack.length > 1
                                onTriggered: undo()
                            }
                            MenuItem {
                                text: I18n.t("contextFloatRedo", appSettings.language)
                                enabled: redoStack.length > 0
                                onTriggered: redo()
                            }

                            MenuSeparator {}

                            MenuItem {
                                text: I18n.t("contextFloatCut", appSettings.language)
                                enabled: contextTextArea.selectedText.length > 0
                                onTriggered: contextTextArea.cut()
                            }
                            MenuItem {
                                text: I18n.t("contextFloatCopy", appSettings.language)
                                enabled: contextTextArea.selectedText.length > 0
                                onTriggered: contextTextArea.copy()
                            }
                            MenuItem {
                                text: I18n.t("contextFloatPaste", appSettings.language)
                                onTriggered: contextTextArea.paste()
                            }
                            MenuItem {
                                text: I18n.t("contextFloatDelete", appSettings.language)
                                enabled: contextTextArea.selectedText.length > 0
                                onTriggered: contextTextArea.remove(contextTextArea.selectionStart, contextTextArea.selectionEnd)
                            }

                            MenuSeparator {}

                            MenuItem {
                                text: I18n.t("contextFloatSelectAll", appSettings.language)
                                enabled: contextTextArea.length > 0
                                onTriggered: contextTextArea.selectAll()
                            }
                        }
                    }
                    
                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                    }
                }
            }
            
            // 底部按钮栏
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                
                // 窗口标签输入框
                Text {
                    text: I18n.t("contextFloatTag", appSettings.language) + ":"
                    font.pixelSize: 13
                    color: "#666"
                    verticalAlignment: Text.AlignVCenter
                }
                
                Rectangle {
                    Layout.preferredWidth: 150
                    Layout.preferredHeight: 32
                    color: "white"
                    border.color: tagInput.activeFocus ? "#0078d4" : "#d0d0d0"
                    border.width: tagInput.activeFocus ? 2 : 1
                    radius: 4
                    
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onPressed: function(mouse) {
                            tagInput.forceActiveFocus()
                            mouse.accepted = false
                        }
                    }
                    
                    TextInput {
                        id: tagInput
                        anchors.fill: parent
                        anchors.margins: 8
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                        selectByMouse: true
                        clip: true
                        
                        onTextChanged: windowTag = text
                        
                        Text {
                            anchors.fill: parent
                            text: I18n.t("contextFloatTagPlaceholder", appSettings.language)
                            font.pixelSize: 13
                            color: "#aaa"
                            verticalAlignment: Text.AlignVCenter
                            visible: !tagInput.text && !tagInput.activeFocus
                        }
                    }
                }
                
                Item { Layout.fillWidth: true }
                
                // 重置按钮
                Button {
                    text: I18n.t("contextFloatReset", appSettings.language)
                    Layout.preferredWidth: 70
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    onClicked: resetDialog.open()
                    
                    background: Rectangle {
                        color: parent.hovered ? "#fff0f0" : "#e8e8e8"
                        radius: 4
                        border.color: parent.hovered ? "#ff6b6b" : "#ccc"
                        border.width: 1
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: parent.hovered ? "#d32f2f" : "#333"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                
                // 复制全部按钮
                Button {
                    id: copyBtn
                    text: I18n.t("contextFloatCopyAll", appSettings.language)
                    Layout.preferredWidth: 90
                    Layout.preferredHeight: 32
                    Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                    enabled: contextTextArea.length > 0
                    onClicked: copyAll()
                    
                    background: Rectangle {
                        color: parent.enabled ? (parent.hovered ? "#006cbd" : "#0078d4") : "#ccc"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
    
    // 重置确认弹窗
    Dialog {
        id: resetDialog
        title: I18n.t("contextFloatResetTitle", appSettings.language)
        modal: true
        anchors.centerIn: parent
        width: 320
        
        contentItem: Text {
            text: I18n.t("contextFloatResetConfirm", appSettings.language)
            font.pixelSize: 14
            color: "#333"
            wrapMode: Text.WordWrap
        }

        footer: Item {
            implicitHeight: 60

            RowLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                Button {
                    text: I18n.t("contextFloatCancel", appSettings.language)
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    onClicked: resetDialog.close()

                    background: Rectangle {
                        color: parent.hovered ? "#e9e9e9" : "#f5f5f5"
                        border.color: "#d0d0d0"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "#333"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Button {
                    text: I18n.t("contextFloatConfirm", appSettings.language)
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    onClicked: {
                        resetDialog.close()
                        resetToDefault()
                    }

                    background: Rectangle {
                        color: parent.hovered ? "#006cbd" : "#0078d4"
                        radius: 4
                    }
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 13
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
