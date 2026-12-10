#include "FileSystemModel.h"

#include <QDir>
#include <QFileInfo>

FileSystemModel::FileSystemModel(QObject *parent)
    : QObject(parent)
{
    m_model = new QFileSystemModel(this);
    m_model->setRootPath(QDir::homePath());
    m_model->setFilter(QDir::AllEntries | QDir::NoDotAndDotDot);
}

QModelIndex FileSystemModel::rootIndex() const
{
    return m_model->index(m_model->rootPath());
}

QString FileSystemModel::homePath() const
{
    return QDir::homePath();
}

bool FileSystemModel::isDirectory(const QString &path) const
{
    return QFileInfo(path).isDir();
}

QString FileSystemModel::rootPath() const
{
    return m_model->rootPath();
}

void FileSystemModel::setRootPath(const QString &path)
{
    QFileInfo info(path);
    QString dir = info.isDir() ? path : info.absolutePath();
    QString currentRoot = m_model->rootPath();

    // First file open is always an exception: navigate to its parent.
    if (!m_hasOpenedFile) {
        m_hasOpenedFile = true;
        // fall through to set root
    } else {
        // If the target directory is already within the current root's subtree,
        // don't change the root path.
        if (dir.startsWith(currentRoot + "/") || dir == currentRoot) {
            return;
        }
    }

    if (m_model->rootPath() != dir) {
        m_model->setRootPath(dir);
        emit rootPathChanged();
    }
}
