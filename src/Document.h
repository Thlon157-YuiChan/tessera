#pragma once

#include <QObject>
#include <QString>

class Document : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(QString filePath READ filePath WRITE setFilePath NOTIFY filePathChanged)
    Q_PROPERTY(bool modified READ modified WRITE setModified NOTIFY modifiedChanged)

public:
    explicit Document(QObject *parent = nullptr);

    QString text() const;
    Q_INVOKABLE void setText(const QString &text);

    QString filePath() const;
    Q_INVOKABLE void setFilePath(const QString &path);

    bool modified() const;
    Q_INVOKABLE void setModified(bool modified);

    Q_INVOKABLE void clear();

signals:
    void textChanged();
    void filePathChanged();
    void modifiedChanged();

private:
    QString m_text;
    QString m_filePath;
    bool m_modified = false;
};
