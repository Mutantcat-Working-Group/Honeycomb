#include "FolderHttpServer.h"
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QHostAddress>
#include <QMimeDatabase>
#include <QDateTime>
#include <QUrl>
#include <QTimer>
#include <QPointer>

namespace {

// 每个连接一次往内核缓冲里塞这么多，剩下的等 bytesWritten 再继续。
// 这样再大的文件也只是恒定内存，不会先 readAll 再发。
constexpr qint64 kChunkSize = 128 * 1024;
constexpr qint64 kHighWaterMark = 512 * 1024;
// 请求头不该这么大，超过多半是恶意或客户端写坏了。
constexpr int kMaxRequestSize = 64 * 1024;

QString htmlEscape(const QString &text)
{
    QString escaped = text;
    escaped.replace('&', "&amp;");
    escaped.replace('<', "&lt;");
    escaped.replace('>', "&gt;");
    escaped.replace('"', "&quot;");
    escaped.replace('\'', "&#39;");
    return escaped;
}

// 目录列表里的链接必须按段编码：文件名带 # ? % 空格时，裸写会被浏览器
// 当成片段/查询串，点了直接 404。
QString encodePathSegment(const QString &segment)
{
    return QString::fromLatin1(QUrl::toPercentEncoding(segment));
}

bool parseRangeHeader(const QByteArray &value, qint64 fileSize, qint64 *start, qint64 *end)
{
    const QByteArray trimmed = value.trimmed();
    if (!trimmed.startsWith("bytes=")) {
        return false;
    }
    const QByteArray spec = trimmed.mid(6);
    if (spec.contains(',')) {
        // 多段 Range 用不上，退回整文件更安全。
        return false;
    }
    const int dash = spec.indexOf('-');
    if (dash < 0) {
        return false;
    }

    const QByteArray from = spec.left(dash).trimmed();
    const QByteArray to = spec.mid(dash + 1).trimmed();
    bool ok = false;

    if (from.isEmpty()) {
        // bytes=-N：最后 N 个字节
        const qint64 suffix = to.toLongLong(&ok);
        if (!ok || suffix <= 0 || fileSize == 0) {
            return false;
        }
        *start = qMax<qint64>(0, fileSize - suffix);
        *end = fileSize - 1;
        return true;
    }

    *start = from.toLongLong(&ok);
    if (!ok || *start < 0 || *start >= fileSize) {
        return false;
    }
    if (to.isEmpty()) {
        *end = fileSize - 1;
    } else {
        *end = to.toLongLong(&ok);
        if (!ok) {
            return false;
        }
        *end = qMin(*end, fileSize - 1);
    }
    return *end >= *start;
}

} // namespace

FolderHttpServer::FolderHttpServer(QObject *parent)
    : QObject(parent)
    , m_server(new QTcpServer(this))
    , m_port(8080)
    , m_isRunning(false)
    , m_requestCount(0)
    , m_allowLan(false)
{
    connect(m_server, &QTcpServer::newConnection, this, &FolderHttpServer::onNewConnection);
}

FolderHttpServer::~FolderHttpServer()
{
    stopServer();
}

QString FolderHttpServer::folderPath() const
{
    return m_folderPath;
}

void FolderHttpServer::setFolderPath(const QString &path)
{
    QString localPath = path;
    // 处理 file:/// URL 格式
    if (localPath.startsWith("file:///")) {
        localPath = QUrl(localPath).toLocalFile();
    }

    if (m_folderPath != localPath) {
        m_folderPath = localPath;
        emit folderPathChanged();
    }
}

int FolderHttpServer::port() const
{
    return m_port;
}

void FolderHttpServer::setPort(int port)
{
    if (m_port != port && port > 0 && port < 65536) {
        m_port = port;
        emit portChanged();
    }
}

bool FolderHttpServer::isRunning() const
{
    return m_isRunning;
}

bool FolderHttpServer::allowLan() const
{
    return m_allowLan;
}

void FolderHttpServer::setAllowLan(bool allowLan)
{
    if (m_allowLan != allowLan) {
        m_allowLan = allowLan;
        emit allowLanChanged();
    }
}

