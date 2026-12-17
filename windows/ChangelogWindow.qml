import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../i18n/i18n.js" as I18n

Window {
    id: changelogWindow
    width: 700
    height: 500
    title: I18n.t("changelogTitle", appSettings.language)
    flags: Qt.Window
    modality: Qt.NonModal
    readonly property var tagColors: [
        "#e53935", "#00897b", "#3949ab", "#f4511e", "#8e24aa",
        "#00838f", "#43a047", "#5e35b1", "#d81b60"
    ]
    
    Rectangle {
        anchors.fill: parent
        color: "#f9f9f9"
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 30
            spacing: 20
            
            // 标题
            Text {
                text: I18n.t("changelogTitle", appSettings.language)
                font.pixelSize: 24
                font.bold: true
                color: "#333"
                Layout.alignment: Qt.AlignHCenter
            }
            
            // 分隔线
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: "#e0e0e0"
            }
            
            // 更新日志内容区域
            ScrollView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                
                ColumnLayout {
                    width: changelogWindow.width - 60
                    spacing: 15

                    // 更新条目 - 1.1.20261217
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 175
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[8]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20261217"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20261217", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20261217Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20261113
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 175
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[8]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20261113"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20261113", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20261113Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.0.20260929
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 175
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[7]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.0.20260929"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260929", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260929Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.0.20260924
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 132
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[6]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.0.20260924"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260924", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260924Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.0.20260923
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 120
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[5]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.0.20260923"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260923", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260923Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.0.20260920
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[4]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.0.20260920"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260920", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260920Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260723
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[4]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260723"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260723", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260723Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.0.20260722
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[0]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.0.20260722"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260722", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260722Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260718
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[1]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260718"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260718", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260718Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260714
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[2]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260714"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260714", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260714Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260712
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[3]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260712"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260712", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260712Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260711
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15

                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[4]
                                radius: 6

                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260711"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }

                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5

                                Text {
                                    text: I18n.t("changelog20260711", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }

                                Text {
                                    text: I18n.t("changelog20260711Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // 更新条目 - 1.1.20260707
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15
                            
                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[5]
                                radius: 6
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260707"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }
                            
                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5
                                
                                Text {
                                    text: I18n.t("changelog20260707", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }
                                
                                Text {
                                    text: I18n.t("changelog20260707Desc", appSettings.language)
                                    width: parent.width
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                    
                    // 更新条目 - 1.1.20260322
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 80
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15
                            
                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[6]
                                radius: 6
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260322"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }
                            
                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5
                                
                                Text {
                                    text: I18n.t("changelogNewTools", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }
                                
                                Text {
                                    text: I18n.t("changelogNewToolsDesc", appSettings.language)
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                    
                    // 更新条目 - 1.1.20260101
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 80
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15
                            
                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[7]
                                radius: 6
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20260101"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }
                            
                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5
                                
                                Text {
                                    text: I18n.t("changelogAIFeature", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }
                                
                                Text {
                                    text: I18n.t("changelogAIFeatureDesc", appSettings.language)
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                    
                    // 更新条目 - 1.1.20251209
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 80
                        color: "white"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 8
                        
                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 15
                            spacing: 15
                            
                            // 日期标签
                            Rectangle {
                                Layout.preferredWidth: 120
                                Layout.preferredHeight: 40
                                color: changelogWindow.tagColors[8]
                                radius: 6
                                
                                Text {
                                    anchors.centerIn: parent
                                    text: "1.1.20251209"
                                    font.pixelSize: 14
                                    font.bold: true
                                    color: "white"
                                }
                            }
                            
                            // 更新内容
                            Column {
                                Layout.fillWidth: true
                                spacing: 5
                                
                                Text {
                                    text: I18n.t("changelogQtMigration", appSettings.language)
                                    font.pixelSize: 16
                                    font.bold: true
                                    color: "#333"
                                }
                                
                                Text {
                                    text: I18n.t("changelogQtMigrationDesc", appSettings.language)
                                    font.pixelSize: 14
                                    color: "#666"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                    
                    // 占位空间
                    Item {
                        Layout.fillHeight: true
                    }
                }
            }
        }
    }
}
