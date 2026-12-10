#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>

#include "Document.h"
#include "Theme.h"
#include "FileManager.h"
#include "RecentFiles.h"

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName("Tessera");
    app.setOrganizationName("Tessera");

    Document document;
    Theme theme;
    FileManager fileManager;
    RecentFiles recentFiles;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("document", &document);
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
