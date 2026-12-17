// 文件夹映射（HTTP 服务器）的回归测试。
//
// 重点是「大文件不能被截断」，以及几处曾经会静默出错的边界：
// Range 续传、目录列表转义、路径越权、请求头分片。
#include "../src/FolderHttpServer.h"

#include <QCryptographicHash>
#include <QCoreApplication>
#include <QDir>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QHostAddress>
#include <QTcpSocket>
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

struct Response {
    int status = 0;
    QHash<QByteArray, QByteArray> headers;
    QByteArray body;

    QByteArray header(const char *name) const
    {
        return headers.value(QByteArray(name).toLower());
    }
};

Response parseResponse(const QByteArray &raw)
{
    Response response;
    const int headerEnd = raw.indexOf("\r\n\r\n");
    require(headerEnd > 0, "response has a complete header block");

    const QByteArray head = raw.left(headerEnd);
    response.body = raw.mid(headerEnd + 4);

    const QList<QByteArray> lines = head.split('\n');
    const QList<QByteArray> statusLine = lines.first().trimmed().split(' ');
    require(statusLine.size() >= 2, "status line has a code");
    response.status = statusLine.at(1).toInt();

    for (int i = 1; i < lines.size(); ++i) {
        const QByteArray line = lines.at(i).trimmed();
        const int colon = line.indexOf(':');
        if (colon <= 0) {
            continue;
        }
        response.headers.insert(line.left(colon).trimmed().toLower(),
                                line.mid(colon + 1).trimmed());
    }
    return response;
}

// 客户端和服务端在同一个线程里，所以读响应时必须让事件循环转起来，
// 否则服务端的 readyRead/bytesWritten 永远不会被派发。
QByteArray exchange(quint16 port, const QByteArray &request)
{
    QTcpSocket socket;
    socket.connectToHost(QHostAddress::LocalHost, port);
    require(socket.waitForConnected(5000), "client connects to the folder server");

    socket.write(request);
    socket.flush();

    QByteArray raw;
    QElapsedTimer timer;
    timer.start();
    while (timer.elapsed() < 60000) {
        QCoreApplication::processEvents(QEventLoop::AllEvents, 10);
        raw += socket.readAll();
        if (socket.state() == QAbstractSocket::UnconnectedState) {
            raw += socket.readAll();
            break;
        }
    }
    require(timer.elapsed() < 60000, "response arrives before the timeout");
    return raw;
}

Response request(quint16 port, const QByteArray &requestLine,
                 const QList<QByteArray> &extraHeaders = {})
{
    QByteArray raw = requestLine + "\r\nHost: localhost\r\n";
    for (const QByteArray &header : extraHeaders) {
        raw += header + "\r\n";
    }
    raw += "\r\n";
    return parseResponse(exchange(port, raw));
}

// 从已经写好的请求上读响应，直到对端关闭或超时。
QByteArray readUntilClosed(QTcpSocket &socket, int timeoutMs = 60000)
{
    QByteArray raw;
    QElapsedTimer timer;
    timer.start();
    while (timer.elapsed() < timeoutMs) {
        QCoreApplication::processEvents(QEventLoop::AllEvents, 10);
        raw += socket.readAll();
        if (socket.state() == QAbstractSocket::UnconnectedState) {
            raw += socket.readAll();
            break;
        }
    }
    return raw;
}

QByteArray sha256(const QByteArray &data)
{
    return QCryptographicHash::hash(data, QCryptographicHash::Sha256).toHex();
}

QByteArray makePayload(int size)
{
    QByteArray payload(size, Qt::Uninitialized);
    quint32 state = 0x9e3779b9u;
    for (int i = 0; i < size; ++i) {
        state = state * 1664525u + 1013904223u;
        payload[i] = char(state >> 24);
    }
    return payload;
}

quint16 findFreePort(FolderHttpServer &server)
{
    for (quint16 port = 28700; port < 28800; ++port) {
        server.setPort(port);
        if (server.startServer()) {
            return port;
        }
    }
    require(false, "a free port is available for the test server");
    return 0;
}

} // namespace

