import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../i18n/i18n.js" as I18n

Window {
    id: settingsWindow
    width: 500
    height: 300
    minimumWidth: 400
    minimumHeight: 300
    title: I18n.t("toolSettings", appSettings.language)
    
    Rectangle {
        anchors.fill: parent
        color: "#f5f5f5"
        
        Flickable {
            anchors.fill: parent
            anchors.margins: 16
            contentWidth: width
            contentHeight: contentColumn.height
            clip: true
            
            ColumnLayout {
                id: contentColumn
                width: parent.width
                spacing: 16
                
                // 语言设置卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: langContent.height + 32
                    color: "white"
                    border.color: "#e0e0e0"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: langContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 16
                        
                        Text {
                            text: "🌐 " + I18n.t("settingsLanguage", appSettings.language)
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: I18n.t("settingsLanguageDesc", appSettings.language)
                            font.pixelSize: 13
                            color: "#666"
                            wrapMode: Text.Wrap
                        }
                        
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            
                            Text {
                                text: I18n.t("currentLanguage", appSettings.language)
                                font.pixelSize: 14
                                color: "#333"
                            }
                            
                            ComboBox {
                                id: langComboBox
                                Layout.preferredWidth: 200
                                // 语言名是自称（endonym），按惯例两种语言下都显示原文，
                                // 故意不进语言表：i18n-ignore
                                model: ListModel {
                                    ListElement { text: "简体中文"; value: "zh_CN" } // i18n-ignore
                                    ListElement { text: "English"; value: "en_US" }
                                }
                                textRole: "text"
                                
                                // 读 appSettings 而不是 I18n.currentLang：
                                // 前者是可观察属性，语言从别处变更时下拉框也会跟上。
                                currentIndex: appSettings.language === "en_US" ? 1 : 0
                                
                                delegate: ItemDelegate {
                                    width: langComboBox.width
                                    contentItem: Text {
                                        text: model.text
                                        font.pixelSize: 13
                                        color: "#333"
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    highlighted: langComboBox.highlightedIndex === index
                                }
                                
                                contentItem: Text {
                                    leftPadding: 10
                                    text: langComboBox.displayText
                                    font.pixelSize: 13
                                    color: "#333"
                                    verticalAlignment: Text.AlignVCenter
                                }
                                
                                background: Rectangle {
                                    color: "white"
                                    border.color: langComboBox.pressed ? "#1976d2" : "#e0e0e0"
                                    border.width: 1
                                    radius: 4
                                    implicitHeight: 36
                                }
                                
                                // 用 onActivated 而不是 onCurrentIndexChanged：
                                // 前者只在用户真正操作时触发，不会把绑定求值
                                // 造成的索引变化当成一次语言选择写回配置。
                                onActivated: {
                                    var selectedLang = model.get(currentIndex).value
                                    if (appSettings.language !== selectedLang) {
                                        // appSettings 是可观察属性，这一句就会让所有
                                        // 带 appSettings.language 实参的绑定重算，
                                        // 包括已经打开的工具窗口标题和正文。
                                        appSettings.language = selectedLang
                                        // 命令式代码（状态栏、提示）读的是 currentLang。
                                        I18n.setLanguage(selectedLang)
                                    }
                                }
                            }
                        }
                    }
                }
                
                // 提示卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: tipContent.height + 32
                    color: "#fff8e1"
                    border.color: "#ffe082"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: tipContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12
                        
                        Text {
                            text: "💡 " + I18n.t("settingsTip", appSettings.language)
                            font.pixelSize: 14
                            font.bold: true
                            color: "#f57c00"
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: I18n.t("settingsTipDesc", appSettings.language)
                            font.pixelSize: 13
                            color: "#666"
                            wrapMode: Text.Wrap
                            lineHeight: 1.4
                        }
                    }
                }
                
                Item { Layout.fillHeight: true }
            }
        }
    }
}
