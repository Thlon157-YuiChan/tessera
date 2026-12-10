#include "RecentFiles.h"

#include <QSettings>

RecentFiles::RecentFiles(QObject *parent)
    : QObject(parent)
{
    load();
}

QStringList RecentFiles::files() const
{
    return m_files;
}

void RecentFiles::add(const QString &path)
{
    if (path.isEmpty())
        return;
    m_files.removeAll(path);
    m_files.prepend(path);
    while (m_files.size() > MaxFiles)
        m_files.removeLast();
    save();
    emit filesChanged();
}

void RecentFiles::remove(const QString &path)
{
    if (m_files.removeAll(path) > 0) {
        save();
        emit filesChanged();
    }
}

void RecentFiles::clear()
{
    if (!m_files.isEmpty()) {
        m_files.clear();
        save();
        emit filesChanged();
    }
}

void RecentFiles::load()
{
    QSettings settings("Tessera", "Tessera");
    m_files = settings.value("recentFiles").toStringList();
}

void RecentFiles::save()
{
    QSettings settings("Tessera", "Tessera");
    settings.setValue("recentFiles", m_files);
}