int main(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);

    QTemporaryDir workspace;
    require(workspace.isValid(), "temporary workspace");

    const QDir root(workspace.path());
    const QString rootPath = root.absolutePath();

    // 一个足够大、能跨过多个发送缓冲的文件。
    const QByteArray payload = makePayload(24 * 1024 * 1024);
    {
        QFile file(root.filePath("big.bin"));
        require(file.open(QIODevice::WriteOnly), "write big.bin");
        require(file.write(payload) == payload.size(), "big.bin is fully written");
    }
    {
        QFile file(root.filePath("hello.txt"));
        require(file.open(QIODevice::WriteOnly), "write hello.txt");
        file.write("hello honeycomb");
    }
    // 名字里带 # 和空格：目录列表必须按段编码，否则点了 404。
    {
        QFile file(root.filePath("带 空格#井号.txt"));
        require(file.open(QIODevice::WriteOnly), "write unicode file");
        file.write("unicode");
    }
    // 名字里带标签：目录列表必须转义，否则会被浏览器当成 HTML。
    {
        QFile file(root.filePath("<script>.txt"));
        require(file.open(QIODevice::WriteOnly), "write markup file");
        file.write("markup");
    }

    // 指向映射目录之外的符号链接：必须被 403 拦住。
    QTemporaryDir outside;
    require(outside.isValid(), "temporary outside dir");
    {
        QFile secret(QDir(outside.path()).filePath("secret.txt"));
        require(secret.open(QIODevice::WriteOnly), "write secret.txt");
        secret.write("top secret");
        require(QFile::link(outside.path(), root.filePath("escape")), "create escape symlink");
    }

    FolderHttpServer server;
    server.setFolderPath(rootPath);
    const quint16 port = findFreePort(server);
    require(server.isRunning(), "server is running");

    // 1. 大文件必须一字不差地下载完。
    {
        const Response response = request(port, "GET /big.bin HTTP/1.1");
        require(response.status == 200, "big.bin returns 200");
        require(response.header("content-length").toLongLong() == payload.size(),
                "big.bin advertises the full length");
        require(response.body.size() == payload.size(), "big.bin is not truncated");
        require(sha256(response.body) == sha256(payload), "big.bin bytes match the source");
    }

    // 2. HEAD 不能吞掉正文，但长度要准确。
    {
        const Response response = request(port, "HEAD /big.bin HTTP/1.1");
        require(response.status == 200, "HEAD returns 200");
        require(response.header("content-length").toLongLong() == payload.size(),
                "HEAD reports the full length");
        require(response.body.isEmpty(), "HEAD has no body");
    }

    // 3. Range 续传：中间一段。
    {
        const Response response = request(port, "GET /big.bin HTTP/1.1",
                                          {"Range: bytes=1000-1999"});
        require(response.status == 206, "range request returns 206");
        require(response.header("content-range")
                    == QByteArray("bytes 1000-1999/") + QByteArray::number(payload.size()),
                "content-range describes the slice");
        require(response.body == payload.mid(1000, 1000), "range body is exactly the slice");
    }

    // 4. Range 后缀形式：最后 10 个字节。
    {
        const Response response = request(port, "GET /big.bin HTTP/1.1",
                                          {"Range: bytes=-10"});
        require(response.status == 206, "suffix range returns 206");
        require(response.body == payload.right(10), "suffix range returns the tail");
    }

    // 5. 越界的 Range 要 416，而不是悄悄发整份。
    {
        const Response response = request(port, "GET /big.bin HTTP/1.1",
                                          {"Range: bytes=999999999-"});
        require(response.status == 416, "unsatisfiable range returns 416");
        require(response.body.isEmpty(), "416 has no body");
    }

    // 6. 路径越权：明文和百分号编码两种写法都要拒绝。
    {
        const Response plain = request(port, "GET /../etc/passwd HTTP/1.1");
        require(plain.status == 403, "literal traversal is rejected");

        const Response encoded = request(port, "GET /%2e%2e/%2e%2e/etc/passwd HTTP/1.1");
        require(encoded.status == 403, "percent-encoded traversal is rejected");
    }

    // 7. 符号链接指向映射目录之外时必须拒绝（前缀比较不能只看字符串开头）。
    {
        const Response response = request(port, "GET /escape/secret.txt HTTP/1.1");
        require(response.status == 403, "symlink escape is rejected");
    }

    // 8. 目录列表：文件名要转义，链接要编码。
    {
        const Response response = request(port, "GET / HTTP/1.1");
        require(response.status == 200, "directory listing returns 200");
        require(response.body.contains("hello.txt"), "listing contains the text file");
        require(response.body.contains("&lt;script&gt;.txt"), "listing escapes markup in names");
        require(!response.body.contains("<script>.txt"), "listing never emits raw markup");
        require(response.body.contains("%23"), "listing percent-encodes '#' in links");
    }

    // 9. 编码后的中文/空格文件名可以直接取到。
    {
        const Response response = request(port, "GET /hello.txt HTTP/1.1");
        require(response.status == 200, "text file returns 200");
        require(response.body == QByteArray("hello honeycomb"), "text file body matches");

        const Response unicode = request(
            port, "GET /" + QUrl::toPercentEncoding(QStringLiteral("带 空格#井号.txt")) + " HTTP/1.1");
        require(unicode.status == 200, "percent-encoded unicode name returns 200");
        require(unicode.body == QByteArray("unicode"), "unicode file body matches");
    }

    // 10. 只支持 GET/HEAD。
    {
        const Response response = request(port, "POST /hello.txt HTTP/1.1", {"Content-Length: 0"});
        require(response.status == 405, "POST is rejected with 405");
    }

    // 11. 缺失文件是 404，而不是空 200。
    {
        const Response response = request(port, "GET /nope.txt HTTP/1.1");
        require(response.status == 404, "missing file returns 404");
    }

    // 12. 客户端半途砍断连接：服务端要能收回文件和连接，后续请求照常。
    {
        QTcpSocket socket;
        socket.connectToHost(QHostAddress::LocalHost, port);
        require(socket.waitForConnected(5000), "aborting client connects");
        socket.write("GET /big.bin HTTP/1.1\r\nHost: localhost\r\n\r\n");
        socket.flush();

        QByteArray partial;
        QElapsedTimer timer;
        timer.start();
        while (partial.size() < 1024 * 1024 && timer.elapsed() < 10000) {
            QCoreApplication::processEvents(QEventLoop::AllEvents, 10);
            partial += socket.readAll();
        }
        require(partial.size() >= 1024 * 1024, "partial download arrives before the abort");
        socket.abort();
        for (int i = 0; i < 20; ++i) {
            QCoreApplication::processEvents(QEventLoop::AllEvents, 10);
        }

        const Response after = request(port, "GET /hello.txt HTTP/1.1");
        require(after.status == 200 && after.body == QByteArray("hello honeycomb"),
                "server keeps serving after a client abort");
    }

    // 13. 请求头被 TCP 拆成两段也要能拼回来，不能拿半截去匹配路径。
    {
        QTcpSocket socket;
        socket.connectToHost(QHostAddress::LocalHost, port);
        require(socket.waitForConnected(5000), "split-request client connects");
        socket.write("GET /hello.tx");
        socket.flush();
        for (int i = 0; i < 5; ++i) {
            QCoreApplication::processEvents(QEventLoop::AllEvents, 20);
        }
        socket.write("t HTTP/1.1\r\nHost: localhost\r\n\r\n");
        socket.flush();

        const Response response = parseResponse(readUntilClosed(socket));
        require(response.status == 200, "split request still parses");
        require(response.body == QByteArray("hello honeycomb"), "split request returns the file");
    }

    // 14. 停止服务时不能还有连接在吐数据。
    server.stopServer();
    require(!server.isRunning(), "server stops");

    return 0;
}
