#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "Document.h"
#include "TabManager.h"
#include "FileSystemModel.h"
#include "Theme.h"
#include "FileManager.h"
#include "RecentFiles.h"
#include "SyntaxHighlighter.h"
#include <QQmlEngine>

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName("Tessera");
    app.setOrganizationName("Tessera");

    TabManager tabManager;
    Theme theme;
    FileSystemModel fileSystemModel;
    FileManager fileManager;
    RecentFiles recentFiles;

    qmlRegisterType<SyntaxHighlighter>("Tessera", 1, 0, "SyntaxHighlighter");
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("document", &tabManager);
    engine.rootContext()->setContextProperty("fileSystem", &fileSystemModel);
    engine.rootContext()->setContextProperty("theme", &theme);
    engine.rootContext()->setContextProperty("fileManager", &fileManager);
    engine.rootContext()->setContextProperty("recentFiles", &recentFiles);

    const QUrl url(QStringLiteral("qrc:/qml/main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated,
                     &app, [url](QObject *obj, const QUrl &objUrl) {
        if (!obj && url == objUrl)
            QCoreApplication::exit(-1);
    }, Qt::QueuedConnection);
    engine.load(url);

    return app.exec();
}
