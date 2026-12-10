#pragma once

#include <QObject>
#include <QStringList>

class RecentFiles : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QStringList files READ files NOTIFY filesChanged)
public:
    explicit RecentFiles(QObject *parent = nullptr);

    QStringList files() const;

    Q_INVOKABLE void add(const QString &path);
    Q_INVOKABLE void remove(const QString &path);
    Q_INVOKABLE void clear();

signals:
    void filesChanged();

private:
    void load();
    void save();
    QStringList m_files;
    static const int MaxFiles = 10;
};
