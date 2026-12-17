#include "../src/AppSettings.h"

#include <QCoreApplication>
#include <QSettings>
#include <QTemporaryDir>

#include <cstdlib>

namespace {
void require(bool condition)
{
    if (!condition) {
        std::abort();
    }
}

QString storedLanguage()
{
    return QSettings().value(QStringLiteral("ui/language")).toString();
}
}

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);

    // QSettings 必须写进临时目录，否则这条测试会污染开发者本机的真实配置。
    QTemporaryDir configDir;
    require(configDir.isValid());
    QSettings::setDefaultFormat(QSettings::IniFormat);
    QSettings::setPath(QSettings::IniFormat, QSettings::UserScope, configDir.path());
    QSettings::setPath(QSettings::NativeFormat, QSettings::UserScope, configDir.path());

    // 未知值与空值一律归一化到 zh_CN，避免坏配置让启动落到空翻译表。
    require(AppSettings::normalizeLanguage("en_US") == "en_US");
    require(AppSettings::normalizeLanguage("zh_CN") == "zh_CN");
    require(AppSettings::normalizeLanguage("fr_FR") == "zh_CN");
    require(AppSettings::normalizeLanguage("") == "zh_CN");

    {
        AppSettings settings;
        // 没有配置文件时是默认中文，且不能因为读取就写盘。
        require(settings.language() == "zh_CN");
        require(storedLanguage().isEmpty());

        settings.setLanguage("en_US");
        require(settings.language() == "en_US");
        require(storedLanguage() == "en_US");

        // 非法输入不能覆盖已经持久化的有效值。
        settings.setLanguage("klingon");
        require(settings.language() == "zh_CN");
        require(storedLanguage() == "zh_CN");

        settings.setLanguage("en_US");
        require(storedLanguage() == "en_US");
    }

    {
        // 新实例必须从磁盘恢复，这是重启后语言不丢的关键。
        AppSettings reloaded;
        require(reloaded.language() == "en_US");

        // 重复设置同一个值不应触发信号。
        int changes = 0;
        QObject::connect(&reloaded, &AppSettings::languageChanged, [&changes]() { ++changes; });
        reloaded.setLanguage("en_US");
        require(changes == 0);

        reloaded.setLanguage("zh_CN");
        require(changes == 1);
        require(reloaded.language() == "zh_CN");
    }

    {
        AppSettings reloaded;
        require(reloaded.language() == "zh_CN");
    }

    return 0;
}
