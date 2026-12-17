#ifndef APPSETTINGS_H
#define APPSETTINGS_H

#include <QObject>
#include <QString>

// 应用级设置的持久化后端。
// 语言选择在此之前只存在于 i18n.js 的进程内变量里，重启就回到中文；
// 这里用 QSettings 把它落盘，QML 启动时读取一次即可恢复上次选择。
class AppSettings : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)

public:
    explicit AppSettings(QObject *parent = nullptr);

    QString language() const;
    void setLanguage(const QString &language);

    // 把语言标识归一化成受支持的值（zh_CN / en_US），未知输入回落到 zh_CN。
    static QString normalizeLanguage(const QString &language);

signals:
    void languageChanged();

private:
    QString m_language;
};

#endif // APPSETTINGS_H
