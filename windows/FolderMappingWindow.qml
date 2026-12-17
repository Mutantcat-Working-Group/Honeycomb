import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
import Honeycomb
import "../i18n/i18n.js" as I18n

Window {
    id: folderMappingWindow
    width: 700
    height: 600
    title: I18n.t("toolFolderMapping", appSettings.language)
    flags: Qt.Window
    modality: Qt.NonModal
    
    // 窗口关闭时停止服务器
    onClosing: {
        if (httpServer.isRunning) {
            httpServer.stopServer()
        }
    }
    
    // C++ 后端实例
    FolderHttpServer {
        id: httpServer
        
        onLogMessage: function(message) {
            logModel.append({text: message})
            // 限制日志数量
            if (logModel.count > 200) {
                logModel.remove(0)
            }
            // 自动滚动到底部
            logListView.positionViewAtEnd()
        }
    }
    
    // 日志模型
    ListModel {
        id: logModel
    }
    
    // 文件夹选择对话框
    FolderDialog {
        id: folderDialog
        title: I18n.t("selectFolder", appSettings.language)
        onAccepted: {
            httpServer.folderPath = selectedFolder
        }
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#f9f9f9"
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15
            
            // 标题
            Text {
                text: I18n.t("toolFolderMapping", appSettings.language)
                font.pixelSize: 22
                font.bold: true
                color: "#333333"
                Layout.alignment: Qt.AlignHCenter
            }
            
            Text {
                text: I18n.t("toolFolderMappingDesc", appSettings.language)
                font.pixelSize: 14
                color: "#666666"
                Layout.alignment: Qt.AlignHCenter
            }
            
            // 分隔线
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#e0e0e0"
            }
            
            // 配置区域
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 150
                color: "white"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 6
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 12
                    
                    // 文件夹选择
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        
                        Text {
                            text: I18n.t("folderPath", appSettings.language)
                            font.pixelSize: 14
                            font.bold: true
                            color: "#333333"
                            Layout.preferredWidth: 90
                        }
                        
                        TextField {
                            id: folderInput
                            Layout.fillWidth: true
                            text: httpServer.folderPath
                            placeholderText: I18n.t("selectFolderPlaceholder", appSettings.language)
                            font.pixelSize: 13
                            readOnly: httpServer.isRunning
                            
                            background: Rectangle {
                                color: httpServer.isRunning ? "#f5f5f5" : "white"
                                border.color: folderInput.focus ? "#1976d2" : "#e0e0e0"
                                border.width: folderInput.focus ? 2 : 1
                                radius: 4
                            }
                            
                            onTextChanged: {
                                if (!httpServer.isRunning) {
                                    httpServer.folderPath = text
                                }
                            }
                        }
                        
                        Button {
                            text: I18n.t("browse", appSettings.language)
                            enabled: !httpServer.isRunning
                            Layout.preferredWidth: 80
                            
                            background: Rectangle {
                                color: parent.enabled ? (parent.hovered ? "#e3f2fd" : "white") : "#f5f5f5"
                                border.color: parent.enabled ? "#1976d2" : "#ccc"
                                border.width: 1
                                radius: 4
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 13
                                color: parent.enabled ? "#1976d2" : "#999"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                folderDialog.open()
                            }
                        }
                    }
                    
                    // 端口设置
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        
                        Text {
                            text: I18n.t("portNumber", appSettings.language)
                            font.pixelSize: 14
                            font.bold: true
                            color: "#333333"
                            Layout.preferredWidth: 90
                        }
                        
                        // 自定义端口输入：± 按钮 + 居中数字，避免 Qt 默认 SpinBox 数字偏左、5 位数被挤压
                        Rectangle {
                            id: portBox
                            Layout.preferredWidth: 150
                            Layout.preferredHeight: 32
                            enabled: !httpServer.isRunning
                            color: httpServer.isRunning ? "#f5f5f5" : "white"
                            border.color: portInput.activeFocus ? "#1976d2" : "#e0e0e0"
                            border.width: 1
                            radius: 4

                            // 内部数字编辑（居中显示）
                            TextField {
                                id: portInput
                                anchors.left: parent.left
                                anchors.right: minusBtn.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                horizontalAlignment: TextInput.AlignHCenter
                                verticalAlignment: TextInput.AlignVCenter
                                inputMethodHints: Qt.ImhDigitsOnly
                                validator: IntValidator { bottom: 1; top: 65535 }
                                font.pixelSize: 14
                                color: "#333333"
                                selectByMouse: true
                                text: String(httpServer.port)
                                // 去掉 TextField 默认的背景/边框，只保留 Rectangle 外壳
                                background: Item {}

                                // 反向同步：C++ 后端端口变化时回灌到 TextField，避免覆盖用户当前焦点
                                property bool _syncingFromBackend: false

                                Connections {
                                    target: httpServer
                                    function onPortChanged() {
                                        var s = String(httpServer.port)
                                        if (portInput.text !== s) {
                                            portInput._syncingFromBackend = true
                                            portInput.text = s
                                            portInput._syncingFromBackend = false
                                        }
                                    }
                                }

                                property int value: {
                                    var n = parseInt(text)
                                    if (isNaN(n) || n < 1) return 1
                                    if (n > 65535) return 65535
                                    return n
                                }

                                onTextChanged: {
                                    if (_syncingFromBackend) return
                                    if (text === "") return
                                    var n = parseInt(text)
                                    if (!isNaN(n)) httpServer.port = n
                                }
                            }

                            // 减号按钮
                            Button {
                                id: minusBtn
                                anchors.right: plusBtn.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 32
                                enabled: !httpServer.isRunning && portInput.value > 1
                                text: "−"
                                font.pixelSize: 16
                                font.bold: true
                                onClicked: {
                                    var n = portInput.value - 1
                                    if (n < 1) n = 1
                                    portInput.text = String(n)
                                }
                                background: Rectangle {
                                    color: minusBtn.hovered && minusBtn.enabled ? "#e3f2fd" : "transparent"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: minusBtn.text
                                    color: minusBtn.enabled ? "#1976d2" : "#bbb"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font: minusBtn.font
                                }
                            }

                            // 加号按钮
                            Button {
                                id: plusBtn
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 32
                                enabled: !httpServer.isRunning && portInput.value < 65535
                                text: "+"
                                font.pixelSize: 16
                                font.bold: true
                                onClicked: {
                                    var n = portInput.value + 1
                                    if (n > 65535) n = 65535
                                    portInput.text = String(n)
                                }
                                background: Rectangle {
                                    color: plusBtn.hovered && plusBtn.enabled ? "#e3f2fd" : "transparent"
                                    radius: 4
                                }
                                contentItem: Text {
                                    text: plusBtn.text
                                    color: plusBtn.enabled ? "#1976d2" : "#bbb"
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    font: plusBtn.font
                                }
                            }

                            // 内部竖向分隔线（在 ± 中间，视觉上分组）
                            Rectangle {
                                anchors.left: portInput.right
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 1
                                color: "#e0e0e0"
                            }
                        }
                        
                        Text {
                            text: I18n.t("portRange", appSettings.language)
                            font.pixelSize: 12
                            color: "#888"
                        }

                        CheckBox {
                            id: allowLanBox
                            text: I18n.t("allowLan", appSettings.language)
                            font.pixelSize: 12
                            checked: httpServer.allowLan
                            enabled: !httpServer.isRunning
                            onToggled: httpServer.allowLan = checked
                            ToolTip.visible: hovered
                            ToolTip.text: I18n.t("allowLanHint", appSettings.language)
                        }

                        Item { Layout.fillWidth: true }
                    }
                    
                    // 操作按钮
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 15
                        
                        Button {
                            id: startBtn
                            text: httpServer.isRunning ? I18n.t("stopServer", appSettings.language) : I18n.t("startServer", appSettings.language)
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 36
                            
                            background: Rectangle {
                                color: {
                                    if (httpServer.isRunning) {
                                        return parent.hovered ? "#d32f2f" : "#f44336"
                                    } else {
                                        return parent.hovered ? "#388e3c" : "#4caf50"
                                    }
                                }
                                radius: 4
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                font.pixelSize: 14
                                font.bold: true
                                color: "white"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                if (httpServer.isRunning) {
                                    httpServer.stopServer()
                                } else {
                                    httpServer.startServer()
                                }
                            }
                        }
                        
                        // 状态显示
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            color: httpServer.isRunning ? "#e8f5e9" : "#fff3e0"
                            radius: 4
                            border.color: httpServer.isRunning ? "#4caf50" : "#ff9800"
                            border.width: 1
                            
                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 8
                                
                                // 状态指示灯
                                Rectangle {
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: httpServer.isRunning ? "#4caf50" : "#ff9800"
                                    
                                    SequentialAnimation on opacity {
                                        running: httpServer.isRunning
                                        loops: Animation.Infinite
                                        NumberAnimation { to: 0.3; duration: 800 }
                                        NumberAnimation { to: 1.0; duration: 800 }
                                    }
                                }
                                
                                Text {
                                    text: httpServer.statusMessage || I18n.t("serverStopped", appSettings.language)
                                    font.pixelSize: 12
                                    color: httpServer.isRunning ? "#2e7d32" : "#e65100"
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                
                                // 请求计数
                                Text {
                                    visible: httpServer.isRunning
                                    text: I18n.t("requestCount", appSettings.language) + " " + httpServer.requestCount
                                    font.pixelSize: 12
                                    color: "#666"
                                }
                            }
                        }
                    }
                }
            }
            
            // 访问地址提示（运行时显示）
            Rectangle {
                visible: httpServer.isRunning
                Layout.fillWidth: true
                Layout.preferredHeight: 60
                color: "#e3f2fd"
                radius: 6
                border.color: "#1976d2"
                border.width: 1
                
                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 15
                    
                    Text {
                        text: "🌐"
                        font.pixelSize: 24
                    }
                    
                    Column {
                        Layout.fillWidth: true
                        spacing: 4
                        
                        Text {
                            text: I18n.t("accessUrl", appSettings.language)
                            font.pixelSize: 12
                            color: "#666"
                        }
                        
                        Text {
                            id: urlText
                            text: "http://localhost:" + httpServer.port
                            font.pixelSize: 14
                            font.bold: true
                            color: "#1976d2"
                            
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Qt.openUrlExternally(urlText.text)
                                }
                            }
                        }
                    }
                    
                    Button {
                        text: I18n.t("openInBrowser", appSettings.language)
                        Layout.preferredHeight: 32
                        
                        background: Rectangle {
                            color: parent.hovered ? "#1565c0" : "#1976d2"
                            radius: 4
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        onClicked: {
                            Qt.openUrlExternally(urlText.text)
                        }
                    }
                    
                    Button {
                        text: I18n.t("copyUrl", appSettings.language)
                        Layout.preferredHeight: 32
                        
                        background: Rectangle {
                            color: parent.hovered ? "#e3f2fd" : "white"
                            border.color: "#1976d2"
                            border.width: 1
                            radius: 4
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            font.pixelSize: 12
                            color: "#1976d2"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        
                        onClicked: {
                            urlText.selectAll()
                            // 复制到剪贴板
                            var textEdit = Qt.createQmlObject('import QtQuick; TextEdit { visible: false }', folderMappingWindow)
                            textEdit.text = urlText.text
                            textEdit.selectAll()
                            textEdit.copy()
                            textEdit.destroy()
                            
                            copyToast.show()
                        }
                    }
                }
            }
            
            // 日志区域标题
            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                
                Text {
                    text: I18n.t("serverLog", appSettings.language)
                    font.pixelSize: 14
                    font.bold: true
                    color: "#333"
                }
                
                Item { Layout.fillWidth: true }
                
                Button {
                    text: I18n.t("clearLog", appSettings.language)
                    Layout.preferredHeight: 28
                    
                    background: Rectangle {
                        color: parent.hovered ? "#ffebee" : "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 4
                    }
                    
                    contentItem: Text {
                        text: parent.text
                        font.pixelSize: 12
                        color: "#666"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    
                    onClicked: {
                        logModel.clear()
                    }
                }
            }
            
            // 日志列表
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#1e1e1e"
                radius: 6
                
                ListView {
                    id: logListView
                    anchors.fill: parent
                    anchors.margins: 10
                    model: logModel
                    clip: true
                    spacing: 2
                    
                    ScrollBar.vertical: ScrollBar {
                        active: true
                        policy: ScrollBar.AsNeeded
                    }
                    
                    delegate: Text {
                        width: logListView.width
                        text: model.text
                        font.family: "Consolas, Monaco, 'Courier New', monospace"
                        font.pixelSize: 12
                        color: {
                            if (model.text.indexOf("[错误]") >= 0 || model.text.indexOf("[拒绝]") >= 0) return "#f44336"
                            if (model.text.indexOf("[404]") >= 0 || model.text.indexOf("[500]") >= 0) return "#ff9800"
                            if (model.text.indexOf("[200]") >= 0) return "#4caf50"
                            if (model.text.indexOf("[启动]") >= 0) return "#2196f3"
                            if (model.text.indexOf("[停止]") >= 0) return "#9c27b0"
                            if (model.text.indexOf("[信息]") >= 0) return "#00bcd4"
                            return "#aaa"
                        }
                        wrapMode: Text.WrapAnywhere
                    }
                    
                    // 空状态提示
                    Text {
                        visible: logModel.count === 0
                        anchors.centerIn: parent
                        text: I18n.t("noLogs", appSettings.language)
                        font.pixelSize: 13
                        color: "#666"
                    }
                }
            }
        }
    }
    
    // 复制成功提示
    Rectangle {
        id: copyToast
        width: 120
        height: 36
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 80
        color: "#323232"
        radius: 18
        opacity: 0
        visible: opacity > 0
        
        function show() {
            toastAnim.restart()
        }
        
        Text {
            anchors.centerIn: parent
            text: I18n.t("copied", appSettings.language)
            font.pixelSize: 13
            color: "white"
        }
        
        SequentialAnimation {
            id: toastAnim
            NumberAnimation { target: copyToast; property: "opacity"; to: 1; duration: 150 }
            PauseAnimation { duration: 1500 }
            NumberAnimation { target: copyToast; property: "opacity"; to: 0; duration: 300 }
        }
    }
}
