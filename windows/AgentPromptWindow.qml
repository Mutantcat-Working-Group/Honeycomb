import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Honeycomb
import "../i18n/i18n.js" as I18n

Window {
    id: agentWindow
    width: 1100
    height: 750
    minimumWidth: 900
    minimumHeight: 600
    title: I18n.t("toolAgentPrompt", appSettings.language)

    // 右侧预览模式：normal = 普通查看（可编辑）  markdown = MD 预览（只读渲染）
    property string previewMode: "normal"

    // 是否为 md 文件（仅 md 文件显示模式切换）
    function isMarkdownFile(path) {
        if (!path) return false
        var lower = path.toLowerCase()
        return lower.endsWith(".md") || lower.endsWith(".markdown")
    }
    
    AgentPromptManager {
        id: manager
        
        onErrorOccurred: function(error) {
            errorDialog.text = error
            errorDialog.open()
        }
        
        onSuccessMessage: function(message) {
            successTip.text = message
            successTip.visible = true
            successTimer.restart()
        }
    }
    
    Timer {
        id: successTimer
        interval: 2000
        onTriggered: successTip.visible = false
    }
    
    Dialog {
        id: errorDialog
        property string text: ""
        title: I18n.t("error", appSettings.language)
        standardButtons: Dialog.Ok
        anchors.centerIn: parent
        modal: true
        width: 350
        contentItem: Label {
            text: errorDialog.text
            wrapMode: Text.Wrap
        }
    }
    
    // 新建文件/文件夹对话框
    Dialog {
        id: createDialog
        property string parentPath: ""
        property bool isFolder: false
        title: isFolder ? I18n.t("agentNewFolderTitle", appSettings.language) : I18n.t("agentNewFileTitle", appSettings.language)
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        modal: true
        width: 400
        
        contentItem: ColumnLayout {
            spacing: 15
            
            Text {
                text: isFolder ? I18n.t("agentFolderName", appSettings.language) : I18n.t("agentFileName", appSettings.language)
                font.pixelSize: 14
                color: "#333"
            }
            
            TextField {
                id: newItemName
                Layout.fillWidth: true
                placeholderText: createDialog.isFolder ? "folder_name" : "file_name.md"
                font.pixelSize: 14
            }
        }
        
        onAccepted: {
            if (newItemName.text.trim().length > 0) {
                if (isFolder) {
                    manager.createFolder(parentPath, newItemName.text.trim())
                } else {
                    var name = newItemName.text.trim()
                    if (!name.includes(".")) name += ".md"
                    manager.createFile(parentPath, name)
                }
                newItemName.text = ""
            }
        }
    }
    
    // 重命名对话框
    Dialog {
        id: renameDialog
        property string oldPath: ""
        property string oldName: ""
        title: I18n.t("agentRename", appSettings.language)
        standardButtons: Dialog.Ok | Dialog.Cancel
        anchors.centerIn: parent
        modal: true
        width: 400
        
        contentItem: ColumnLayout {
            spacing: 15
            
            Text {
                text: I18n.t("agentNewName", appSettings.language)
                font.pixelSize: 14
                color: "#333"
            }
            
            TextField {
                id: renameInput
                Layout.fillWidth: true
                text: renameDialog.oldName
                font.pixelSize: 14
            }
        }
        
        onAccepted: {
            if (renameInput.text.trim().length > 0 && renameInput.text.trim() !== oldName) {
                manager.renameItem(oldPath, renameInput.text.trim())
            }
        }
    }
    
    // 生成提示词对话框
    Dialog {
        id: promptGeneratorDialog
        title: I18n.t("agentPromptGenerateTitle", appSettings.language)
        anchors.centerIn: parent
        modal: true
        width: 600
        height: 500

        property var selectedFiles: []
        property var fileList: []

        footer: DialogButtonBox {
            Button {
                text: I18n.t("contextFloatCancel", appSettings.language)
                DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
                onClicked: promptGeneratorDialog.reject()
            }
            Button {
                text: I18n.t("contextFloatConfirm", appSettings.language)
                DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
                onClicked: promptGeneratorDialog.accept()
            }
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: I18n.t("agentPromptSelectFiles", appSettings.language)
                font.pixelSize: 14
                color: "#333"
            }

            // 全选/取消全选按钮
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Button {
                    text: I18n.t("agentSelectAll", appSettings.language)
                    implicitHeight: 26
                    implicitWidth: 60

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 11
                        color: "#666"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: parent.pressed ? "#e0e0e0" : (parent.hovered ? "#f0f0f0" : "white")
                        border.color: "#ddd"
                        border.width: 1
                        radius: 4
                    }

                    onClicked: {
                        var all = []
                        for (var i = 0; i < promptGeneratorDialog.fileList.length; i++) {
                            all.push(promptGeneratorDialog.fileList[i].path)
                        }
                        promptGeneratorDialog.selectedFiles = all
                    }
                }

                Button {
                    text: I18n.t("agentDeselectAll", appSettings.language)
                    implicitHeight: 26
                    implicitWidth: 70

                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 11
                        color: "#666"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: parent.pressed ? "#e0e0e0" : (parent.hovered ? "#f0f0f0" : "white")
                        border.color: "#ddd"
                        border.width: 1
                        radius: 4
                    }

                    onClicked: promptGeneratorDialog.selectedFiles = []
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: I18n.t("agentSelectedFileCount", appSettings.language).replace("{0}", promptGeneratorDialog.selectedFiles.length)
                    font.pixelSize: 12
                    color: "#666"
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#fafafa"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 4
                
                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    
                    ListView {
                        id: fileSelectList
                        model: promptGeneratorDialog.fileList
                        spacing: 4
                        
                        delegate: Rectangle {
                            width: fileSelectList.width
                            height: 36
                            color: fileItemMouse.containsMouse ? "#f5f5f5" : "transparent"
                            radius: 4
                            
                            property bool isChecked: promptGeneratorDialog.selectedFiles.indexOf(modelData.path) !== -1
                            
                            MouseArea {
                                id: fileItemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    var idx = promptGeneratorDialog.selectedFiles.indexOf(modelData.path)
                                    var newList = promptGeneratorDialog.selectedFiles.slice()
                                    if (idx === -1) {
                                        newList.push(modelData.path)
                                    } else {
                                        newList.splice(idx, 1)
                                    }
                                    promptGeneratorDialog.selectedFiles = newList
                                }
                            }
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8 + modelData.depth * 20
                                anchors.rightMargin: 8
                                spacing: 8
                                
                                CheckBox {
                                    checked: parent.parent.isChecked
                                    onClicked: {
                                        var idx = promptGeneratorDialog.selectedFiles.indexOf(modelData.path)
                                        var newList = promptGeneratorDialog.selectedFiles.slice()
                                        if (idx === -1) {
                                            newList.push(modelData.path)
                                        } else {
                                            newList.splice(idx, 1)
                                        }
                                        promptGeneratorDialog.selectedFiles = newList
                                    }
                                }
                                
                                Text {
                                    text: "📄"
                                    font.pixelSize: 14
                                }
                                
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.relativePath
                                    font.pixelSize: 13
                                    color: "#333"
                                    elide: Text.ElideMiddle
                                }
                            }
                        }
                    }
                }
            }
            
            Text {
                Layout.fillWidth: true
                text: I18n.t("agentPromptTip", appSettings.language)
                font.pixelSize: 11
                color: "#999"
                wrapMode: Text.Wrap
            }
        }
        
        onAccepted: {
            if (selectedFiles.length === 0) {
                manager.errorOccurred("请至少选择一个文件")
                return
            }
            var prompt = manager.generatePrompt(selectedFiles)
            generatedPromptDialog.promptText = prompt
            generatedPromptDialog.open()
        }
    }
    
    // 生成的提示词显示对话框
    Dialog {
        id: generatedPromptDialog
        title: I18n.t("agentGeneratedPrompt", appSettings.language)
        standardButtons: Dialog.Close
        anchors.centerIn: parent
        modal: true
        width: 700
        height: 550
        
        property string promptText: ""
        
        contentItem: ColumnLayout {
            spacing: 12
            
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                
                Text {
                    text: I18n.t("agentCopyPromptHint", appSettings.language)
                    font.pixelSize: 14
                    color: "#333"
                }
                
                Item { Layout.fillWidth: true }
                
                Button {
                    text: I18n.t("agentCopyPrompt", appSettings.language)
                    implicitHeight: 28
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 12
                        color: "white"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    
                    background: Rectangle {
                        color: parent.pressed ? "#1565c0" : (parent.hovered ? "#1e88e5" : "#1976d2")
                        radius: 4
                    }
                    
                    onClicked: {
                        manager.copyToClipboard(generatedPromptDialog.promptText)
                        manager.successMessage("已复制到剪贴板")
                    }
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#fafafa"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 4
                
                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 8
                    clip: true
                    
                    TextArea {
                        text: generatedPromptDialog.promptText
                        font.family: "Consolas, Monaco, monospace"
                        font.pixelSize: 13
                        wrapMode: TextArea.Wrap
                        readOnly: true
                        selectByMouse: true
                        
                        background: Rectangle {
                            color: "transparent"
                        }
                    }
                }
            }
        }
    }
    
    // Spec 小抄对话框（只读流程说明）
    Dialog {
        id: specCheatsheetDialog
        title: "📒  " + I18n.t("agentSpecCheatsheetTitle", appSettings.language)
        anchors.centerIn: parent
        modal: true
        width: 600
        padding: 0
        // 高度跟随内容自适应：约 70（header）+ contentItem(ColumnLayout + 32 padding) + 52（footer）
        implicitHeight: 70 + cheatsheetCol.implicitHeight + 32 + 52
        height: implicitHeight

        // 自定义底部按钮（替代标准 Close，提升美观度）
        footer: DialogButtonBox {
            padding: 10

            background: Rectangle {
                color: "#fafafa"
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 1
                    color: "#eceff1"
                }
            }

            Button {
                text: I18n.t("agentSpecClose", appSettings.language)
                DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole
                implicitWidth: 100
                implicitHeight: 32

                contentItem: Text {
                    text: parent.text
                    font.pixelSize: 12
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: 4
                    color: parent.pressed ? "#283593"
                                 : (parent.hovered ? "#3949ab" : "#5e35b1")
                }

                onClicked: specCheatsheetDialog.close()
            }
        }

        contentItem: Item {
            implicitHeight: cheatsheetCol.implicitHeight + 32

            ColumnLayout {
                id: cheatsheetCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 12

                // 顶部 Banner：渐变 + 4 步流程
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 64
                    radius: 8

                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#e3f2fd" }
                        GradientStop { position: 1.0; color: "#ede7f6" }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 6

                        Repeater {
                            model: [
                                { num: "1", tag: "Explore", color: "#1976d2", icon: "🔍" },
                                { num: "2", tag: "Propose", color: "#0288d1", icon: "📝" },
                                { num: "3", tag: "Apply",   color: "#00897b", icon: "🚀" },
                                { num: "4", tag: "Archive", color: "#5e35b1", icon: "📦" }
                            ]

                            delegate: Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true

                                // 步骤块：圆角色块
                                Rectangle {
                                    anchors.fill: parent
                                    color: modelData.color
                                    radius: 6

                                    // 编号圆
                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 6
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 22
                                        height: 22
                                        radius: 11
                                        color: "white"
                                        opacity: 0.25
                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.num
                                            font.pixelSize: 12
                                            font.bold: true
                                            color: "white"
                                        }
                                    }

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData.icon + "  " + modelData.tag
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: "white"
                                    }
                                }

                                // 步骤之间的箭头（最后一个不加）
                                Rectangle {
                                    visible: index < 3
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 6
                                    height: 1
                                    color: "#90a4ae"
                                    opacity: 0.6
                                }
                            }
                        }
                    }
                }

                // 4 个步骤卡片（用 Repeater 渲染）
                Repeater {
                    model: [
                        {
                            num: "1", name: "Explore", cn: "探索",
                            color: "#1976d2", bgColor: "#e3f2fd", icon: "🔍",
                            desc: "通过 /explore 描述当前行为、约束、相关代码与未知点。在动手前先把现状摸清楚。"
                        },
                        {
                            num: "2", name: "Propose", cn: "提案",
                            color: "#0288d1", bgColor: "#e1f5fe", icon: "📝",
                            desc: "通过 /propose 把变更写成结构化提案：Why / What / Impact，明确新增/修改/移除的范围。"
                        },
                        {
                            num: "3", name: "Apply", cn: "实施",
                            color: "#00897b", bgColor: "#e0f2f1", icon: "🚀",
                            desc: "通过 /apply 按提案逐项落地代码与文档，每完成一个 Requirement 立即打勾验证。"
                        },
                        {
                            num: "4", name: "Archive", cn: "归档",
                            color: "#5e35b1", bgColor: "#ede7f6", icon: "📦",
                            desc: "通过 /archive 把已上线的能力从 changes/ 移到 archive/，保持工作区整洁。"
                        }
                    ]

                    delegate: Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: cardRow.implicitHeight + 16
                        color: modelData.bgColor
                        radius: 6
                        border.color: Qt.lighter(modelData.color, 1.4)
                        border.width: 1

                        RowLayout {
                            id: cardRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            // 编号 + 图标圆形
                            Rectangle {
                                Layout.preferredWidth: 36
                                Layout.preferredHeight: 36
                                radius: 18
                                color: modelData.color

                                Text {
                                    anchors.centerIn: parent
                                    text: modelData.icon
                                    font.pixelSize: 16
                                }
                            }

                            // 标题 + 描述
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                RowLayout {
                                    spacing: 6
                                    Text {
                                        text: modelData.num + ". " + modelData.name
                                        font.pixelSize: 13
                                        font.bold: true
                                        color: modelData.color
                                    }
                                    Text {
                                        text: "（" + modelData.cn + "）"
                                        font.pixelSize: 13
                                        color: "#555"
                                    }
                                    Item { Layout.fillWidth: true }
                                    // 命令徽章
                                    Rectangle {
                                        Layout.preferredHeight: 18
                                        Layout.preferredWidth: cmdText.implicitWidth + 14
                                        radius: 9
                                        color: Qt.darker(modelData.bgColor, 1.05)
                                        border.color: Qt.lighter(modelData.color, 1.2)
                                        border.width: 1
                                        Text {
                                            id: cmdText
                                            anchors.centerIn: parent
                                            text: "/" + modelData.name.toLowerCase()
                                            font.family: "Consolas, Monaco, monospace"
                                            font.pixelSize: 11
                                            color: modelData.color
                                        }
                                    }
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.desc
                                    font.pixelSize: 12
                                    color: "#333"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }

                // 底部提示条
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 36
                    color: "#fff8e1"
                    border.color: "#ffd54f"
                    border.width: 1
                    radius: 6

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            text: "💡"
                            font.pixelSize: 14
                        }
                        Text {
                            Layout.fillWidth: true
                            text: I18n.t("agentSpecFlowTip", appSettings.language)
                            font.pixelSize: 12
                            color: "#7a5b00"
                            wrapMode: Text.WordWrap
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }

    // 初始化骨架确认对话框
    Dialog {
        id: initConfirmDialog
        title: I18n.t("agentInitSkeletonTitle", appSettings.language)
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        modal: true
        width: 450
        
        contentItem: ColumnLayout {
            spacing: 12
            width: parent.width
            
            Text {
                Layout.fillWidth: true
                text: I18n.t("agentInitSkeletonDesc", appSettings.language)
                font.pixelSize: 14
                color: "#333"
                wrapMode: Text.Wrap
            }
            
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: structureText.implicitHeight + 20
                color: "#f5f5f5"
                radius: 4
                
                Text {
                    id: structureText
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 10
                    text: "├── project_overview.md\n├── architecture/\n├── domain/\n├── patterns/\n├── tasks/\n├── references/\n├── images/\n├── verify/\n├── prompts/\n└── directory/"
                    font.family: "Consolas, Monaco, monospace"
                    font.pixelSize: 12
                    color: "#666"
                }
            }
            
            Text {
                Layout.fillWidth: true
                text: I18n.t("agentInitNoOverwrite", appSettings.language)
                font.pixelSize: 12
                color: "#f57c00"
            }
        }
        
        onAccepted: manager.initializeSkeleton()
    }
    
    // 确认删除对话框
    Dialog {
        id: deleteDialog
        property string targetPath: ""
        property string targetName: ""
        title: I18n.t("agentConfirmDelete", appSettings.language)
        standardButtons: Dialog.Yes | Dialog.No
        anchors.centerIn: parent
        modal: true
        width: 400
        
        contentItem: Text {
            text: I18n.t("agentDeleteQuestion", appSettings.language).replace("{0}", deleteDialog.targetName)
            font.pixelSize: 14
            color: "#333"
            wrapMode: Text.Wrap
        }
        
        onAccepted: {
            manager.deleteItem(targetPath)
        }
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"
        
        RowLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 15
            
            // 左侧文件树
            Rectangle {
                Layout.preferredWidth: 280
                Layout.fillHeight: true
                color: "white"
                radius: 8
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10
                    
                    // 标题和选择按钮
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "📁 " + I18n.t("agentWorkspace", appSettings.language)
                            font.pixelSize: 15
                            font.bold: true
                            color: "#333"
                        }

                        Item { Layout.fillWidth: true }

                        // 刷新按钮（独立次要操作按钮）
                        Button {
                            text: "⟳"
                            implicitWidth: 32
                            implicitHeight: 28
                            enabled: manager.rootPath !== ""

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                color: parent.enabled ? "#666" : "#ccc"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: parent.pressed ? "#e0e0e0" : (parent.hovered ? "#f0f0f0" : "white")
                                border.color: parent.enabled ? "#ddd" : "#e8e8e8"
                                border.width: 1
                                radius: 4
                            }

                            onClicked: manager.refreshTree()
                        }

                        // 选择按钮（蓝色主操作）
                        Button {
                            text: I18n.t("agentSelectFolder", appSettings.language)
                            implicitHeight: 28

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 14
                                rightPadding: 14
                            }

                            background: Rectangle {
                                color: parent.pressed ? "#1565c0" : (parent.hovered ? "#1e88e5" : "#1976d2")
                                radius: 4
                            }

                            onClicked: manager.selectRootFolder()
                        }
                    }
                    
                    // 当前路径显示
                    Text {
                        Layout.fillWidth: true
                        text: manager.rootPath || I18n.t("agentNoFolderSelected", appSettings.language)
                        font.pixelSize: 11
                        color: "#999"
                        elide: Text.ElideMiddle
                    }
                    
                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#e0e0e0"
                    }
                    
                    // 文件树
                    ScrollView {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        
                        ListView {
                            id: treeView
                            model: flattenTree(manager.fileTree)
                            spacing: 2
                            
                            delegate: Rectangle {
                                width: treeView.width
                                height: 32
                                color: manager.currentFilePath === modelData.path ? "#e3f2fd" : 
                                       (treeHover.containsMouse ? "#f5f5f5" : "transparent")
                                radius: 4
                                
                                MouseArea {
                                    id: treeHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    
                                    onClicked: function(mouse) {
                                        if (mouse.button === Qt.LeftButton) {
                                            manager.currentFilePath = modelData.path
                                        } else if (mouse.button === Qt.RightButton) {
                                            treeContextMenu.targetPath = modelData.path
                                            treeContextMenu.targetName = modelData.name
                                            treeContextMenu.isDir = modelData.isDir
                                            treeContextMenu.popup()
                                        }
                                    }
                                }
                                
                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8 + modelData.depth * 16
                                    anchors.rightMargin: 8
                                    spacing: 6
                                    
                                    Text {
                                        text: modelData.isImageFolder ? "🖼️" : 
                                              (modelData.isDir ? "📁" : "📄")
                                        font.pixelSize: 14
                                    }
                                    
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.name
                                        font.pixelSize: 13
                                        color: "#333"
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }
                    
                    // 快捷操作按钮
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8
                        visible: manager.rootPath !== ""
                        
                        Button {
                            Layout.fillWidth: true
                            text: I18n.t("agentAddFile", appSettings.language)
                            implicitHeight: 30

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "#666"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            background: Rectangle {
                                color: parent.pressed ? "#e8e8e8" : (parent.hovered ? "#f0f0f0" : "white")
                                border.color: "#ddd"
                                border.width: 1
                                radius: 4
                            }
                            
                            onClicked: {
                                createDialog.parentPath = manager.rootPath
                                createDialog.isFolder = false
                                createDialog.open()
                            }
                        }
                        
                        Button {
                            Layout.fillWidth: true
                            text: I18n.t("agentAddFolder", appSettings.language)
                            implicitHeight: 30

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "#666"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            background: Rectangle {
                                color: parent.pressed ? "#e8e8e8" : (parent.hovered ? "#f0f0f0" : "white")
                                border.color: "#ddd"
                                border.width: 1
                                radius: 4
                            }
                            
                            onClicked: {
                                createDialog.parentPath = manager.rootPath
                                createDialog.isFolder = true
                                createDialog.open()
                            }
                        }
                    }
                    
                    // 初始化骨架按钮
                    Button {
                        Layout.fillWidth: true
                        text: I18n.t("agentInitSkeleton", appSettings.language)
                        implicitHeight: 32
                        visible: manager.rootPath !== ""

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        background: Rectangle {
                            color: parent.pressed ? "#e65100" : (parent.hovered ? "#ff9800" : "#fb8c00")
                            radius: 4
                        }
                        
                        onClicked: initConfirmDialog.open()
                    }
                    
                    // 生成提示词按钮
                    Button {
                        Layout.fillWidth: true
                        text: I18n.t("agentGeneratePrompt", appSettings.language)
                        implicitHeight: 32
                        visible: manager.rootPath !== ""

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        background: Rectangle {
                            color: parent.pressed ? "#5e35b1" : (parent.hovered ? "#7e57c2" : "#673ab7")
                            radius: 4
                        }
                        
                        onClicked: {
                            promptGeneratorDialog.selectedFiles = []
                            promptGeneratorDialog.fileList = manager.getSelectableFiles()
                            promptGeneratorDialog.open()
                        }
                    }
                }
            }
            
            // 右侧内容区域
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                radius: 8
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10
                    
                    // 文件路径标题
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            text: manager.currentFilePath ?
                                  (manager.isImageFolder ? "🖼️ " : "📄 ") +
                                  manager.currentFilePath.split("/").pop().split("\\").pop() :
                                  "选择文件查看内容"
                            font.pixelSize: 15
                            font.bold: true
                            color: "#333"
                        }

                        Item { Layout.fillWidth: true }

                        // MD 文件查看模式切换
                        Rectangle {
                            id: previewToggle
                            visible: !manager.isImageFolder && agentWindow.isMarkdownFile(manager.currentFilePath)
                            Layout.preferredHeight: 28
                            Layout.preferredWidth: 140
                            color: "#f5f5f5"
                            border.color: "#e0e0e0"
                            border.width: 1
                            radius: 4

                            property string mode: agentWindow.previewMode

                            // 左半：普通查看
                            Item {
                                anchors.left: parent.left
                                width: parent.width / 2
                                height: parent.height

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    radius: 3
                                    color: previewToggle.mode === "normal" ? "white" : "transparent"
                                    border.color: previewToggle.mode === "normal" ? "#1976d2" : "transparent"
                                    border.width: 1
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: I18n.t("agentPreviewNormal", appSettings.language)
                                    font.pixelSize: 12
                                    color: previewToggle.mode === "normal" ? "#1976d2" : "#666"
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: agentWindow.previewMode = "normal"
                                }
                            }

                            // 右半：MD 预览
                            Item {
                                anchors.right: parent.right
                                width: parent.width / 2
                                height: parent.height

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    radius: 3
                                    color: previewToggle.mode === "markdown" ? "white" : "transparent"
                                    border.color: previewToggle.mode === "markdown" ? "#1976d2" : "transparent"
                                    border.width: 1
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: I18n.t("agentPreviewMarkdown", appSettings.language)
                                    font.pixelSize: 12
                                    color: previewToggle.mode === "markdown" ? "#1976d2" : "#666"
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: agentWindow.previewMode = "markdown"
                                }
                            }
                        }

                        Button {
                            text: I18n.t("agentSpecCheatsheet", appSettings.language)
                            visible: manager.rootPath !== ""
                            implicitHeight: 30

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "#1976d2"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: parent.pressed ? "#bbdefb" : (parent.hovered ? "#e3f2fd" : "white")
                                border.color: "#1976d2"
                                border.width: 1
                                radius: 4
                            }

                            onClicked: specCheatsheetDialog.open()
                        }

                        Button {
                            text: I18n.t("agentOpenDir", appSettings.language)
                            visible: manager.currentFilePath !== ""
                            implicitHeight: 30

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "#666"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: parent.pressed ? "#e0e0e0" : (parent.hovered ? "#f0f0f0" : "white")
                                border.color: "#ddd"
                                border.width: 1
                                radius: 4
                            }

                            onClicked: manager.openInExplorer(manager.currentFilePath)
                        }

                        Button {
                            text: "💾 " + I18n.t("agentSave", appSettings.language)
                            visible: !manager.isImageFolder && manager.currentFilePath !== ""
                            implicitHeight: 30

                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 12
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }

                            background: Rectangle {
                                color: parent.pressed ? "#388e3c" : (parent.hovered ? "#4caf50" : "#43a047")
                                radius: 4
                            }

                            onClicked: manager.saveCurrentFile()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#e0e0e0"
                    }

                    // 内容区域 - 文本编辑器 / Markdown 预览 / 图片管理器
                    Loader {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        sourceComponent: {
                            if (manager.isImageFolder) return imageManagerComponent
                            if (agentWindow.isMarkdownFile(manager.currentFilePath) && agentWindow.previewMode === "markdown") return markdownPreviewComponent
                            return textEditorComponent
                        }
                    }
                }
            }
        }
        
        // 成功提示
        Rectangle {
            id: successTip
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.topMargin: 20
            width: tipText.width + 40
            height: 40
            color: "#4caf50"
            radius: 20
            visible: false
            
            property string text: ""
            
            Text {
                id: tipText
                anchors.centerIn: parent
                text: successTip.text
                font.pixelSize: 14
                color: "white"
            }
        }
    }
    
    // 文本编辑器组件
    Component {
        id: textEditorComponent

        ScrollView {
            clip: true

            TextArea {
                id: contentEditor
                text: manager.currentFileContent
                font.family: "Consolas, Monaco, monospace"
                font.pixelSize: 14
                wrapMode: TextArea.Wrap
                placeholderText: I18n.t("agentEditorPickHint", appSettings.language)

                background: Rectangle {
                    color: "#fafafa"
                    border.color: contentEditor.focus ? "#1976d2" : "#e0e0e0"
                    border.width: 1
                    radius: 4
                }

                onTextChanged: {
                    if (text !== manager.currentFileContent) {
                        manager.currentFileContent = text
                    }
                }
            }
        }
    }

    // Markdown 预览组件（只读）
    Component {
        id: markdownPreviewComponent

        Rectangle {
            color: "#fafafa"
            border.color: "#e0e0e0"
            border.width: 1
            radius: 4

            ScrollView {
                anchors.fill: parent
                anchors.margins: 14
                clip: true

                Text {
                    id: mdRenderer
                    width: parent.width
                    textFormat: Text.RichText
                    wrapMode: Text.WordWrap
                    text: agentWindow.markdownToHtml(manager.currentFileContent)
                    font.pixelSize: 14
                    color: "#333"
                    // 链接点击：在外部浏览器打开
                    onLinkActivated: function(link) {
                        Qt.openUrlExternally(link)
                    }
                }
            }
        }
    }
    
    // 图片管理器组件
    Component {
        id: imageManagerComponent
        
        Rectangle {
            color: "#fafafa"
            radius: 4
            border.color: "#e0e0e0"
            border.width: 1
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 10
                
                // 操作栏
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    
                    Button {
                        text: I18n.t("agentPasteFromClipboard", appSettings.language)
                        implicitHeight: 32

                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 13
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        background: Rectangle {
                            color: parent.pressed ? "#1565c0" : (parent.hovered ? "#1e88e5" : "#1976d2")
                            radius: 4
                        }
                        
                        onClicked: manager.pasteImageFromClipboard()
                    }
                    
                    Text {
                        text: I18n.t("agentOrDropImage", appSettings.language)
                        font.pixelSize: 12
                        color: "#999"
                    }
                    
                    Item { Layout.fillWidth: true }
                    
                    Text {
                        text: I18n.t("agentImageCount", appSettings.language).replace("{0}", manager.currentImages.length)
                        font.pixelSize: 12
                        color: "#666"
                    }
                }
                
                // 图片网格 + 拖放区域
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: imageDropArea.containsDrag ? "#e3f2fd" : "white"
                    border.color: imageDropArea.containsDrag ? "#1976d2" : "#e0e0e0"
                    border.width: imageDropArea.containsDrag ? 2 : 1
                    radius: 8
                    
                    DropArea {
                        id: imageDropArea
                        anchors.fill: parent
                        
                        onDropped: function(drop) {
                            if (drop.hasUrls) {
                                manager.addImagesFromUrls(drop.urls)
                            }
                        }
                    }
                    
                    // 空状态
                    Text {
                        anchors.centerIn: parent
                        text: "📷\n\n" + I18n.t("agentDropImageHint", appSettings.language)
                        font.pixelSize: 14
                        color: "#999"
                        horizontalAlignment: Text.AlignHCenter
                        visible: manager.currentImages.length === 0
                    }
                    
                    // 图片网格
                    ScrollView {
                        anchors.fill: parent
                        anchors.margins: 10
                        clip: true
                        visible: manager.currentImages.length > 0
                        
                        GridView {
                            id: imageGrid
                            cellWidth: 160
                            cellHeight: 180
                            model: manager.currentImages
                            
                            delegate: Rectangle {
                                width: 150
                                height: 170
                                color: imageItemHover.containsMouse ? "#f5f5f5" : "white"
                                border.color: "#e0e0e0"
                                border.width: 1
                                radius: 6
                                
                                MouseArea {
                                    id: imageItemHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.RightButton
                                    
                                    onClicked: function(mouse) {
                                        if (mouse.button === Qt.RightButton) {
                                            imageContextMenu.imagePath = modelData
                                            imageContextMenu.popup()
                                        }
                                    }
                                }
                                
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 6
                                    
                                    Image {
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        source: "file:///" + modelData
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                    }
                                    
                                    Text {
                                        Layout.fillWidth: true
                                        text: modelData.split("/").pop().split("\\").pop()
                                        font.pixelSize: 11
                                        color: "#666"
                                        elide: Text.ElideMiddle
                                        horizontalAlignment: Text.AlignHCenter
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    // 文件树右键菜单
    Menu {
        id: treeContextMenu
        property string targetPath: ""
        property string targetName: ""
        property bool isDir: false
        
        MenuItem {
            text: I18n.t("agentNewFileTitle", appSettings.language)
            visible: treeContextMenu.isDir
            height: visible ? implicitHeight : 0
            onTriggered: {
                createDialog.parentPath = treeContextMenu.targetPath
                createDialog.isFolder = false
                createDialog.open()
            }
        }
        
        MenuItem {
            text: I18n.t("agentNewFolderTitle", appSettings.language)
            visible: treeContextMenu.isDir
            height: visible ? implicitHeight : 0
            onTriggered: {
                createDialog.parentPath = treeContextMenu.targetPath
                createDialog.isFolder = true
                createDialog.open()
            }
        }
        
        MenuSeparator { 
            visible: treeContextMenu.isDir
            height: visible ? implicitHeight : 0
        }
        
        MenuItem {
            text: I18n.t("agentRename", appSettings.language)
            onTriggered: {
                renameDialog.oldPath = treeContextMenu.targetPath
                renameDialog.oldName = treeContextMenu.targetName
                renameDialog.open()
            }
        }
        
        MenuItem {
            text: I18n.t("agentDelete", appSettings.language)
            onTriggered: {
                deleteDialog.targetPath = treeContextMenu.targetPath
                deleteDialog.targetName = treeContextMenu.targetName
                deleteDialog.open()
            }
        }
        
        MenuSeparator {}
        
        MenuItem {
            text: I18n.t("agentOpenInExplorer", appSettings.language)
            onTriggered: manager.openInExplorer(treeContextMenu.targetPath)
        }
    }
    
    // 图片右键菜单
    Menu {
        id: imageContextMenu
        property string imagePath: ""
        
        MenuItem {
            text: I18n.t("agentCopyAbsPath", appSettings.language)
            onTriggered: manager.copyToClipboard(manager.getAbsolutePath(imageContextMenu.imagePath))
        }
        
        MenuItem {
            text: I18n.t("agentCopyRelPath", appSettings.language)
            onTriggered: manager.copyToClipboard(manager.getRelativePath(imageContextMenu.imagePath))
        }
        
        MenuSeparator {}
        
        MenuItem {
            text: I18n.t("agentOpenInExplorer", appSettings.language)
            onTriggered: manager.openInExplorer(imageContextMenu.imagePath)
        }
        
        MenuSeparator {}
        
        MenuItem {
            text: I18n.t("agentDelete", appSettings.language)
            onTriggered: manager.deleteImage(imageContextMenu.imagePath)
        }
    }
    
    // 辅助函数：将树形结构扁平化用于ListView显示
    function flattenTree(tree) {
        var result = []
        for (var i = 0; i < tree.length; i++) {
            var item = tree[i]
            result.push(item)
            if (item.isDir && item.children && item.children.length > 0) {
                var children = flattenTree(item.children)
                for (var j = 0; j < children.length; j++) {
                    result.push(children[j])
                }
            }
        }
        return result
    }

    // HTML 特殊字符转义
    function escapeHtml(s) {
        if (!s) return ""
        return s.replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/\"/g, "&quot;")
    }

    // 行内 Markdown 解析：粗体、斜体、删除线、行内代码、链接、图片
    function inlineMd(text) {
        if (!text) return ""
        var s = escapeHtml(text)
        // 行内代码先处理，避免被其他规则干扰
        s = s.replace(/`([^`]+)`/g, '<code style="background-color:#f0f0f0;padding:1px 4px;border-radius:3px;font-family:Consolas,Monaco,monospace;color:#c7254e;">$1</code>')
        // 图片 ![alt](url)
        s = s.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, '<img alt="$1" src="$2" style="max-width:100%;"/>')
        // 链接 [text](url)
        s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, '<a href="$2" style="color:#1976d2;text-decoration:none;">$1</a>')
        // 粗体 **text** 或 __text__
        s = s.replace(/\*\*([^*]+)\*\*/g, '<b>$1</b>')
        s = s.replace(/__([^_]+)__/g, '<b>$1</b>')
        // 斜体 *text* 或 _text_
        s = s.replace(/(^|[^*])\*([^*\n]+)\*/g, '$1<i>$2</i>')
        s = s.replace(/(^|[^_])_([^_\n]+)_/g, '$1<i>$2</i>')
        // 删除线 ~~text~~
        s = s.replace(/~~([^~]+)~~/g, '<s>$1</s>')
        return s
    }

    // Markdown -> HTML 转换（覆盖常用语法）
    function markdownToHtml(md) {
        if (!md) return ""
        var lines = md.split(/\r?\n/)
        var html = []
        var i = 0
        var inUl = false, inOl = false, inCode = false, inBq = false
        var codeBuf = []

        function closeLists() {
            if (inUl) { html.push("</ul>"); inUl = false }
            if (inOl) { html.push("</ol>"); inOl = false }
        }
        function closeBq() {
            if (inBq) { html.push("</blockquote>"); inBq = false }
        }

        while (i < lines.length) {
            var line = lines[i]
            // 代码块围栏
            if (/^\s*```/.test(line)) {
                if (!inCode) {
                    closeLists(); closeBq()
                    inCode = true
                    codeBuf = []
                } else {
                    var lang = line.replace(/^\s*```/, "").trim()
                    var codeStyle = "display:block;background-color:#f5f5f5;border:1px solid #e0e0e0;border-radius:4px;padding:10px;font-family:Consolas,Monaco,monospace;font-size:13px;white-space:pre-wrap;word-wrap:break-word;color:#333;"
                    html.push('<pre style="' + codeStyle + '"><code>' + escapeHtml(codeBuf.join("\n")) + '</code></pre>')
                    inCode = false
                }
                i++; continue
            }
            if (inCode) { codeBuf.push(line); i++; continue }

            // 空行：关闭当前段落
            if (/^\s*$/.test(line)) {
                closeLists(); closeBq()
                i++; continue
            }

            // 标题 ######
            var h = /^(#{1,6})\s+(.*)$/.exec(line)
            if (h) {
                closeLists(); closeBq()
                var level = h[1].length
                var sizes = ["24px", "21px", "18px", "16px", "15px", "14px"]
                var style = "color:#222;margin:12px 0 6px 0;font-weight:bold;line-height:1.3;font-size:" + sizes[level - 1] + ";"
                html.push('<h' + level + ' style="' + style + '">' + inlineMd(h[2]) + '</h' + level + '>')
                i++; continue
            }

            // 水平线
            if (/^\s*([-*_])\1{2,}\s*$/.test(line)) {
                closeLists(); closeBq()
                html.push('<hr style="border:none;border-top:1px solid #e0e0e0;margin:12px 0;"/>')
                i++; continue
            }

            // 引用
            var bq = /^\s*>\s?(.*)$/.exec(line)
            if (bq) {
                closeLists()
                if (!inBq) { html.push('<blockquote style="margin:6px 0;padding:6px 12px;border-left:4px solid #1976d2;background-color:#f5f9fd;color:#555;">'); inBq = true }
                html.push(inlineMd(bq[1]) + "<br/>")
                i++
                // 连续引用已在循环里累积；若下一行不是引用，下一次空行/标题会关闭
                continue
            }

            // 无序列表
            var ul = /^\s*[-*+]\s+(.*)$/.exec(line)
            if (ul) {
                closeBq()
                if (!inUl) { html.push('<ul style="margin:6px 0;padding-left:24px;color:#333;">'); inUl = true }
                if (inOl) { html.push("</ol>"); inOl = false }
                html.push('<li style="margin:2px 0;">' + inlineMd(ul[1]) + '</li>')
                i++; continue
            }

            // 有序列表
            var ol = /^\s*\d+\.\s+(.*)$/.exec(line)
            if (ol) {
                closeBq()
                if (!inOl) { html.push('<ol style="margin:6px 0;padding-left:24px;color:#333;">'); inOl = true }
                if (inUl) { html.push("</ul>"); inUl = false }
                html.push('<li style="margin:2px 0;">' + inlineMd(ol[1]) + '</li>')
                i++; continue
            }

            // 表格（简化：仅支持 | 表头 | 表格 | 分隔行 |...|）
            if (/^\s*\|.*\|\s*$/.test(line) && i + 1 < lines.length && /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)+\|?\s*$/.test(lines[i + 1])) {
                closeLists(); closeBq()
                var headerCells = line.replace(/^\s*\|/, "").replace(/\|\s*$/, "").split("|")
                var alignCells = lines[i + 1].replace(/^\s*\|/, "").replace(/\|\s*$/, "").split("|")
                var tStyle = "border-collapse:collapse;margin:8px 0;width:100%;font-size:13px;"
                var thStyle = "border:1px solid #e0e0e0;padding:6px 10px;background-color:#f5f5f5;text-align:left;font-weight:bold;"
                var tdStyle = "border:1px solid #e0e0e0;padding:6px 10px;"
                html.push('<table style="' + tStyle + '"><thead><tr>')
                for (var c = 0; c < headerCells.length; c++) {
                    html.push('<th style="' + thStyle + '">' + inlineMd(headerCells[c].trim()) + '</th>')
                }
                html.push('</tr></thead><tbody>')
                i += 2
                while (i < lines.length && /^\s*\|.*\|\s*$/.test(lines[i]) && !/^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)+\|?\s*$/.test(lines[i])) {
                    var row = lines[i].replace(/^\s*\|/, "").replace(/\|\s*$/, "").split("|")
                    html.push('<tr>')
                    for (var k = 0; k < row.length; k++) {
                        html.push('<td style="' + tdStyle + '">' + inlineMd(row[k].trim()) + '</td>')
                    }
                    html.push('</tr>')
                    i++
                }
                html.push('</tbody></table>')
                continue
            }

            // 普通段落：聚合连续非空非特殊行
            var paraLines = [line]
            i++
            while (i < lines.length
                   && !/^\s*$/.test(lines[i])
                   && !/^#{1,6}\s+/.test(lines[i])
                   && !/^\s*```/.test(lines[i])
                   && !/^\s*[-*+]\s+/.test(lines[i])
                   && !/^\s*\d+\.\s+/.test(lines[i])
                   && !/^\s*>\s?/.test(lines[i])
                   && !/^\s*\|.*\|\s*$/.test(lines[i])
                   && !/^\s*([-*_])\1{2,}\s*$/.test(lines[i])) {
                paraLines.push(lines[i])
                i++
            }
            closeLists(); closeBq()
            html.push('<p style="margin:6px 0;line-height:1.6;color:#333;">' + inlineMd(paraLines.join("<br/>")) + '</p>')
        }

        closeLists(); closeBq()
        return html.join("")
    }
}
