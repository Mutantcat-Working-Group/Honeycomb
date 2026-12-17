import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Honeycomb
import "../i18n/i18n.js" as I18n

Window {
    id: mqttPublisherWindow
    width: 750
    height: 700
    title: I18n.t("toolMQTTPublisher", appSettings.language)
    flags: Qt.Window
    modality: Qt.NonModal
    
    MQTTPublisher {
        id: mqttPublisher
    }
    
    Rectangle {
        anchors.fill: parent
        color: "#f9f9f9"
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 20
            spacing: 15
            
            Text {
                text: I18n.t("toolMQTTPublisher", appSettings.language)
                font.pixelSize: 22
                font.bold: true
                color: "#333333"
                Layout.alignment: Qt.AlignHCenter
            }
            
            Text {
                text: I18n.t("toolMQTTPublisherDesc", appSettings.language)
                font.pixelSize: 14
                color: "#666666"
                Layout.alignment: Qt.AlignHCenter
            }
            
            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: "#e0e0e0"
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 230
                color: "white"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 6
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10
                    
                    Text {
                        text: I18n.t("connectionSettings", appSettings.language)
                        font.pixelSize: 16
                        font.bold: true
                        color: "#333333"
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("mqttBroker", appSettings.language)
                            font.pixelSize: 14
                            color: "#333333"
                            Layout.preferredWidth: 90
                        }
                        
                        TextField {
                            id: brokerInput
                            Layout.fillWidth: true
                            text: "tcp://broker.emqx.io:1883"
                            placeholderText: I18n.t("mqttBrokerHint", appSettings.language)
                            font.pixelSize: 14
                            
                            background: Rectangle {
                                color: "white"
                                border.color: brokerInput.focus ? "#1976d2" : "#e0e0e0"
                                border.width: brokerInput.focus ? 2 : 1
                                radius: 4
                            }
                            
                            Component.onCompleted: {
                                mqttPublisher.brokerUrl = text
                            }
                            
                            onTextChanged: {
                                mqttPublisher.brokerUrl = text
                            }
                        }
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("mqttClientId", appSettings.language)
                            font.pixelSize: 14
                            color: "#333333"
                            Layout.preferredWidth: 90
                        }
                        
                        TextField {
                            id: clientIdInput
                            Layout.fillWidth: true
                            text: mqttPublisher.clientId
                            placeholderText: I18n.t("mqttClientIdHint", appSettings.language)
                            font.pixelSize: 14
                            
                            background: Rectangle {
                                color: "white"
                                border.color: clientIdInput.focus ? "#1976d2" : "#e0e0e0"
                                border.width: clientIdInput.focus ? 2 : 1
                                radius: 4
                            }
                            
                            onTextChanged: {
                                mqttPublisher.clientId = text
                            }
                        }
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 5
                            
                            Text {
                                text: I18n.t("mqttUsername", appSettings.language)
                                font.pixelSize: 14
                                color: "#333333"
                            }
                            
                            TextField {
                                id: usernameInput
                                Layout.fillWidth: true
                                placeholderText: I18n.t("mqttUsernameHint", appSettings.language)
                                font.pixelSize: 14
                                
                                background: Rectangle {
                                    color: "white"
                                    border.color: usernameInput.focus ? "#1976d2" : "#e0e0e0"
                                    border.width: usernameInput.focus ? 2 : 1
                                    radius: 4
                                }
                                
                                onTextChanged: {
                                    mqttPublisher.username = text
                                }
                            }
                        }
                        
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 5
                            
                            Text {
                                text: I18n.t("mqttPassword", appSettings.language)
                                font.pixelSize: 14
                                color: "#333333"
                            }
                            
                            TextField {
                                id: passwordInput
                                Layout.fillWidth: true
                                placeholderText: I18n.t("mqttPasswordHint", appSettings.language)
                                font.pixelSize: 14
                                echoMode: TextInput.Password
                                
                                background: Rectangle {
                                    color: "white"
                                    border.color: passwordInput.focus ? "#1976d2" : "#e0e0e0"
                                    border.width: passwordInput.focus ? 2 : 1
                                    radius: 4
                                }
                                
                                onTextChanged: {
                                    mqttPublisher.password = text
                                }
                            }
                        }
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("connectionStatus", appSettings.language) + " " + mqttPublisher.connectionStatus
                            font.pixelSize: 14
                            font.bold: true
                            color: mqttPublisher.isConnected ? "#27ae60" : "#e74c3c"
                        }
                        
                        Rectangle {
                            width: 12
                            height: 12
                            radius: 6
                            color: mqttPublisher.isConnected ? "#27ae60" : "#e74c3c"
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        Button {
                            text: I18n.t("connectBtn", appSettings.language)
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 32
                            enabled: !mqttPublisher.isConnected
                            
                            background: Rectangle {
                                color: parent.pressed ? "#1565c0" : (parent.hovered ? "#1e88e5" : "#1976d2")
                                radius: 4
                                opacity: parent.enabled ? 1.0 : 0.5
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                mqttPublisher.connectToBroker()
                            }
                        }
                        
                        Button {
                            text: I18n.t("disconnectBtn", appSettings.language)
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 32
                            enabled: mqttPublisher.isConnected
                            
                            background: Rectangle {
                                color: parent.pressed ? "#d32f2f" : (parent.hovered ? "#e53935" : "#f44336")
                                radius: 4
                                opacity: parent.enabled ? 1.0 : 0.5
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                mqttPublisher.disconnect()
                            }
                        }
                    }
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 200
                color: "white"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 6
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10
                    
                    Text {
                        text: I18n.t("publishSettings", appSettings.language)
                        font.pixelSize: 16
                        font.bold: true
                        color: "#333333"
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("mqttTopic", appSettings.language)
                            font.pixelSize: 14
                            color: "#333333"
                            Layout.preferredWidth: 50
                        }
                        
                        TextField {
                            id: topicInput
                            Layout.fillWidth: true
                            text: "test/topic"
                            placeholderText: I18n.t("mqttTopicPubHint", appSettings.language)
                            font.pixelSize: 14
                            
                            background: Rectangle {
                                color: "white"
                                border.color: topicInput.focus ? "#1976d2" : "#e0e0e0"
                                border.width: topicInput.focus ? 2 : 1
                                radius: 4
                            }
                            
                            Component.onCompleted: {
                                mqttPublisher.topic = text
                            }
                            
                            onTextChanged: {
                                mqttPublisher.topic = text
                            }
                        }
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("mqttMessage", appSettings.language)
                            font.pixelSize: 14
                            color: "#333333"
                            Layout.preferredWidth: 50
                        }
                        
                        TextField {
                            id: messageInput
                            Layout.fillWidth: true
                            placeholderText: I18n.t("mqttMessageHint", appSettings.language)
                            font.pixelSize: 14
                            
                            background: Rectangle {
                                color: "white"
                                border.color: messageInput.focus ? "#1976d2" : "#e0e0e0"
                                border.width: messageInput.focus ? 2 : 1
                                radius: 4
                            }
                            
                            onTextChanged: {
                                mqttPublisher.message = text
                            }
                            
                            Keys.onReturnPressed: {
                                if (mqttPublisher.isConnected && text.length > 0) {
                                    mqttPublisher.publish()
                                }
                            }
                        }
                    }
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("mqttQos", appSettings.language)
                            font.pixelSize: 14
                            color: "#333333"
                            Layout.preferredWidth: 80
                        }
                        
                        ComboBox {
                            id: qosCombo
                            Layout.preferredWidth: 100
                            model: ["0", "1", "2"]
                            currentIndex: 1
                            
                            onCurrentIndexChanged: {
                                mqttPublisher.qos = currentIndex
                            }
                        }
                        
                        CheckBox {
                            id: retainedCheck
                            text: I18n.t("retainedMessage", appSettings.language)
                            font.pixelSize: 14
                            
                            onCheckedChanged: {
                                mqttPublisher.retained = checked
                            }
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        Button {
                            text: I18n.t("publishBtn", appSettings.language)
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 32
                            enabled: mqttPublisher.isConnected && messageInput.text.length > 0
                            
                            background: Rectangle {
                                color: parent.pressed ? "#1565c0" : (parent.hovered ? "#1e88e5" : "#1976d2")
                                radius: 4
                                opacity: parent.enabled ? 1.0 : 0.5
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                color: "white"
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                mqttPublisher.publish()
                            }
                        }
                    }
                }
            }
            
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "white"
                border.color: "#e0e0e0"
                border.width: 1
                radius: 6
                
                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10
                    
                    RowLayout {
                        Layout.fillWidth: true
                        
                        Text {
                            text: I18n.t("publishLog", appSettings.language)
                            font.pixelSize: 14
                            font.bold: true
                            color: "#333333"
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        Button {
                            text: I18n.t("clearLogBtn", appSettings.language)
                            Layout.preferredWidth: 80
                            Layout.preferredHeight: 28
                            
                            background: Rectangle {
                                color: parent.pressed ? "#f0f0f0" : (parent.hovered ? "#f5f5f5" : "white")
                                border.color: "#e0e0e0"
                                border.width: 1
                                radius: 4
                            }
                            
                            contentItem: Text {
                                text: parent.text
                                color: "#666666"
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            
                            onClicked: {
                                mqttPublisher.clearLog()
                            }
                        }
                    }
                    
                    ScrollView {
                        id: logScrollView
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        
                        TextArea {
                            id: logText
                            text: mqttPublisher.messageLog
                            readOnly: true
                            wrapMode: TextArea.NoWrap
                            textFormat: TextEdit.PlainText
                            font.pixelSize: 12
                            font.family: "Consolas, Monaco, monospace"
                            color: "#333333"
                            selectByMouse: true
                            width: logScrollView.width
                            
                            background: Rectangle {
                                color: "transparent"
                            }
                            
                            Text {
                                anchors.centerIn: parent
                                text: I18n.t("noPublishLog", appSettings.language)
                                font.pixelSize: 14
                                color: "#999999"
                                visible: mqttPublisher.messageLog.length === 0
                            }
                            
                            onTextChanged: {
                                if (length > 0) {
                                    cursorPosition = length
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
