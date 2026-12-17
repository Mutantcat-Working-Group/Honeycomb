#include "AppSettings.h"

#include <QSettings>

namespace {
// 与 i18n/i18n.js 的 currentLang 保持同一套标识符。
constexpr auto kDefaultLanguage = "zh_CN";
constexpr auto kLanguageKey = "ui/language";
}

AppSettings::AppSettings(QObject *parent)
    : QObject(parent)
    , m_language(normalizeLanguage(
          QSettings().value(QString::fromLatin1(kLanguageKey),
                            QString::fromLatin1(kDefaultLanguage)).toString()))
{
}

QString AppSettings::language() const
{
    return m_language;
}

void AppSettings::setLanguage(const QString &language)
{
    const QString normalized = normalizeLanguage(language);
    if (m_language == normalized) {
        return;
    }

    m_language = normalized;
    QSettings settings;
    settings.setValue(QString::fromLatin1(kLanguageKey), normalized);
    settings.sync();
    emit languageChanged();
}

QString AppSettings::normalizeLanguage(const QString &language)
{
    // 只认 i18n.js 里真正实现了的两套语言，其余一律回到默认中文，
    // 避免把坏值写进配置文件后每次启动都落到 tWithLang 的 default 分支。
    if (language == QLatin1String("en_US")) {
        return QStringLiteral("en_US");
    }
    return QString::fromLatin1(kDefaultLanguage);
}
