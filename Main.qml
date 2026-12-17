// Honeycomb — 由异猫工作群（mutantcat.org）发行
// GitHub: https://github.com/Mutantcat-Working-Group
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "i18n/i18n.js" as I18n

ApplicationWindow {
    id: mainWindow
    width: 1150
    height: 700
    minimumWidth: 800
    minimumHeight: 600
    visible: true
    title: I18n.t("appTitle", appSettings.language)
    
    // 当前选中的导航索引
    property int currentNavIndex: 1
    
    // 窗口组件映射
    property var windowComponents: ({
        toolAbout: "qrc:/qt/qml/Honeycomb/windows/AboutWindow.qml",
        toolHelp: "qrc:/qt/qml/Honeycomb/windows/HelpWindow.qml",
        toolChangelog: "qrc:/qt/qml/Honeycomb/windows/ChangelogWindow.qml",
        toolFeedback: "qrc:/qt/qml/Honeycomb/windows/FeedbackWindow.qml",
        toolRandomNum: "qrc:/qt/qml/Honeycomb/windows/RandomNumberWindow.qml",
        toolRandomStr: "qrc:/qt/qml/Honeycomb/windows/RandomLetterWindow.qml",
        toolRandomMix: "qrc:/qt/qml/Honeycomb/windows/RandomMixedWindow.qml",
        toolBarcode: "qrc:/qt/qml/Honeycomb/windows/BarcodeWindow.qml",
        toolBatchBarcode: "qrc:/qt/qml/Honeycomb/windows/BatchBarcodeWindow.qml",
        toolQrcode: "qrc:/qt/qml/Honeycomb/windows/QRCodeWindow.qml",
        toolQRScanner: "qrc:/qt/qml/Honeycomb/windows/QRCodeScannerWindow.qml",
        toolFileBase64: "qrc:/qt/qml/Honeycomb/windows/FileBase64Window.qml",
        toolBase64ImagePreview: "qrc:/qt/qml/Honeycomb/windows/Base64ImagePreviewWindow.qml",
        toolImageCompress: "qrc:/qt/qml/Honeycomb/windows/ImageCompressWindow.qml",
        toolTimestamp: "qrc:/qt/qml/Honeycomb/windows/TimestampWindow.qml",
        toolColor: "qrc:/qt/qml/Honeycomb/windows/ColorConverterWindow.qml",
        toolUnicode: "qrc:/qt/qml/Honeycomb/windows/UnicodeWindow.qml",
        toolUtf8: "qrc:/qt/qml/Honeycomb/windows/UTF8Window.qml",
        toolAscii: "qrc:/qt/qml/Honeycomb/windows/AsciiTableWindow.qml",
        toolRadix: "qrc:/qt/qml/Honeycomb/windows/RadixWindow.qml",
        toolComplement: "qrc:/qt/qml/Honeycomb/windows/ComplementWindow.qml",
        toolTrimSpace: "qrc:/qt/qml/Honeycomb/windows/TrimSpaceWindow.qml",
        toolTrimNewline: "qrc:/qt/qml/Honeycomb/windows/TrimNewlineWindow.qml",
        toolTrimAll: "qrc:/qt/qml/Honeycomb/windows/TrimAllWindow.qml",
        toolTrimCJKSpace: "qrc:/qt/qml/Honeycomb/windows/TrimCJKSpaceWindow.qml",
        toolReplace: "qrc:/qt/qml/Honeycomb/windows/ReplaceWindow.qml",
        toolWordCount: "qrc:/qt/qml/Honeycomb/windows/WordCountWindow.qml",
        toolTextDiff: "qrc:/qt/qml/Honeycomb/windows/TextDiffWindow.qml",
        toolRegex: "qrc:/qt/qml/Honeycomb/windows/RegexWindow.qml",
        toolCase: "qrc:/qt/qml/Honeycomb/windows/CaseConvertWindow.qml",
        toolJsonFormat: "qrc:/qt/qml/Honeycomb/windows/JsonFormatWindow.qml",
        toolJsonYaml: "qrc:/qt/qml/Honeycomb/windows/JsonYamlWindow.qml",
        toolColorPicker: "qrc:/qt/qml/Honeycomb/windows/ColorPickerWindow.qml",
        toolColorSelect: "qrc:/qt/qml/Honeycomb/windows/ColorSelectorWindow.qml",
        toolHtmlColor: "qrc:/qt/qml/Honeycomb/windows/HtmlColorWindow.qml",
        toolBrTag: "qrc:/qt/qml/Honeycomb/windows/BrTagWindow.qml",
        toolUserAgent: "qrc:/qt/qml/Honeycomb/windows/UserAgentWindow.qml",
        toolEnvironmentPath: "qrc:/qt/qml/Honeycomb/windows/EnvironmentPathWindow.qml",
        toolDockerCheatsheet: "qrc:/qt/qml/Honeycomb/windows/DockerToolWindow.qml",
        toolDockerCompose: "qrc:/qt/qml/Honeycomb/windows/DockerToolWindow.qml",
        toolSqlFormat: "qrc:/qt/qml/Honeycomb/windows/SqlFormatWindow.qml",
        toolLddQuick: "qrc:/qt/qml/Honeycomb/windows/LddQuickWindow.qml",
        toolProcessManager: "qrc:/qt/qml/Honeycomb/windows/ProcessManagerWindow.qml",
        toolPortManager: "qrc:/qt/qml/Honeycomb/windows/PortManagerWindow.qml",
        toolGoCross: "qrc:/qt/qml/Honeycomb/windows/GoCrossWindow.qml",
        toolHtaccess: "qrc:/qt/qml/Honeycomb/windows/HtaccessNginxWindow.qml",
        toolManifest: "qrc:/qt/qml/Honeycomb/windows/ManifestWindow.qml",
        toolHarmonyPermission: "qrc:/qt/qml/Honeycomb/windows/HarmonyPermissionWindow.qml",
        toolPermissionMatrix: "qrc:/qt/qml/Honeycomb/windows/PermissionMatrixWindow.qml",
        toolCronParser: "qrc:/qt/qml/Honeycomb/windows/CronParserWindow.qml",
        toolHttpStatus: "qrc:/qt/qml/Honeycomb/windows/HttpStatusWindow.qml",
        toolContentType: "qrc:/qt/qml/Honeycomb/windows/ContentTypeWindow.qml",
        toolHtmlChar: "qrc:/qt/qml/Honeycomb/windows/HtmlCharWindow.qml",
        toolWinEncrypt: "qrc:/qt/qml/Honeycomb/windows/WinEncryptWindow.qml",
        toolMd5: "qrc:/qt/qml/Honeycomb/windows/MD5Window.qml",
        toolFileChecksum: "qrc:/qt/qml/Honeycomb/windows/FileChecksumWindow.qml",
        toolFileMd5: "qrc:/qt/qml/Honeycomb/windows/FileMD5Window.qml",
        toolFileSha1: "qrc:/qt/qml/Honeycomb/windows/FileSHA1Window.qml",
        toolFileSha256: "qrc:/qt/qml/Honeycomb/windows/FileSHA256Window.qml",
        toolFileInfo: "qrc:/qt/qml/Honeycomb/windows/FileInfoWindow.qml",
        toolSha1: "qrc:/qt/qml/Honeycomb/windows/SHA1Window.qml",
        toolSha256: "qrc:/qt/qml/Honeycomb/windows/SHA256Window.qml",
        toolPwdStrength: "qrc:/qt/qml/Honeycomb/windows/PasswordStrengthWindow.qml",
        toolRandomMac: "qrc:/qt/qml/Honeycomb/windows/RandomMacWindow.qml",
        toolRandomIpv4: "qrc:/qt/qml/Honeycomb/windows/RandomIpv4Window.qml",
        toolRandomIpv6: "qrc:/qt/qml/Honeycomb/windows/RandomIpv6Window.qml",
        toolUuid: "qrc:/qt/qml/Honeycomb/windows/UuidWindow.qml",
        toolWebSocketTest: "qrc:/qt/qml/Honeycomb/windows/WebSocketTestWindow.qml",
        toolRestfulTest: "qrc:/qt/qml/Honeycomb/windows/RestfulTestWindow.qml",
        toolMqttSub: "qrc:/qt/qml/Honeycomb/windows/MQTTListenerWindow.qml",
        toolMqttPub: "qrc:/qt/qml/Honeycomb/windows/MQTTPublisherWindow.qml",
        toolDNSLookup: "qrc:/qt/qml/Honeycomb/windows/DNSLookupWindow.qml",
        toolSubnet: "qrc:/qt/qml/Honeycomb/windows/SubnetCalculatorWindow.qml",
        toolRtsp: "qrc:/qt/qml/Honeycomb/windows/RTSPViewerWindow.qml",
        toolFolderMapping: "qrc:/qt/qml/Honeycomb/windows/FolderMappingWindow.qml",
        toolFakeApi: "qrc:/qt/qml/Honeycomb/windows/FakeApiWindow.qml",
        toolRegister: "qrc:/qt/qml/Honeycomb/windows/RegisterRangeWindow.qml",
        toolResistor: "qrc:/qt/qml/Honeycomb/windows/ResistorCalculatorWindow.qml",
        toolSerialPort: "qrc:/qt/qml/Honeycomb/windows/SerialPortWindow.qml",
        toolRiscv: "qrc:/qt/qml/Honeycomb/windows/RISCVInstructionWindow.qml",
        toolRegisterRef: "qrc:/qt/qml/Honeycomb/windows/RegisterRefWindow.qml",
        toolAsm: "qrc:/qt/qml/Honeycomb/windows/AsmRefWindow.qml",
        toolContextFloat: "qrc:/qt/qml/Honeycomb/windows/ContextFloatWindow.qml",
        toolMLHandbook: "qrc:/qt/qml/Honeycomb/windows/MLHandbookWindow.qml",
        toolAIPrompt: "qrc:/qt/qml/Honeycomb/windows/AIPromptWindow.qml",
        toolNNTable: "qrc:/qt/qml/Honeycomb/windows/NNTableWindow.qml",
        toolKerasLayer: "qrc:/qt/qml/Honeycomb/windows/KerasLayerWindow.qml",
        toolSMCrypto: "qrc:/qt/qml/Honeycomb/windows/SMCryptoWindow.qml",
        toolAESCrypto: "qrc:/qt/qml/Honeycomb/windows/AESCryptoWindow.qml",
        toolOpenAITest: "qrc:/qt/qml/Honeycomb/windows/OpenAITestWindow.qml",
        toolSettings: "qrc:/qt/qml/Honeycomb/windows/SettingsWindow.qml",
        toolAgentPrompt: "qrc:/qt/qml/Honeycomb/windows/AgentPromptWindow.qml",
        toolAiTextReducer: "qrc:/qt/qml/Honeycomb/windows/AiTextReducerWindow.qml",
        toolWebInspector: "qrc:/qt/qml/Honeycomb/windows/WebInspectorWindow.qml",
        toolWindowInspector: "qrc:/qt/qml/Honeycomb/windows/WindowElementInspectorWindow.qml",
        toolSpritePlayer: "qrc:/qt/qml/Honeycomb/windows/SpritePlayerWindow.qml",
        toolGameMask: "qrc:/qt/qml/Honeycomb/windows/GameMaskWindow.qml"
    })
    
    // 存储已打开的窗口引用，防止被垃圾回收
    property var openedWindows: []
    
    // 打开工具窗口的函数
    function openToolWindow(toolKey) {
        var componentPath = windowComponents[toolKey]
        if (componentPath) {
            var component = Qt.createComponent(componentPath)
            if (component.status === Component.Ready) {
                // 使用 null 作为父级，让窗口在任务栏显示为独立窗口
                var window = component.createObject(null)
                if (window) {
                    // 保存引用防止被垃圾回收
                    openedWindows.push(window)
                    // 窗口关闭时从列表移除并销毁
                    window.closing.connect(function() {
                        var idx = openedWindows.indexOf(window)
                        if (idx !== -1) {
                            openedWindows.splice(idx, 1)
                        }
                        window.destroy()
                    })
                    window.show()
                }
            } else if (component.status === Component.Error) {
                console.log("Error creating window:", component.errorString())
            }
        } else {
            console.log("No window component for:", toolKey)
        }
    }
    
    // 启动时把 QSettings 里的语言恢复到 i18n.js。
    // 带 appSettings.language 实参的绑定会自己跟着语言变化重算，这里
    // 只需要照顾那些不参与绑定的命令式代码（状态栏、错误提示等），
    // 它们读的是 i18n.js 里的 currentLang。
    Component.onCompleted: {
        I18n.setLanguage(appSettings.language)
    }

    // 导航项数据 - 每条文案都带 appSettings.language 实参，
    // 所以这些函数会在语言切换时连同绑定一起重新求值。
    function getNavItems() {
        return [
            {text: I18n.t("navToolInfo", appSettings.language), desc: I18n.t("navToolInfoDesc", appSettings.language), icon: ""},
            {text: I18n.t("navEncode", appSettings.language), desc: I18n.t("navEncodeDesc", appSettings.language), icon: ""},
            {text: I18n.t("navString", appSettings.language), desc: I18n.t("navStringDesc", appSettings.language), icon: ""},
            {text: I18n.t("navDev", appSettings.language), desc: I18n.t("navDevDesc", appSettings.language), icon: ""},
            {text: I18n.t("navEncrypt", appSettings.language), desc: I18n.t("navEncryptDesc", appSettings.language), icon: ""},
            {text: I18n.t("navRandom", appSettings.language), desc: I18n.t("navRandomDesc", appSettings.language), icon: ""},
            {text: I18n.t("navNetwork", appSettings.language), desc: I18n.t("navNetworkDesc", appSettings.language), icon: ""},
            {text: I18n.t("navHardware", appSettings.language), desc: I18n.t("navHardwareDesc", appSettings.language), icon: ""},
            {text: I18n.t("navGame", appSettings.language), desc: I18n.t("navGameDesc", appSettings.language), icon: ""},
            {text: I18n.t("navAI", appSettings.language), desc: I18n.t("navAIDesc", appSettings.language), icon: ""}
        ]
    }
    
    property var navItems: getNavItems()
    
    // 各分类的工具数据
    function getToolsData() {
        return {
        0: [ // 工具说明
            {title: I18n.t("toolAbout", appSettings.language), subtitle: I18n.t("toolAboutDesc", appSettings.language), key: "toolAbout"},
            {title: I18n.t("toolHelp", appSettings.language), subtitle: I18n.t("toolHelpDesc", appSettings.language), key: "toolHelp"},
            {title: I18n.t("toolChangelog", appSettings.language), subtitle: I18n.t("toolChangelogDesc", appSettings.language), key: "toolChangelog"},
            {title: I18n.t("toolFeedback", appSettings.language), subtitle: I18n.t("toolFeedbackDesc", appSettings.language), key: "toolFeedback"},
            {title: I18n.t("toolSettings", appSettings.language), subtitle: I18n.t("toolSettingsDesc", appSettings.language), key: "toolSettings"}
        ],
        1: [ // 编码工具
            {title: I18n.t("toolBarcode", appSettings.language), subtitle: I18n.t("toolBarcodeDesc", appSettings.language), key: "toolBarcode"},
            {title: I18n.t("toolBatchBarcode", appSettings.language), subtitle: I18n.t("toolBatchBarcodeDesc", appSettings.language), key: "toolBatchBarcode"},
            {title: I18n.t("toolQrcode", appSettings.language), subtitle: I18n.t("toolQrcodeDesc", appSettings.language), key: "toolQrcode"},
            {title: I18n.t("toolQRScanner", appSettings.language), subtitle: I18n.t("toolQRScannerDesc", appSettings.language), key: "toolQRScanner"},
            {title: I18n.t("toolFileBase64", appSettings.language), subtitle: I18n.t("toolFileBase64Desc", appSettings.language), key: "toolFileBase64"},
            {title: I18n.t("toolBase64ImagePreview", appSettings.language), subtitle: I18n.t("toolBase64ImagePreviewDesc", appSettings.language), key: "toolBase64ImagePreview"},
            {title: I18n.t("toolImageCompress", appSettings.language), subtitle: I18n.t("toolImageCompressDesc", appSettings.language), key: "toolImageCompress"},
            {title: I18n.t("toolTimestamp", appSettings.language), subtitle: I18n.t("toolTimestampDesc", appSettings.language), key: "toolTimestamp"},
            {title: I18n.t("toolColor", appSettings.language), subtitle: I18n.t("toolColorDesc", appSettings.language), key: "toolColor"},
            {title: I18n.t("toolUnicode", appSettings.language), subtitle: I18n.t("toolUnicodeDesc", appSettings.language), key: "toolUnicode"},
            {title: I18n.t("toolUtf8", appSettings.language), subtitle: I18n.t("toolUtf8Desc", appSettings.language), key: "toolUtf8"},
            {title: I18n.t("toolAscii", appSettings.language), subtitle: I18n.t("toolAsciiDesc", appSettings.language), key: "toolAscii"},
            {title: I18n.t("toolRadix", appSettings.language), subtitle: I18n.t("toolRadixDesc", appSettings.language), key: "toolRadix"},
            {title: I18n.t("toolComplement", appSettings.language), subtitle: I18n.t("toolComplementDesc", appSettings.language), key: "toolComplement"}
        ],
        2: [ // 字符工具
            {title: I18n.t("toolTrimSpace", appSettings.language), subtitle: I18n.t("toolTrimSpaceDesc", appSettings.language), key: "toolTrimSpace"},
            {title: I18n.t("toolTrimNewline", appSettings.language), subtitle: I18n.t("toolTrimNewlineDesc", appSettings.language), key: "toolTrimNewline"},
            {title: I18n.t("toolTrimAll", appSettings.language), subtitle: I18n.t("toolTrimAllDesc", appSettings.language), key: "toolTrimAll"},
            {title: I18n.t("toolTrimCJKSpace", appSettings.language), subtitle: I18n.t("toolTrimCJKSpaceDesc", appSettings.language), key: "toolTrimCJKSpace"},
            {title: I18n.t("toolReplace", appSettings.language), subtitle: I18n.t("toolReplaceDesc", appSettings.language), key: "toolReplace"},
            {title: I18n.t("toolWordCount", appSettings.language), subtitle: I18n.t("toolWordCountDesc", appSettings.language), key: "toolWordCount"},
            {title: I18n.t("toolTextDiff", appSettings.language), subtitle: I18n.t("toolTextDiffDesc", appSettings.language), key: "toolTextDiff"},
            {title: I18n.t("toolRegex", appSettings.language), subtitle: I18n.t("toolRegexDesc", appSettings.language), key: "toolRegex"},
            {title: I18n.t("toolCase", appSettings.language), subtitle: I18n.t("toolCaseDesc", appSettings.language), key: "toolCase"}
        ],
        3: [ // 开发工具
            {title: I18n.t("toolJsonFormat", appSettings.language), subtitle: I18n.t("toolJsonFormatDesc", appSettings.language), key: "toolJsonFormat"},
            {title: I18n.t("toolJsonYaml", appSettings.language), subtitle: I18n.t("toolJsonYamlDesc", appSettings.language), key: "toolJsonYaml"},
            {title: I18n.t("toolColorPicker", appSettings.language), subtitle: I18n.t("toolColorPickerDesc", appSettings.language), key: "toolColorPicker"},
            {title: I18n.t("toolColorSelect", appSettings.language), subtitle: I18n.t("toolColorSelectDesc", appSettings.language), key: "toolColorSelect"},
            {title: I18n.t("toolHtmlColor", appSettings.language), subtitle: I18n.t("toolHtmlColorDesc", appSettings.language), key: "toolHtmlColor"},
            {title: I18n.t("toolBrTag", appSettings.language), subtitle: I18n.t("toolBrTagDesc", appSettings.language), key: "toolBrTag"},
            {title: I18n.t("toolUserAgent", appSettings.language), subtitle: I18n.t("toolUserAgentDesc", appSettings.language), key: "toolUserAgent"},
            {title: I18n.t("toolEnvironmentPath", appSettings.language), subtitle: I18n.t("toolEnvironmentPathDesc", appSettings.language), key: "toolEnvironmentPath"},
            {title: I18n.t("toolDockerCheatsheet", appSettings.language), subtitle: I18n.t("toolDockerCheatsheetDesc", appSettings.language), key: "toolDockerCheatsheet"},
            {title: I18n.t("toolDockerCompose", appSettings.language), subtitle: I18n.t("toolDockerComposeDesc", appSettings.language), key: "toolDockerCompose"},
            {title: I18n.t("toolSqlFormat", appSettings.language), subtitle: I18n.t("toolSqlFormatDesc", appSettings.language), key: "toolSqlFormat"},
            {title: I18n.t("toolLddQuick", appSettings.language), subtitle: I18n.t("toolLddQuickDesc", appSettings.language), key: "toolLddQuick"},
            {title: I18n.t("toolProcessManager", appSettings.language), subtitle: I18n.t("toolProcessManagerDesc", appSettings.language), key: "toolProcessManager"},
            {title: I18n.t("toolPortManager", appSettings.language), subtitle: I18n.t("toolPortManagerDesc", appSettings.language), key: "toolPortManager"},
            {title: I18n.t("toolGoCross", appSettings.language), subtitle: I18n.t("toolGoCrossDesc", appSettings.language), key: "toolGoCross"},
            {title: I18n.t("toolHtaccess", appSettings.language), subtitle: I18n.t("toolHtaccessDesc", appSettings.language), key: "toolHtaccess"},
            {title: I18n.t("toolManifest", appSettings.language), subtitle: I18n.t("toolManifestDesc", appSettings.language), key: "toolManifest"},
            {title: I18n.t("toolHarmonyPermission", appSettings.language), subtitle: I18n.t("toolHarmonyPermissionDesc", appSettings.language), key: "toolHarmonyPermission"},
            {title: I18n.t("toolPermissionMatrix", appSettings.language), subtitle: I18n.t("toolPermissionMatrixDesc", appSettings.language), key: "toolPermissionMatrix"},
            {title: I18n.t("toolCronParser", appSettings.language), subtitle: I18n.t("toolCronParserDesc", appSettings.language), key: "toolCronParser"},
            {title: I18n.t("toolHttpStatus", appSettings.language), subtitle: I18n.t("toolHttpStatusDesc", appSettings.language), key: "toolHttpStatus"},
            {title: I18n.t("toolContentType", appSettings.language), subtitle: I18n.t("toolContentTypeDesc", appSettings.language), key: "toolContentType"},
            {title: I18n.t("toolHtmlChar", appSettings.language), subtitle: I18n.t("toolHtmlCharDesc", appSettings.language), key: "toolHtmlChar"}
        ],
        4: [ // 加密工具
            {title: I18n.t("toolWinEncrypt", appSettings.language), subtitle: I18n.t("toolWinEncryptDesc", appSettings.language), key: "toolWinEncrypt"},
            {title: I18n.t("toolMd5", appSettings.language), subtitle: I18n.t("toolMd5Desc", appSettings.language), key: "toolMd5"},
            {title: I18n.t("toolFileChecksum", appSettings.language), subtitle: I18n.t("toolFileChecksumDesc", appSettings.language), key: "toolFileChecksum"},
            {title: I18n.t("toolFileMd5", appSettings.language), subtitle: I18n.t("toolFileMd5Desc", appSettings.language), key: "toolFileMd5"},
            {title: I18n.t("toolFileSha1", appSettings.language), subtitle: I18n.t("toolFileSha1Desc", appSettings.language), key: "toolFileSha1"},
            {title: I18n.t("toolFileSha256", appSettings.language), subtitle: I18n.t("toolFileSha256Desc", appSettings.language), key: "toolFileSha256"},
            {title: I18n.t("toolFileInfo", appSettings.language), subtitle: I18n.t("toolFileInfoDesc", appSettings.language), key: "toolFileInfo"},
            {title: I18n.t("toolSha1", appSettings.language), subtitle: I18n.t("toolSha1Desc", appSettings.language), key: "toolSha1"},
            {title: I18n.t("toolSha256", appSettings.language), subtitle: I18n.t("toolSha256Desc", appSettings.language), key: "toolSha256"},
            {title: I18n.t("toolPwdStrength", appSettings.language), subtitle: I18n.t("toolPwdStrengthDesc", appSettings.language), key: "toolPwdStrength"},
            {title: I18n.t("toolSMCrypto", appSettings.language), subtitle: I18n.t("toolSMCryptoDesc", appSettings.language), key: "toolSMCrypto"},
            {title: I18n.t("toolAESCrypto", appSettings.language), subtitle: I18n.t("toolAESCryptoDesc", appSettings.language), key: "toolAESCrypto"}
        ],
        5: [ // 随机工具
            {title: I18n.t("toolRandomNum", appSettings.language), subtitle: I18n.t("toolRandomNumDesc", appSettings.language), key: "toolRandomNum"},
            {title: I18n.t("toolRandomStr", appSettings.language), subtitle: I18n.t("toolRandomStrDesc", appSettings.language), key: "toolRandomStr"},
            {title: I18n.t("toolRandomMix", appSettings.language), subtitle: I18n.t("toolRandomMixDesc", appSettings.language), key: "toolRandomMix"},
            {title: I18n.t("toolRandomMac", appSettings.language), subtitle: I18n.t("toolRandomMacDesc", appSettings.language), key: "toolRandomMac"},
            {title: I18n.t("toolRandomIpv4", appSettings.language), subtitle: I18n.t("toolRandomIpv4Desc", appSettings.language), key: "toolRandomIpv4"},
            {title: I18n.t("toolRandomIpv6", appSettings.language), subtitle: I18n.t("toolRandomIpv6Desc", appSettings.language), key: "toolRandomIpv6"},
            {title: I18n.t("toolUuid", appSettings.language), subtitle: I18n.t("toolUuidDesc", appSettings.language), key: "toolUuid"}
        ],
        6: [ // 网络工具
            {title: I18n.t("toolWebSocketTest", appSettings.language), subtitle: I18n.t("toolWebSocketTestDesc", appSettings.language), key: "toolWebSocketTest"},
            {title: I18n.t("toolRestfulTest", appSettings.language), subtitle: I18n.t("toolRestfulTestDesc", appSettings.language), key: "toolRestfulTest"},
            {title: I18n.t("toolMqttSub", appSettings.language), subtitle: I18n.t("toolMqttSubDesc", appSettings.language), key: "toolMqttSub"},
            {title: I18n.t("toolMqttPub", appSettings.language), subtitle: I18n.t("toolMqttPubDesc", appSettings.language), key: "toolMqttPub"},
            {title: I18n.t("toolDNSLookup", appSettings.language), subtitle: I18n.t("toolDNSLookupDesc", appSettings.language), key: "toolDNSLookup"},
            {title: I18n.t("toolSubnet", appSettings.language), subtitle: I18n.t("toolSubnetDesc", appSettings.language), key: "toolSubnet"},
            {title: I18n.t("toolRtsp", appSettings.language), subtitle: I18n.t("toolRtspDesc", appSettings.language), key: "toolRtsp"},
            {title: I18n.t("toolFolderMapping", appSettings.language), subtitle: I18n.t("toolFolderMappingDesc", appSettings.language), key: "toolFolderMapping"},
            {title: I18n.t("toolFakeApi", appSettings.language), subtitle: I18n.t("toolFakeApiDesc", appSettings.language), key: "toolFakeApi"}
        ],
        7: [ // 硬件工具
            {title: I18n.t("toolRegister", appSettings.language), subtitle: I18n.t("toolRegisterDesc", appSettings.language), key: "toolRegister"},
            {title: I18n.t("toolResistor", appSettings.language), subtitle: I18n.t("toolResistorDesc", appSettings.language), key: "toolResistor"},
            {title: I18n.t("toolSerialPort", appSettings.language), subtitle: I18n.t("toolSerialPortDesc", appSettings.language), key: "toolSerialPort"},
            {title: I18n.t("toolRiscv", appSettings.language), subtitle: I18n.t("toolRiscvDesc", appSettings.language), key: "toolRiscv"},
            {title: I18n.t("toolRegisterRef", appSettings.language), subtitle: I18n.t("toolRegisterRefDesc", appSettings.language), key: "toolRegisterRef"},
            {title: I18n.t("toolAsm", appSettings.language), subtitle: I18n.t("toolAsmDesc", appSettings.language), key: "toolAsm"}
        ],
        8: [ // 游戏开发
            {title: I18n.t("toolSpritePlayer", appSettings.language), subtitle: I18n.t("toolSpritePlayerDesc", appSettings.language), key: "toolSpritePlayer"},
            {title: I18n.t("toolGameMask", appSettings.language), subtitle: I18n.t("toolGameMaskDesc", appSettings.language), key: "toolGameMask"}
        ],
        9: [ // AI工具
            {title: I18n.t("toolAIPrompt", appSettings.language), subtitle: I18n.t("toolAIPromptDesc", appSettings.language), key: "toolAIPrompt"},
            {title: I18n.t("toolAgentPrompt", appSettings.language), subtitle: I18n.t("toolAgentPromptDesc", appSettings.language), key: "toolAgentPrompt"},
            {title: I18n.t("toolWebInspector", appSettings.language), subtitle: I18n.t("toolWebInspectorDesc", appSettings.language), key: "toolWebInspector"},
            {title: I18n.t("toolWindowInspector", appSettings.language), subtitle: I18n.t("toolWindowInspectorDesc", appSettings.language), key: "toolWindowInspector"},
            {title: I18n.t("toolAiTextReducer", appSettings.language), subtitle: I18n.t("toolAiTextReducerDesc", appSettings.language), key: "toolAiTextReducer"},
            {title: I18n.t("toolContextFloat", appSettings.language), subtitle: I18n.t("toolContextFloatDesc", appSettings.language), key: "toolContextFloat"},
            {title: I18n.t("toolOpenAITest", appSettings.language), subtitle: I18n.t("toolOpenAITestDesc", appSettings.language), key: "toolOpenAITest"},
            {title: I18n.t("toolNNTable", appSettings.language), subtitle: I18n.t("toolNNTableDesc", appSettings.language), key: "toolNNTable"},
            {title: I18n.t("toolKerasLayer", appSettings.language), subtitle: I18n.t("toolKerasLayerDesc", appSettings.language), key: "toolKerasLayer"},
            {title: I18n.t("toolMLHandbook", appSettings.language), subtitle: I18n.t("toolMLHandbookDesc", appSettings.language), key: "toolMLHandbook"}
        ]
        }
    }
    
    property var toolsData: getToolsData()
    
    // 计算卡片列数
    property int cardMinWidth: 220
    property int cardSpacing: 20
    property int contentMargin: 30
    property int sidebarWidth: 120
    property int availableWidth: mainWindow.width - sidebarWidth - contentMargin * 2
    property int cardColumns: Math.max(1, Math.floor((availableWidth + cardSpacing) / (cardMinWidth + cardSpacing)))
    property real cardWidth: (availableWidth - (cardColumns - 1) * cardSpacing) / cardColumns
    
    // 主容器
    RowLayout {
        anchors.fill: parent
        spacing: 0
        
        // 左侧导航栏
        Rectangle {
            Layout.preferredWidth: sidebarWidth
            Layout.fillHeight: true
            color: "#f5f5f5"
            
            Column {
                anchors.fill: parent
                anchors.margins: 0
                spacing: 0
                
                // 导航项
                Repeater {
                    model: navItems
                    
                    Rectangle {
                        width: sidebarWidth
                        height: 50
                        color: currentNavIndex === index ? "#1976d2" : "transparent"
                        
                        // 左侧选中指示条
                        Rectangle {
                            width: 3
                            height: parent.height
                            color: "#1976d2"
                            visible: currentNavIndex === index
                        }
                        
                        Text {
                            anchors.centerIn: parent
                            text: modelData.text
                            font.pixelSize: 14
                            color: currentNavIndex === index ? "white" : "#333"
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                currentNavIndex = index
                            }
                        }
                    }
                }
            }
        }
        
        // 右侧内容区域
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "white"
            
            ColumnLayout {
                anchors.fill: parent
                spacing: 0
                
                // 顶部标题栏
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 60
                    color: "white"
                    
                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 30
                        anchors.rightMargin: 30
                        spacing: 20
                        
                        Text {
                            text: navItems[currentNavIndex].text
                            font.pixelSize: 20
                            font.bold: true
                        }
                        
                        Text {
                            text: navItems[currentNavIndex].desc
                            font.pixelSize: 14
                            color: "#666"
                        }
                        
                        Item {
                            Layout.fillWidth: true
                        }
                    }
                }
                
                // 工具卡片网格
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: availableWidth
                    
                    Flickable {
                        anchors.fill: parent
                        contentWidth: parent.width
                        contentHeight: cardGrid.height + contentMargin * 2
                        boundsBehavior: Flickable.StopAtBounds
                        
                        GridLayout {
                            id: cardGrid
                            x: contentMargin
                            y: contentMargin
                            width: availableWidth
                            columns: cardColumns
                            columnSpacing: cardSpacing
                            rowSpacing: cardSpacing
                            
                            // 工具卡片
                            Repeater {
                                model: toolsData[currentNavIndex] || []
                                
                                Rectangle {
                                    Layout.preferredWidth: cardWidth
                                    Layout.preferredHeight: 120
                                    Layout.fillWidth: true
                                    color: "white"
                                    border.color: hovered ? "#1976d2" : "#e0e0e0"
                                    border.width: hovered ? 2 : 1
                                    radius: 8
                                    
                                    property bool hovered: false
                                    
                                    Column {
                                        anchors.centerIn: parent
                                        spacing: 10
                                        
                                        Text {
                                            text: modelData.title
                                            font.pixelSize: 16
                                            font.bold: true
                                            color: "#333"
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }
                                        
                                        Text {
                                            text: modelData.subtitle
                                            font.pixelSize: 13
                                            color: "#1976d2"
                                            anchors.horizontalCenter: parent.horizontalCenter
                                        }
                                    }
                                    
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        hoverEnabled: true
                                        
                                        onEntered: parent.hovered = true
                                        onExited: parent.hovered = false
                                        
                                        onClicked: {
                                            openToolWindow(modelData.key)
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
