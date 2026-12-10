#pragma once

#include <QObject>
#include <QFileSystemModel>
#include <QModelIndex>

class FileSystemModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QFileSystemModel* model READ model CONSTANT)
    Q_PROPERTY(QModelIndex rootIndex READ rootIndex NOTIFY rootPathChanged)
    Q_PROPERTY(QString rootPath READ rootPath NOTIFY rootPathChanged)
public:
    explicit FileSystemModel(QObject *parent = nullptr);

    QFileSystemModel* model() const { return m_model; }
    QModelIndex rootIndex() const;

    Q_INVOKABLE QString homePath() const;
    Q_INVOKABLE bool isDirectory(const QString &path) const;
    Q_INVOKABLE void setRootPath(const QString &path);
    QString rootPath() const;

signals:
    void rootPathChanged();

private:
    QFileSystemModel *m_model;
    bool m_hasOpenedFile = false;
};
