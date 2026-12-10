#pragma once

#include <QObject>
#include <QFileSystemModel>
#include <QModelIndex>

class FileSystemModel : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QFileSystemModel* model READ model CONSTANT)
public:
    explicit FileSystemModel(QObject *parent = nullptr);

    QFileSystemModel* model() const { return m_model; }

    Q_INVOKABLE QString homePath() const;
    Q_INVOKABLE QModelIndex rootIndex() const;
    Q_INVOKABLE bool isDirectory(const QString &path) const;

private:
    QFileSystemModel *m_model;
};
