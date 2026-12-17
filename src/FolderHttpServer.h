#ifndef FOLDERHTTPSERVER_H
#define FOLDERHTTPSERVER_H

#include <QHash>
#include <QObject>
#include <QSet>
#include <QString>
#include <QTcpServer>
#include <QTcpSocket>

class QFile;

class FolderHttpServer : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString folderPath READ folderPath WRITE setFolderPath NOTIFY folderPathChanged)
    Q_PROPERTY(int port READ port WRITE setPort NOTIFY portChanged)
    Q_PROPERTY(bool isRunning READ isRunning NOTIFY isRunningChanged)
    Q_PROPERTY(QString statusMessage READ statusMessage NOTIFY statusMessageChanged)
    Q_PROPERTY(int requestCount READ requestCount NOTIFY requestCountChanged)
    Q_PROPERTY(bool allowLan READ allowLan WRITE setAllowLan NOTIFY allowLanChanged)

public:
    explicit FolderHttpServer(QObject *parent = nullptr);
    ~FolderHttpServer();

    QString folderPath() const;
    void setFolderPath(const QString &path);

    int port() const;
    void setPort(int port);

    bool isRunning() const;
    QString statusMessage() const;
    int requestCount() const;

    bool allowLan() const;
    void setAllowLan(bool allowLan);

    Q_INVOKABLE bool startServer();
    Q_INVOKABLE void stopServer();
    Q_INVOKABLE QString selectFolder();

signals:
    void folderPathChanged();
    void portChanged();
    void isRunningChanged();
    void statusMessageChanged();
    void requestCountChanged();
    void allowLanChanged();
    void logMessage(const QString &message);

private slots:
    void onNewConnection();
    void onReadyRead();
    void onBytesWritten();
    void onDisconnected();

private:
    // 正在发送的文件。大文件不整块读进内存，而是按 socket 的写入缓冲
    // 一点点泵过去，所以这里要记住每个连接读到哪儿了。
    struct Transfer {
        QFile *file = nullptr;
        qint64 remaining = 0;
    };

    void handleRequest(QTcpSocket *socket, const QByteArray &requestData);
    void sendResponse(QTcpSocket *socket, int statusCode, const QString &statusText,
                      const QString &contentType, const QByteArray &body);
    void sendErrorResponse(QTcpSocket *socket, int statusCode, const QString &statusText,
                           const QString &message);
    void sendFileResponse(QTcpSocket *socket, const QString &filePath, const QString &mimeType,
                          qint64 fileSize, qint64 rangeStart, qint64 rangeEnd, bool partial);
    void pumpFile(QTcpSocket *socket);
    void dropTransfer(QTcpSocket *socket);
    QString getMimeType(const QString &filePath);
    void setStatusMessage(const QString &message);

    QTcpServer *m_server;
    QString m_folderPath;
    int m_port;
    bool m_isRunning;
    QString m_statusMessage;
    int m_requestCount;
    bool m_allowLan;

    QSet<QTcpSocket *> m_clients;
    QHash<QTcpSocket *, QByteArray> m_requestBuffers;
    QHash<QTcpSocket *, Transfer> m_transfers;
    QSet<QTcpSocket *> m_pumping;
};

#endif // FOLDERHTTPSERVER_H
