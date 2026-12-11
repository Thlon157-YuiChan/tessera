#include "FileManager.h"

#include <QFile>
#include <QFileDialog>
#include <QTextStream>

FileManager::FileManager(QObject *parent)
    : QObject(parent)
{
}

QString FileManager::readFile(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        m_lastReadOk = false;
        emit operationCompleted();
        return QString();
    }
    QTextStream in(&file);
    in.setEncoding(QStringConverter::Utf8);
    QString content = in.readAll();
    file.close();
    m_lastReadOk = true;
    emit operationCompleted();
    return content;
}

bool FileManager::writeFile(const QString &path, const QString &content)
{
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return false;
    }
    QTextStream out(&file);
    out.setEncoding(QStringConverter::Utf8);
    out << content;
    file.close();
    return true;
}

QString FileManager::openDialog()
{
    return QFileDialog::getOpenFileName(nullptr, QObject::tr("Open File"));
}

QString FileManager::openDirectoryDialog()
{
    return QFileDialog::getExistingDirectory(nullptr, QObject::tr("Open Directory"));
}

QString FileManager::saveDialog(const QString &defaultName)
{
    return QFileDialog::getSaveFileName(nullptr, QObject::tr("Save File"), defaultName);
}
