import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../i18n/i18n.js" as I18n

Window {
    id: helpWindow
    width: 650
    height: 550
    minimumWidth: 500
    minimumHeight: 400
    title: I18n.t("toolHelp", appSettings.language)
    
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
                
                // 欢迎卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: welcomeContent.height + 32
                    color: "white"
                    border.color: "#e0e0e0"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: welcomeContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12
                        
                        Text {
                            text: I18n.t("helpWelcome", appSettings.language)
                            font.pixelSize: 18
                            font.bold: true
                            color: "#333"
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: I18n.t("helpWelcomeDesc", appSettings.language)
                            font.pixelSize: 14
                            color: "#666"
                            wrapMode: Text.Wrap
                            lineHeight: 1.5
                        }
                    }
                }
                
                // 基本操作卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: basicContent.height + 32
                    color: "white"
                    border.color: "#e0e0e0"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: basicContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12
                        
                        Text {
                            text: I18n.t("helpBasic", appSettings.language)
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic1", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic2", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic3", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic4", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic5", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                }
                
                // 工具分类卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: categoryContent.height + 32
                    color: "white"
                    border.color: "#e0e0e0"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: categoryContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12
                        
                        Text {
                            text: I18n.t("helpCategory", appSettings.language)
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        Grid {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: 8
                            columnSpacing: 16
                            
                            Text { text: I18n.t("helpCatEncode", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatEncodeDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatString", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatStringDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatDev", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatDevDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatEncrypt", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatEncryptDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatRandom", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatRandomDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatNetwork", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatNetworkDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatHardware", appSettings.language); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatHardwareDesc", appSettings.language); font.pixelSize: 12; color: "#888" }
                        }
                    }
                }
                
                // 快捷键卡片
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: shortcutContent.height + 32
                    color: "white"
                    border.color: "#e0e0e0"
                    border.width: 1
                    radius: 8
                    
                    ColumnLayout {
                        id: shortcutContent
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12
                        
                        Text {
                            text: I18n.t("helpShortcut", appSettings.language)
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut1", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut2", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut3", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut4", appSettings.language)
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                }
                
                // 底部提示
                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    text: I18n.t("helpFooter", appSettings.language)
                    font.pixelSize: 12
                    color: "#999"
                    horizontalAlignment: Text.AlignHCenter
                }
                
                Item { Layout.preferredHeight: 16 }
            }
            
            ScrollBar.vertical: ScrollBar { }
        }
    }
}