QString FolderHttpServer::statusMessage() const
{
    return m_statusMessage;
}

int FolderHttpServer::requestCount() const
{
    return m_requestCount;
}

void FolderHttpServer::setStatusMessage(const QString &message)
{
    if (m_statusMessage != message) {
        m_statusMessage = message;
        emit statusMessageChanged();
    }
}

bool FolderHttpServer::startServer()
{
    if (m_isRunning) {
        setStatusMessage("服务器已在运行中");
        return true;
    }

    if (m_folderPath.isEmpty()) {
        setStatusMessage("请先选择要映射的文件夹");
        emit logMessage("[错误] 未选择文件夹");
        return false;
    }

    QDir dir(m_folderPath);
    if (!dir.exists()) {
        setStatusMessage("选择的文件夹不存在");
        emit logMessage("[错误] 文件夹不存在: " + m_folderPath);
        return false;
    }

    // 默认只绑回环口：这个工具的本意是把本机文件夹给本机预览，
    // 监听所有网卡会把整个目录暴露给同网段任何人。需要局域网访问时
    // 由用户在界面上显式打开 allowLan。
    const QHostAddress bindAddress = m_allowLan ? QHostAddress(QHostAddress::Any)
                                                : QHostAddress(QHostAddress::LocalHost);
    if (!m_server->listen(bindAddress, m_port)) {
        QString errorMsg;
        if (m_server->serverError() == QAbstractSocket::AddressInUseError) {
            errorMsg = QString("端口 %1 已被占用，请更换其他端口").arg(m_port);
        } else {
            errorMsg = QString("启动失败: %1").arg(m_server->errorString());
        }
        setStatusMessage(errorMsg);
        emit logMessage("[错误] " + errorMsg);
        return false;
    }

    m_isRunning = true;
    m_requestCount = 0;
    emit isRunningChanged();
    emit requestCountChanged();

    QString successMsg = QString("服务器已启动 - http://localhost:%1").arg(m_port);
    setStatusMessage(successMsg);
    emit logMessage(QString("[启动] %1").arg(QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm:ss")));
    emit logMessage(QString("[信息] 映射文件夹: %1").arg(m_folderPath));
    emit logMessage(QString("[信息] 访问地址: http://localhost:%1").arg(m_port));

    return true;
}

void FolderHttpServer::stopServer()
{
    if (!m_isRunning) {
        return;
    }

    m_server->close();

    // 停止时把还挂着的下载一起断掉，否则界面说「已停止」，
    // 后台还在继续吐文件。
    const QSet<QTcpSocket *> clients = m_clients;
    for (QTcpSocket *socket : clients) {
        dropTransfer(socket);
        socket->abort();
    }

    m_isRunning = false;
    emit isRunningChanged();

    setStatusMessage("服务器已停止");
    emit logMessage(QString("[停止] %1").arg(QDateTime::currentDateTime().toString("yyyy-MM-dd hh:mm:ss")));
}

QString FolderHttpServer::selectFolder()
{
    QString folder = QFileDialog::getExistingDirectory(nullptr, "选择要映射的文件夹",
                                                        m_folderPath.isEmpty() ? QDir::homePath() : m_folderPath);
    if (!folder.isEmpty()) {
        setFolderPath(folder);
    }
    return folder;
}

void FolderHttpServer::onNewConnection()
{
    while (m_server->hasPendingConnections()) {
        QTcpSocket *socket = m_server->nextPendingConnection();
        m_clients.insert(socket);
        connect(socket, &QTcpSocket::readyRead, this, &FolderHttpServer::onReadyRead);
        connect(socket, &QTcpSocket::disconnected, this, &FolderHttpServer::onDisconnected);
    }
}

void FolderHttpServer::onReadyRead()
{
    QTcpSocket *socket = qobject_cast<QTcpSocket*>(sender());
    if (!socket) return;

    // TCP 不保证一个请求正好落在一个 readyRead 里：请求头被拆成几段时，
    // 拿半截请求去匹配路径只会得到 400。攒到空行为止再解析。
    QByteArray &buffer = m_requestBuffers[socket];
    buffer.append(socket->readAll());

    if (buffer.size() > kMaxRequestSize) {
        m_requestBuffers.remove(socket);
        sendErrorResponse(socket, 431, "Request Header Fields Too Large", "请求头过大");
        socket->disconnectFromHost();
        return;
    }

    const int headerEnd = buffer.indexOf("\r\n\r\n");
    if (headerEnd < 0) {
        return;
    }

    const QByteArray request = buffer.left(headerEnd + 4);
    m_requestBuffers.remove(socket);
    handleRequest(socket, request);
}

void FolderHttpServer::onBytesWritten()
{
    QTcpSocket *socket = qobject_cast<QTcpSocket*>(sender());
    if (!socket) return;
    pumpFile(socket);
}

void FolderHttpServer::onDisconnected()
{
    QTcpSocket *socket = qobject_cast<QTcpSocket*>(sender());
    if (!socket) return;

    dropTransfer(socket);
    m_requestBuffers.remove(socket);
    m_clients.remove(socket);
    socket->deleteLater();
}

void FolderHttpServer::handleRequest(QTcpSocket *socket, const QByteArray &requestData)
{
    // 请求行按字节切，路径再按 UTF-8 解码：先整包转 QString 会把
    // 非 UTF-8 的文件名替换成乱码，最后落成 404。
    const QList<QByteArray> headerLines = requestData.split('\n');
    if (headerLines.isEmpty()) {
        sendErrorResponse(socket, 400, "Bad Request", "无效的请求");
        socket->disconnectFromHost();
        return;
    }

    const QByteArray requestLine = headerLines.first().trimmed();
    const QList<QByteArray> parts = requestLine.split(' ');
    if (parts.size() < 3) {
        sendErrorResponse(socket, 400, "Bad Request", "无效的请求行");
        socket->disconnectFromHost();
        return;
    }

    const QString method = QString::fromLatin1(parts.at(0));
    const QByteArray rawTarget = parts.at(1);
    QString path = QString::fromUtf8(QByteArray::fromPercentEncoding(rawTarget));

    // 只支持 GET 和 HEAD 请求
    if (method != "GET" && method != "HEAD") {
        sendErrorResponse(socket, 405, "Method Not Allowed", "只支持 GET 和 HEAD 请求");
        socket->disconnectFromHost();
        return;
    }

    // 查询串不参与路径解析
    const int queryIndex = path.indexOf('?');
    if (queryIndex >= 0) {
        path = path.left(queryIndex);
    }

    if (path.contains(QChar('\0'))) {
        sendErrorResponse(socket, 400, "Bad Request", "无效的路径");
        socket->disconnectFromHost();
        return;
    }

    // 安全检查：防止目录遍历攻击
    if (path.contains("..") || path.contains("//")) {
        sendErrorResponse(socket, 403, "Forbidden", "禁止访问");
        emit logMessage(QString("[拒绝] %1 - 安全检查失败").arg(path));
        socket->disconnectFromHost();
        return;
    }

    // 去除开头的 '/'
    const QString relativePath = path.startsWith('/') ? path.mid(1) : path;

    QDir dir(m_folderPath);
    const QString filePath = relativePath.isEmpty() ? dir.absolutePath()
                                                    : dir.absoluteFilePath(relativePath);
    QFileInfo fileInfo(filePath);

    // 不存在就是 404：canonicalFilePath() 对不存在的路径返回空串，
    // 先做越权判断会把「文件没有」误报成「禁止访问」。
    if (!fileInfo.exists()) {
        sendErrorResponse(socket, 404, "Not Found", "文件未找到: " + path);
        emit logMessage(QString("[404] %1 %2").arg(method, path));
        socket->disconnectFromHost();
        return;
    }

    // 安全检查：确保文件落在映射目录内。
    // 前缀比较必须带上分隔符，否则映射 /tmp/foo 时 /tmp/foobar 也会放行；
    // 等号那一支是根目录自己。
    const QString canonicalDir = dir.canonicalPath();
    const QString canonicalPrefix = canonicalDir.endsWith('/') ? canonicalDir : canonicalDir + '/';
    const QString canonicalFile = fileInfo.canonicalFilePath();
    const bool insideFolder = !canonicalFile.isEmpty()
        && (canonicalFile == canonicalDir || canonicalFile.startsWith(canonicalPrefix));
    if (!insideFolder) {
        sendErrorResponse(socket, 403, "Forbidden", "禁止访问");
        emit logMessage(QString("[拒绝] %1 - 越权访问").arg(path));
        socket->disconnectFromHost();
        return;
    }

    // 如果请求的是目录
    if (fileInfo.isDir()) {
        // 尝试查找 index.html
        const QString indexPath = QDir(filePath).absoluteFilePath("index.html");
        QFileInfo indexInfo(indexPath);
        if (indexInfo.exists() && indexInfo.isFile()) {
            fileInfo = indexInfo;
        } else {
            // 生成目录列表
            QDir requestedDir(filePath);
            const QStringList entries = requestedDir.entryList(QDir::AllEntries | QDir::NoDotAndDotDot,
                                                               QDir::DirsFirst | QDir::Name);

            const QString displayPath = htmlEscape(path.isEmpty() ? QStringLiteral("/") : path);
            QString html = QString(
                "<!DOCTYPE html><html><head><meta charset='utf-8'>"
                "<title>目录: %1</title>"
                "<style>"
                "body{font-family:system-ui,-apple-system,sans-serif;max-width:800px;margin:40px auto;padding:0 20px;background:#f5f5f5;}"
                "h1{color:#333;border-bottom:2px solid #1976d2;padding-bottom:10px;}"
                "ul{list-style:none;padding:0;}"
                "li{padding:8px 12px;margin:4px 0;background:white;border-radius:4px;}"
                "li:hover{background:#e3f2fd;}"
                "a{text-decoration:none;color:#1976d2;}"
                ".folder::before{content:'📁 ';}"
                ".file::before{content:'📄 ';}"
                ".back{background:#fff3e0;}"
                "</style></head><body>"
                "<h1>📂 %1</h1><ul>"
            ).arg(displayPath);

            // 添加返回上级目录链接
            if (!relativePath.isEmpty()) {
                const QString parentPath = relativePath.contains('/')
                    ? "/" + relativePath.left(relativePath.lastIndexOf('/'))
                    : "/";
                html += QString("<li class='back'><a href='%1'>⬆️ 返回上级目录</a></li>")
                            .arg(htmlEscape(parentPath));
            }

            for (const QString &entry : entries) {
                const QString entryPath = relativePath.isEmpty() ? entry : relativePath + "/" + entry;
                const QFileInfo entryInfo(requestedDir.absoluteFilePath(entry));
                const bool isDir = entryInfo.isDir();
                const QString cssClass = isDir ? "folder" : "file";

                // 链接按段编码、显示文本做 HTML 转义：文件名里的 <script>、
                // #、% 既不会破坏页面也不会让链接点不动。
                QString href;
                for (const QString &segment : entryPath.split('/')) {
                    if (!href.isEmpty()) {
                        href += '/';
                    }
                    href += encodePathSegment(segment);
                }
                href = "/" + href + (isDir ? "/" : "");

                html += QString("<li class='%1'><a href='%2'>%3</a></li>")
                            .arg(cssClass, htmlEscape(href),
                                 htmlEscape(entry + (isDir ? "/" : "")));
            }

            html += "</ul></body></html>";

            m_requestCount++;
            emit requestCountChanged();
            emit logMessage(QString("[200] %1 %2 (目录列表)").arg(method, path.isEmpty() ? "/" : path));

            sendResponse(socket, 200, "OK", "text/html; charset=utf-8", html.toUtf8());
            socket->disconnectFromHost();
            return;
        }
    }

    // 文件不存在
    if (!fileInfo.exists() || !fileInfo.isFile()) {
        sendErrorResponse(socket, 404, "Not Found", "文件未找到: " + path);
        emit logMessage(QString("[404] %1 %2").arg(method, path));
        socket->disconnectFromHost();
        return;
    }

    const qint64 fileSize = fileInfo.size();
    const QString mimeType = getMimeType(fileInfo.absoluteFilePath());

    // Range 支持：断点续传、边下边播、多线程下载器都靠它。没有它，
    // 大文件一断就只能整份重来。
    qint64 rangeStart = 0;
    qint64 rangeEnd = fileSize - 1;
    bool partial = false;
    for (int i = 1; i < headerLines.size(); ++i) {
        const QByteArray line = headerLines.at(i).trimmed();
        const int colon = line.indexOf(':');
        if (colon <= 0) {
            continue;
        }
        if (line.left(colon).trimmed().toLower() != "range") {
            continue;
        }
        const QByteArray value = line.mid(colon + 1).trimmed();
        partial = parseRangeHeader(value, fileSize, &rangeStart, &rangeEnd);
        if (!partial && !value.isEmpty()) {
            // 语法不对或越界：按 RFC 回 416，而不是悄悄发整份。
            QString header = QString(
                "HTTP/1.1 416 Range Not Satisfiable\r\n"
                "Content-Range: bytes */%1\r\n"
                "Content-Length: 0\r\n"
                "Connection: close\r\n"
                "Server: Honeycomb-FolderServer/1.0\r\n"
                "\r\n").arg(fileSize);
            socket->write(header.toUtf8());
            socket->disconnectFromHost();
            emit logMessage(QString("[416] %1 %2 (Range 不可满足)").arg(method, path));
            return;
        }
        break;
    }

    const qint64 bodyLength = partial ? rangeEnd - rangeStart + 1 : fileSize;
    const QString contentRange = partial
        ? QString("Content-Range: bytes %1-%2/%3\r\n").arg(rangeStart).arg(rangeEnd).arg(fileSize)
        : QString();

    m_requestCount++;
    emit requestCountChanged();
    emit logMessage(QString("[%1] %2 %3 (%4 bytes)")
        .arg(partial ? 206 : 200)
        .arg(method, path, QString::number(bodyLength)));

    if (method == "HEAD") {
        // HEAD 只要头，不打开、不读取文件。
        QString header = QString(
            "HTTP/1.1 %1 %2\r\n"
            "Content-Type: %3\r\n"
            "Content-Length: %4\r\n"
            "Accept-Ranges: bytes\r\n"
            "%5"
            "Connection: close\r\n"
            "Server: Honeycomb-FolderServer/1.0\r\n"
            "\r\n"
        ).arg(partial ? 206 : 200)
         .arg(partial ? "Partial Content" : "OK")
         .arg(mimeType)
         .arg(bodyLength)
         .arg(contentRange);
        socket->write(header.toUtf8());
        socket->disconnectFromHost();
        return;
    }

    sendFileResponse(socket, fileInfo.absoluteFilePath(), mimeType, fileSize,
                     rangeStart, rangeEnd, partial);
}

void FolderHttpServer::sendFileResponse(QTcpSocket *socket, const QString &filePath,
                                        const QString &mimeType, qint64 fileSize,
                                        qint64 rangeStart, qint64 rangeEnd, bool partial)
{
    // 文件挂到 this 下面，连接中断时由 dropTransfer 统一收尸。
    QFile *file = new QFile(filePath, this);
    if (!file->open(QIODevice::ReadOnly) || (rangeStart > 0 && !file->seek(rangeStart))) {
        delete file;
        sendErrorResponse(socket, 500, "Internal Server Error", "无法读取文件");
        emit logMessage("[500] 无法读取: " + filePath);
        socket->disconnectFromHost();
        return;
    }

    const qint64 length = rangeEnd - rangeStart + 1;
    const QString contentRange = partial
        ? QString("Content-Range: bytes %1-%2/%3\r\n").arg(rangeStart).arg(rangeEnd).arg(fileSize)
        : QString();

    QString header = QString(
        "HTTP/1.1 %1 %2\r\n"
        "Content-Type: %3\r\n"
        "Content-Length: %4\r\n"
        "Accept-Ranges: bytes\r\n"
        "%5"
        "Connection: close\r\n"
        "Server: Honeycomb-FolderServer/1.0\r\n"
        "\r\n"
    ).arg(partial ? 206 : 200)
     .arg(partial ? "Partial Content" : "OK")
     .arg(mimeType)
     .arg(length)
     .arg(contentRange);

    socket->write(header.toUtf8());

    m_transfers.insert(socket, Transfer{file, length});
    connect(socket, &QTcpSocket::bytesWritten, this, &FolderHttpServer::onBytesWritten,
            Qt::UniqueConnection);
    pumpFile(socket);
}

void FolderHttpServer::pumpFile(QTcpSocket *socket)
{
    auto it = m_transfers.find(socket);
    if (it == m_transfers.end()) {
        return;
    }
    if (m_pumping.contains(socket)) {
        // bytesWritten 可能在 write() 里被同步派发，不能让 pumpFile
        // 递归进入自己；外层循环退出后再补一次，避免错过唤醒。
        QTimer::singleShot(0, this, [this, weak = QPointer<QTcpSocket>(socket)] {
            if (weak) {
                pumpFile(weak.data());
            }
        });
        return;
    }
    m_pumping.insert(socket);

    while (it->remaining > 0 && socket->bytesToWrite() < kHighWaterMark) {
        const qint64 want = qMin(it->remaining, kChunkSize);
        const QByteArray chunk = it->file->read(want);
        if (chunk.isEmpty()) {
            // 文件在传输途中被截短或读失败：Content-Length 已经承诺出去了，
            // 只能断开连接让客户端看到失败的下载，而不是悄悄收到一个短文件。
            emit logMessage("[错误] 文件读取中断: " + it->file->fileName());
            m_pumping.remove(socket);
            dropTransfer(socket);
            socket->abort();
            return;
        }
        socket->write(chunk);
        it->remaining -= chunk.size();
    }

    // 退出本次泵送（可能只是写缓冲满了）必须解除重入保护，
    // 否则下一次 bytesWritten 会被永远当成重入。
    m_pumping.remove(socket);

    if (it->remaining == 0) {
        dropTransfer(socket);
        // disconnectFromHost 会等写入缓冲排空后再关连接，
        // 直接 close 会把最后一段数据丢掉。
        socket->disconnectFromHost();
    }
}

void FolderHttpServer::dropTransfer(QTcpSocket *socket)
{
    auto it = m_transfers.find(socket);
    if (it == m_transfers.end()) {
        return;
    }
    if (it->file) {
        it->file->close();
        it->file->deleteLater();
    }
    m_transfers.erase(it);
}

void FolderHttpServer::sendResponse(QTcpSocket *socket, int statusCode, const QString &statusText,
                                     const QString &contentType, const QByteArray &body)
{
    QString header = QString(
        "HTTP/1.1 %1 %2\r\n"
        "Content-Type: %3\r\n"
        "Content-Length: %4\r\n"
        "Connection: close\r\n"
        "Server: Honeycomb-FolderServer/1.0\r\n"
        "\r\n"
    ).arg(statusCode).arg(statusText, contentType).arg(body.size());

    socket->write(header.toUtf8());
    socket->write(body);
}

void FolderHttpServer::sendErrorResponse(QTcpSocket *socket, int statusCode,
                                          const QString &statusText, const QString &message)
{
    QString html = QString(
        "<!DOCTYPE html><html><head><meta charset='utf-8'>"
        "<title>%1 %2</title>"
        "<style>body{font-family:system-ui;text-align:center;padding:50px;background:#f5f5f5;}"
        "h1{color:#e74c3c;}</style></head>"
        "<body><h1>%1 %2</h1><p>%3</p></body></html>"
    ).arg(statusCode).arg(statusText, htmlEscape(message));

    sendResponse(socket, statusCode, statusText, "text/html; charset=utf-8", html.toUtf8());
}

QString FolderHttpServer::getMimeType(const QString &filePath)
{
    QMimeDatabase mimeDb;
    QMimeType mimeType = mimeDb.mimeTypeForFile(filePath);
    QString mime = mimeType.name();

    // 对于文本文件添加 UTF-8 编码
    if (mime.startsWith("text/")) {
        mime += "; charset=utf-8";
    }

    return mime.isEmpty() ? "application/octet-stream" : mime;
}
