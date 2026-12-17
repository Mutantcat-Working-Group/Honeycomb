// Honeycomb — 由异猫工作群（mutantcat.org）发行
// GitHub: https://github.com/Mutantcat-Working-Group
#include <QIcon>
#include <QApplication>
#include <QQmlContext>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QtQml>
#include <QtWebEngineQuick/QtWebEngineQuick>

#include "src/RandomNumberGenerator.h"
#include "src/RandomLetterGenerator.h"
#include "src/RandomMixedGenerator.h"
#include "src/BarcodeGenerator.h"
#include "src/QRCodeGenerator.h"
#include "src/QRCodeScanner.h"
#include "src/JsonYamlConverter.h"
#include "src/ColorPicker.h"
#include "src/ColorSelector.h"
#include "src/MD5Generator.h"
#include "src/SHA1Generator.h"
#include "src/SHA256Generator.h"
#include "src/PasswordStrengthGenerator.h"
#include "src/RandomMacGenerator.h"
#include "src/RandomIpv4Generator.h"
#include "src/RandomIpv6Generator.h"
#include "src/UuidGenerator.h"
#include "src/WebSocketTest.h"
#include "src/RestfulTest.h"
#include "src/MQTTListener.h"
#include "src/MQTTPublisher.h"
#include "src/SubnetCalculator.h"
#include "src/RTSPViewer.h"
#include "src/ResistorCalculator.h"
#include "src/FolderHttpServer.h"
#include "src/FakeApiServer.h"
#include "src/SMCrypto.h"
#include "src/AESCrypto.h"
#include "src/OpenAIClient.h"
#include "src/AgentPromptManager.h"
#include "src/DNSLookupTool.h"
#include "src/EnvironmentPathTool.h"
#include "src/ProcessManagerTool.h"
#include "src/FileHashCalculator.h"
#include "src/FileUtilityTool.h"
#include "src/UpdateChecker.h"
#include "src/SerialPortTool.h"
#include "src/WindowElementInspector.h"
#include "src/GameAssetGenerator.h"
#include "src/AppSettings.h"

