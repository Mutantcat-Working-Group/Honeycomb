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
    title: I18n.t("toolHelp")
    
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
                            text: I18n.t("helpWelcome")
                            font.pixelSize: 18
                            font.bold: true
                            color: "#333"
                        }
                        
                        Text {
                            Layout.fillWidth: true
                            text: I18n.t("helpWelcomeDesc")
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
                            text: I18n.t("helpBasic")
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic1")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic2")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic3")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic4")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpBasic5")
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
                            text: I18n.t("helpCategory")
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        Grid {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: 8
                            columnSpacing: 16
                            
                            Text { text: I18n.t("helpCatEncode"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatEncodeDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatString"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatStringDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatDev"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatDevDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatEncrypt"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatEncryptDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatRandom"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatRandomDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatNetwork"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatNetworkDesc"); font.pixelSize: 12; color: "#888" }
                            
                            Text { text: I18n.t("helpCatHardware"); font.pixelSize: 13; color: "#555" }
                            Text { text: I18n.t("helpCatHardwareDesc"); font.pixelSize: 12; color: "#888" }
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
                            text: I18n.t("helpShortcut")
                            font.pixelSize: 16
                            font.bold: true
                            color: "#333"
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut1")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut2")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut3")
                                font.pixelSize: 13
                                color: "#555"
                                wrapMode: Text.Wrap
                            }
                            
                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("helpShortcut4")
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
                    text: I18n.t("helpFooter")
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
