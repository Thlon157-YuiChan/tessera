#pragma once

#include <QObject>
#include <QString>

class FileManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool lastReadOk READ lastReadOk NOTIFY operationCompleted)
public:
    explicit FileManager(QObject *parent = nullptr);

    Q_INVOKABLE QString readFile(const QString &path);
    Q_INVOKABLE bool writeFile(const QString &path, const QString &content);
    Q_INVOKABLE bool isBinaryFile(const QString &path);

    Q_INVOKABLE QString openDialog();
    Q_INVOKABLE QString openDirectoryDialog();
    Q_INVOKABLE QString saveDialog(const QString &defaultName = QString());

    bool lastReadOk() const { return m_lastReadOk; }

signals:
    void operationCompleted();

private:
    bool m_lastReadOk = false;
};
