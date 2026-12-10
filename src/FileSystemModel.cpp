#include "FileSystemModel.h"

#include <QDir>
#include <QStandardPaths>
#include <QModelIndex>
#include <QFileInfo>

FileSystemModel::FileSystemModel(QObject *parent)
    : QObject(parent)
{
    m_model = new QFileSystemModel(this);
    m_model->setRootPath(QDir::homePath());
    m_model->setFilter(QDir::AllEntries | QDir::NoDotAndDotDot);
}

QString FileSystemModel::homePath() const
{
    return QDir::homePath();
}

QModelIndex FileSystemModel::rootIndex() const
{
    return m_model->index(m_model->rootPath());
}

bool FileSystemModel::isDirectory(const QString &path) const
{
    return QFileInfo(path).isDir();
}
