// 回归测试：切换语言时，已经存在的绑定必须当场重算。
// 这是「打开着的工具窗口不跟着切语言」那个老问题的守门人：
// I18n.t 只有带上 appSettings.language 实参，QML 才会把绑定登记成依赖。
#include "../src/AppSettings.h"

#include <QCoreApplication>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QSettings>
#include <QTemporaryDir>
#include <QUrl>

#include <cstdio>
#include <cstdlib>

namespace {
void require(bool condition, const char *message)
{
    if (!condition) {
        std::fprintf(stderr, "FAILED: %s\n", message);
        std::abort();
    }
}
}

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    require(argc > 1, "usage: i18n_reactive_test <probe.qml>");

    // 和 AppSettingsTest 一样，别污染开发者本机配置。
    QTemporaryDir configDir;
    require(configDir.isValid(), "temporary config dir");
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, configDir.path());
    QSettings::setPath(QSettings::NativeFormat, QSettings::UserScope, configDir.path());

    AppSettings settings;
    require(settings.language() == "zh_CN", "default language is Chinese");

    QQmlEngine engine;
    engine.rootContext()->setContextProperty("appSettings", &settings);

    QQmlComponent component(&engine, QUrl::fromLocalFile(QString::fromLocal8Bit(argv[1])));
    if (component.isError()) {
        std::fprintf(stderr, "%s\n", qPrintable(component.errorString()));
        return 1;
    }

    QObject *probe = component.create();
    require(probe != nullptr, "probe instantiated");

    require(probe->property("label").toString() == QStringLiteral("蜂巢工具箱"),
            "binding starts in Chinese");
    require(probe->property("navLabel").toString() == QStringLiteral("编码工具"),
            "second binding starts in Chinese");

    // 切到英文：不需要重建窗口、不需要手动刷新，绑定自己就该变。
    settings.setLanguage("en_US");
    require(probe->property("label").toString() == QStringLiteral("Honeycomb"),
            "binding follows the language change");
    require(probe->property("navLabel").toString() == QStringLiteral("Encoding"),
            "every binding follows the language change");

    // 再切回去，确认不是单向的。
    settings.setLanguage("zh_CN");
    require(probe->property("label").toString() == QStringLiteral("蜂巢工具箱"),
            "binding follows the language change back");

    delete probe;
    return 0;
}