int main(int argc, char *argv[])
{
    QtWebEngineQuick::initialize();
    QApplication app(argc, argv);

    // QSettings 依赖这三项来决定落盘位置。不设的话会写进 Qt 的占位值
    // "com.yourcompany.appHoneycomb"，用户配置就散落在错误的地方。
    // 这里的取值与 CMakeLists.txt 的 MACOSX_BUNDLE_GUI_IDENTIFIER 保持一致。
    QCoreApplication::setOrganizationName(QStringLiteral("org.mutantcat"));
    QCoreApplication::setOrganizationDomain(QStringLiteral("mutantcat.org"));
    QCoreApplication::setApplicationName(QStringLiteral("Honeycomb"));

    // 设置应用程序图标
#ifndef Q_OS_MACOS
    app.setWindowIcon(QIcon(":/qt/qml/Honeycomb/logo.png"));
#endif

    // 设置 Qt Quick Controls 样式为 Basic，支持自定义控件外观
    QQuickStyle::setStyle("Basic");

    // 创建图像提供器
    g_barcodeImageProvider = new BarcodeImageProvider();
    g_qrcodeImageProvider = new QRCodeImageProvider();
    g_qrScannerImageProvider = new QRScannerImageProvider();

    // 注册 C++ 类型到 QML
    qmlRegisterType<RandomNumberGenerator>("Honeycomb", 1, 0, "RandomNumberGenerator");
    qmlRegisterType<RandomLetterGenerator>("Honeycomb", 1, 0, "RandomLetterGenerator");
    qmlRegisterType<RandomMixedGenerator>("Honeycomb", 1, 0, "RandomMixedGenerator");
    qmlRegisterType<BarcodeGenerator>("Honeycomb", 1, 0, "BarcodeGenerator");
    qmlRegisterType<QRCodeGenerator>("Honeycomb", 1, 0, "QRCodeGenerator");
    qmlRegisterType<QRCodeScanner>("Honeycomb", 1, 0, "QRCodeScanner");
    qmlRegisterType<JsonYamlConverter>("Honeycomb", 1, 0, "JsonYamlConverter");
    qmlRegisterType<ColorPicker>("Honeycomb", 1, 0, "ColorPicker");
    qmlRegisterType<ColorSelector>("Honeycomb", 1, 0, "ColorSelector");
    qmlRegisterType<MD5Generator>("Honeycomb", 1, 0, "MD5Generator");
    qmlRegisterType<SHA1Generator>("Honeycomb", 1, 0, "SHA1Generator");
    qmlRegisterType<SHA256Generator>("Honeycomb", 1, 0, "SHA256Generator");
    qmlRegisterType<PasswordStrengthGenerator>("Honeycomb", 1, 0, "PasswordStrengthGenerator");
    qmlRegisterType<RandomMacGenerator>("Honeycomb", 1, 0, "RandomMacGenerator");
    qmlRegisterType<RandomIpv4Generator>("Honeycomb", 1, 0, "RandomIpv4Generator");
    qmlRegisterType<RandomIpv6Generator>("Honeycomb", 1, 0, "RandomIpv6Generator");
    qmlRegisterType<UuidGenerator>("Honeycomb", 1, 0, "UuidGenerator");
    qmlRegisterType<WebSocketTest>("Honeycomb", 1, 0, "WebSocketTest");
    qmlRegisterType<RestfulTest>("Honeycomb", 1, 0, "RestfulTest");
    qmlRegisterType<MQTTListener>("Honeycomb", 1, 0, "MQTTListener");
    qmlRegisterType<MQTTPublisher>("Honeycomb", 1, 0, "MQTTPublisher");
    qmlRegisterType<SubnetCalculator>("Honeycomb", 1, 0, "SubnetCalculator");
    qmlRegisterType<RTSPViewer>("Honeycomb", 1, 0, "RTSPViewer");
    qmlRegisterType<ResistorCalculator>("Honeycomb", 1, 0, "ResistorCalculator");
    qmlRegisterType<FolderHttpServer>("Honeycomb", 1, 0, "FolderHttpServer");
    qmlRegisterType<FakeApiServer>("Honeycomb", 1, 0, "FakeApiServer");
    qmlRegisterType<SMCrypto>("Honeycomb", 1, 0, "SMCrypto");
    qmlRegisterType<AESCrypto>("Honeycomb", 1, 0, "AESCrypto");
    qmlRegisterType<OpenAIClient>("Honeycomb", 1, 0, "OpenAIClient");
    qmlRegisterType<AgentPromptManager>("Honeycomb", 1, 0, "AgentPromptManager");
    qmlRegisterType<DNSLookupTool>("Honeycomb", 1, 0, "DNSLookupTool");
    qmlRegisterType<EnvironmentPathTool>("Honeycomb", 1, 0, "EnvironmentPathTool");
    qmlRegisterType<ProcessManagerTool>("Honeycomb", 1, 0, "ProcessManagerTool");
    qmlRegisterType<FileHashCalculator>("Honeycomb", 1, 0, "FileHashCalculator");
    qmlRegisterType<FileUtilityTool>("Honeycomb", 1, 0, "FileUtilityTool");
    qmlRegisterType<UpdateChecker>("Honeycomb", 1, 0, "UpdateChecker");
    qmlRegisterType<SerialPortTool>("Honeycomb", 1, 0, "SerialPortTool");
    qmlRegisterType<WindowElementInspector>("Honeycomb", 1, 0, "WindowElementInspector");
    qmlRegisterType<GameAssetGenerator>("Honeycomb", 1, 0, "GameAssetGenerator");
    qmlRegisterType<AppSettings>("Honeycomb", 1, 0, "AppSettings");

    // 语言从 QSettings 恢复，否则每次重启都回到中文。
    // 必须声明在 engine 之前：C++ 按声明的逆序析构，写在后面的话 appSettings
    // 会先于 engine 被销毁，而 engine 析构时仍在拆 QML 根对象（会读这个
    // context property），那时拿到的是悬垂指针。
    AppSettings appSettings;

    QQmlApplicationEngine engine;
    
    // 添加图像提供器到引擎
    engine.addImageProvider("barcode", g_barcodeImageProvider);
    engine.addImageProvider("qrcode", g_qrcodeImageProvider);
    engine.addImageProvider("qrscanner", g_qrScannerImageProvider);

    // 唯一版本事实来源是 CMakeLists.txt 里的 PROJECT_VERSION，经编译期宏下发，
    // 避免 i18n 写死版本号与「关于」页实际显示不一致。
    engine.rootContext()->setContextProperty("appVersion", QStringLiteral(HONEYCOMB_VERSION));

    engine.rootContext()->setContextProperty("appSettings", &appSettings);

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("Honeycomb", "Main");
    return app.exec();
}
