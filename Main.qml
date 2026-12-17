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
    title: I18n.t("appTitle")
    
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
                    // 如果是设置窗口，连接语言切换信号
                    if (window.languageChanged) {
                        window.languageChanged.connect(function(lang) {
                            mainWindow.refreshUI()
                        })
                    }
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
    // i18n.js 带 .pragma library，是引擎级共享单例，所以这里推一次
    // 所有 QML 文件都能读到；不推的话重启后仍是默认中文。
    Component.onCompleted: {
        I18n.setLanguage(appSettings.language)
        refreshUI()
    }

    // 刷新界面语言的计数器
    property int refreshCounter: 0
    
    // 刷新界面语言
    function refreshUI() {
        refreshCounter++
        // 强制重新计算所有依赖 I18n 的绑定
        mainWindow.title = I18n.t("appTitle")
    }
    
    // 导航项数据 - 使用函数使其响应刷新
    function getNavItems() {
        // 引用 refreshCounter 使得刷新时重新计算
        var _ = refreshCounter
        return [
            {text: I18n.t("navToolInfo"), desc: I18n.t("navToolInfoDesc"), icon: ""},
            {text: I18n.t("navEncode"), desc: I18n.t("navEncodeDesc"), icon: ""},
            {text: I18n.t("navString"), desc: I18n.t("navStringDesc"), icon: ""},
            {text: I18n.t("navDev"), desc: I18n.t("navDevDesc"), icon: ""},
            {text: I18n.t("navEncrypt"), desc: I18n.t("navEncryptDesc"), icon: ""},
            {text: I18n.t("navRandom"), desc: I18n.t("navRandomDesc"), icon: ""},
            {text: I18n.t("navNetwork"), desc: I18n.t("navNetworkDesc"), icon: ""},
            {text: I18n.t("navHardware"), desc: I18n.t("navHardwareDesc"), icon: ""},
            {text: I18n.t("navGame"), desc: I18n.t("navGameDesc"), icon: ""},
            {text: I18n.t("navAI"), desc: I18n.t("navAIDesc"), icon: ""}
        ]
    }
    
    property var navItems: getNavItems()
    
    onRefreshCounterChanged: {
        navItems = getNavItems()
        toolsData = getToolsData()
    }
    
    // 各分类的工具数据 - 使用函数使其响应刷新
    function getToolsData() {
        var _ = refreshCounter
        return {
        0: [ // 工具说明
            {title: I18n.t("toolAbout"), subtitle: I18n.t("toolAboutDesc"), key: "toolAbout"},
            {title: I18n.t("toolHelp"), subtitle: I18n.t("toolHelpDesc"), key: "toolHelp"},
            {title: I18n.t("toolChangelog"), subtitle: I18n.t("toolChangelogDesc"), key: "toolChangelog"},
            {title: I18n.t("toolFeedback"), subtitle: I18n.t("toolFeedbackDesc"), key: "toolFeedback"},
            {title: I18n.t("toolSettings"), subtitle: I18n.t("toolSettingsDesc"), key: "toolSettings"}
        ],
        1: [ // 编码工具
            {title: I18n.t("toolBarcode"), subtitle: I18n.t("toolBarcodeDesc"), key: "toolBarcode"},
            {title: I18n.t("toolBatchBarcode"), subtitle: I18n.t("toolBatchBarcodeDesc"), key: "toolBatchBarcode"},
            {title: I18n.t("toolQrcode"), subtitle: I18n.t("toolQrcodeDesc"), key: "toolQrcode"},
            {title: I18n.t("toolQRScanner"), subtitle: I18n.t("toolQRScannerDesc"), key: "toolQRScanner"},
            {title: I18n.t("toolFileBase64"), subtitle: I18n.t("toolFileBase64Desc"), key: "toolFileBase64"},
            {title: I18n.t("toolBase64ImagePreview"), subtitle: I18n.t("toolBase64ImagePreviewDesc"), key: "toolBase64ImagePreview"},
            {title: I18n.t("toolImageCompress"), subtitle: I18n.t("toolImageCompressDesc"), key: "toolImageCompress"},
            {title: I18n.t("toolTimestamp"), subtitle: I18n.t("toolTimestampDesc"), key: "toolTimestamp"},
            {title: I18n.t("toolColor"), subtitle: I18n.t("toolColorDesc"), key: "toolColor"},
            {title: I18n.t("toolUnicode"), subtitle: I18n.t("toolUnicodeDesc"), key: "toolUnicode"},
            {title: I18n.t("toolUtf8"), subtitle: I18n.t("toolUtf8Desc"), key: "toolUtf8"},
            {title: I18n.t("toolAscii"), subtitle: I18n.t("toolAsciiDesc"), key: "toolAscii"},
            {title: I18n.t("toolRadix"), subtitle: I18n.t("toolRadixDesc"), key: "toolRadix"},
            {title: I18n.t("toolComplement"), subtitle: I18n.t("toolComplementDesc"), key: "toolComplement"}
        ],
        2: [ // 字符工具
            {title: I18n.t("toolTrimSpace"), subtitle: I18n.t("toolTrimSpaceDesc"), key: "toolTrimSpace"},
            {title: I18n.t("toolTrimNewline"), subtitle: I18n.t("toolTrimNewlineDesc"), key: "toolTrimNewline"},
            {title: I18n.t("toolTrimAll"), subtitle: I18n.t("toolTrimAllDesc"), key: "toolTrimAll"},
            {title: I18n.t("toolTrimCJKSpace"), subtitle: I18n.t("toolTrimCJKSpaceDesc"), key: "toolTrimCJKSpace"},
            {title: I18n.t("toolReplace"), subtitle: I18n.t("toolReplaceDesc"), key: "toolReplace"},
            {title: I18n.t("toolWordCount"), subtitle: I18n.t("toolWordCountDesc"), key: "toolWordCount"},
            {title: I18n.t("toolTextDiff"), subtitle: I18n.t("toolTextDiffDesc"), key: "toolTextDiff"},
            {title: I18n.t("toolRegex"), subtitle: I18n.t("toolRegexDesc"), key: "toolRegex"},
            {title: I18n.t("toolCase"), subtitle: I18n.t("toolCaseDesc"), key: "toolCase"}
        ],
        3: [ // 开发工具
            {title: I18n.t("toolJsonFormat"), subtitle: I18n.t("toolJsonFormatDesc"), key: "toolJsonFormat"},
            {title: I18n.t("toolJsonYaml"), subtitle: I18n.t("toolJsonYamlDesc"), key: "toolJsonYaml"},
            {title: I18n.t("toolColorPicker"), subtitle: I18n.t("toolColorPickerDesc"), key: "toolColorPicker"},
            {title: I18n.t("toolColorSelect"), subtitle: I18n.t("toolColorSelectDesc"), key: "toolColorSelect"},
            {title: I18n.t("toolHtmlColor"), subtitle: I18n.t("toolHtmlColorDesc"), key: "toolHtmlColor"},
            {title: I18n.t("toolBrTag"), subtitle: I18n.t("toolBrTagDesc"), key: "toolBrTag"},
            {title: I18n.t("toolUserAgent"), subtitle: I18n.t("toolUserAgentDesc"), key: "toolUserAgent"},
            {title: I18n.t("toolEnvironmentPath"), subtitle: I18n.t("toolEnvironmentPathDesc"), key: "toolEnvironmentPath"},
            {title: I18n.t("toolDockerCheatsheet"), subtitle: I18n.t("toolDockerCheatsheetDesc"), key: "toolDockerCheatsheet"},
            {title: I18n.t("toolDockerCompose"), subtitle: I18n.t("toolDockerComposeDesc"), key: "toolDockerCompose"},
            {title: I18n.t("toolSqlFormat"), subtitle: I18n.t("toolSqlFormatDesc"), key: "toolSqlFormat"},
            {title: I18n.t("toolLddQuick"), subtitle: I18n.t("toolLddQuickDesc"), key: "toolLddQuick"},
            {title: I18n.t("toolProcessManager"), subtitle: I18n.t("toolProcessManagerDesc"), key: "toolProcessManager"},
            {title: I18n.t("toolPortManager"), subtitle: I18n.t("toolPortManagerDesc"), key: "toolPortManager"},
            {title: I18n.t("toolGoCross"), subtitle: I18n.t("toolGoCrossDesc"), key: "toolGoCross"},
            {title: I18n.t("toolHtaccess"), subtitle: I18n.t("toolHtaccessDesc"), key: "toolHtaccess"},
            {title: I18n.t("toolManifest"), subtitle: I18n.t("toolManifestDesc"), key: "toolManifest"},
            {title: I18n.t("toolHarmonyPermission"), subtitle: I18n.t("toolHarmonyPermissionDesc"), key: "toolHarmonyPermission"},
            {title: I18n.t("toolPermissionMatrix"), subtitle: I18n.t("toolPermissionMatrixDesc"), key: "toolPermissionMatrix"},
            {title: I18n.t("toolCronParser"), subtitle: I18n.t("toolCronParserDesc"), key: "toolCronParser"},
            {title: I18n.t("toolHttpStatus"), subtitle: I18n.t("toolHttpStatusDesc"), key: "toolHttpStatus"},
            {title: I18n.t("toolContentType"), subtitle: I18n.t("toolContentTypeDesc"), key: "toolContentType"},
            {title: I18n.t("toolHtmlChar"), subtitle: I18n.t("toolHtmlCharDesc"), key: "toolHtmlChar"}
        ],
        4: [ // 加密工具
            {title: I18n.t("toolWinEncrypt"), subtitle: I18n.t("toolWinEncryptDesc"), key: "toolWinEncrypt"},
            {title: I18n.t("toolMd5"), subtitle: I18n.t("toolMd5Desc"), key: "toolMd5"},
            {title: I18n.t("toolFileChecksum"), subtitle: I18n.t("toolFileChecksumDesc"), key: "toolFileChecksum"},
            {title: I18n.t("toolFileMd5"), subtitle: I18n.t("toolFileMd5Desc"), key: "toolFileMd5"},
            {title: I18n.t("toolFileSha1"), subtitle: I18n.t("toolFileSha1Desc"), key: "toolFileSha1"},
            {title: I18n.t("toolFileSha256"), subtitle: I18n.t("toolFileSha256Desc"), key: "toolFileSha256"},
            {title: I18n.t("toolFileInfo"), subtitle: I18n.t("toolFileInfoDesc"), key: "toolFileInfo"},
            {title: I18n.t("toolSha1"), subtitle: I18n.t("toolSha1Desc"), key: "toolSha1"},
            {title: I18n.t("toolSha256"), subtitle: I18n.t("toolSha256Desc"), key: "toolSha256"},
            {title: I18n.t("toolPwdStrength"), subtitle: I18n.t("toolPwdStrengthDesc"), key: "toolPwdStrength"},
            {title: I18n.t("toolSMCrypto"), subtitle: I18n.t("toolSMCryptoDesc"), key: "toolSMCrypto"},
            {title: I18n.t("toolAESCrypto"), subtitle: I18n.t("toolAESCryptoDesc"), key: "toolAESCrypto"}
        ],
        5: [ // 随机工具
            {title: I18n.t("toolRandomNum"), subtitle: I18n.t("toolRandomNumDesc"), key: "toolRandomNum"},
            {title: I18n.t("toolRandomStr"), subtitle: I18n.t("toolRandomStrDesc"), key: "toolRandomStr"},
            {title: I18n.t("toolRandomMix"), subtitle: I18n.t("toolRandomMixDesc"), key: "toolRandomMix"},
            {title: I18n.t("toolRandomMac"), subtitle: I18n.t("toolRandomMacDesc"), key: "toolRandomMac"},
            {title: I18n.t("toolRandomIpv4"), subtitle: I18n.t("toolRandomIpv4Desc"), key: "toolRandomIpv4"},
            {title: I18n.t("toolRandomIpv6"), subtitle: I18n.t("toolRandomIpv6Desc"), key: "toolRandomIpv6"},
            {title: I18n.t("toolUuid"), subtitle: I18n.t("toolUuidDesc"), key: "toolUuid"}
        ],
        6: [ // 网络工具
            {title: I18n.t("toolWebSocketTest"), subtitle: I18n.t("toolWebSocketTestDesc"), key: "toolWebSocketTest"},
            {title: I18n.t("toolRestfulTest"), subtitle: I18n.t("toolRestfulTestDesc"), key: "toolRestfulTest"},
            {title: I18n.t("toolMqttSub"), subtitle: I18n.t("toolMqttSubDesc"), key: "toolMqttSub"},
            {title: I18n.t("toolMqttPub"), subtitle: I18n.t("toolMqttPubDesc"), key: "toolMqttPub"},
            {title: I18n.t("toolDNSLookup"), subtitle: I18n.t("toolDNSLookupDesc"), key: "toolDNSLookup"},
            {title: I18n.t("toolSubnet"), subtitle: I18n.t("toolSubnetDesc"), key: "toolSubnet"},
            {title: I18n.t("toolRtsp"), subtitle: I18n.t("toolRtspDesc"), key: "toolRtsp"},
            {title: I18n.t("toolFolderMapping"), subtitle: I18n.t("toolFolderMappingDesc"), key: "toolFolderMapping"},
            {title: I18n.t("toolFakeApi"), subtitle: I18n.t("toolFakeApiDesc"), key: "toolFakeApi"}
        ],
        7: [ // 硬件工具
            {title: I18n.t("toolRegister"), subtitle: I18n.t("toolRegisterDesc"), key: "toolRegister"},
            {title: I18n.t("toolResistor"), subtitle: I18n.t("toolResistorDesc"), key: "toolResistor"},
            {title: I18n.t("toolSerialPort"), subtitle: I18n.t("toolSerialPortDesc"), key: "toolSerialPort"},
            {title: I18n.t("toolRiscv"), subtitle: I18n.t("toolRiscvDesc"), key: "toolRiscv"},
            {title: I18n.t("toolRegisterRef"), subtitle: I18n.t("toolRegisterRefDesc"), key: "toolRegisterRef"},
            {title: I18n.t("toolAsm"), subtitle: I18n.t("toolAsmDesc"), key: "toolAsm"}
        ],
        8: [ // 游戏开发
            {title: I18n.t("toolSpritePlayer"), subtitle: I18n.t("toolSpritePlayerDesc"), key: "toolSpritePlayer"},
            {title: I18n.t("toolGameMask"), subtitle: I18n.t("toolGameMaskDesc"), key: "toolGameMask"}
        ],
        9: [ // AI工具
            {title: I18n.t("toolAIPrompt"), subtitle: I18n.t("toolAIPromptDesc"), key: "toolAIPrompt"},
            {title: I18n.t("toolAgentPrompt"), subtitle: I18n.t("toolAgentPromptDesc"), key: "toolAgentPrompt"},
            {title: I18n.t("toolWebInspector"), subtitle: I18n.t("toolWebInspectorDesc"), key: "toolWebInspector"},
            {title: I18n.t("toolWindowInspector"), subtitle: I18n.t("toolWindowInspectorDesc"), key: "toolWindowInspector"},
            {title: I18n.t("toolAiTextReducer"), subtitle: I18n.t("toolAiTextReducerDesc"), key: "toolAiTextReducer"},
            {title: I18n.t("toolContextFloat"), subtitle: I18n.t("toolContextFloatDesc"), key: "toolContextFloat"},
            {title: I18n.t("toolOpenAITest"), subtitle: I18n.t("toolOpenAITestDesc"), key: "toolOpenAITest"},
            {title: I18n.t("toolNNTable"), subtitle: I18n.t("toolNNTableDesc"), key: "toolNNTable"},
            {title: I18n.t("toolKerasLayer"), subtitle: I18n.t("toolKerasLayerDesc"), key: "toolKerasLayer"},
            {title: I18n.t("toolMLHandbook"), subtitle: I18n.t("toolMLHandbookDesc"), key: "toolMLHandbook"}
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
