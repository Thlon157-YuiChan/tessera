#include "FileManager.h"

#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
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

bool FileManager::isBinaryFile(const QString &path)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return false;
    // Read first 8KB and check for null bytes or invalid UTF-8
    QByteArray data = file.read(8192);
    file.close();
    if (data.isEmpty())
        return false;
    // Check for null bytes
    if (data.contains('\0'))
        return true;
    // Check for high percentage of non-printable characters
    int nonPrintable = 0;
    for (char c : data) {
        unsigned char uc = static_cast<unsigned char>(c);
        if (uc < 32 && uc != '\n' && uc != '\r' && uc != '\t' && uc != '\f')
            nonPrintable++;
        else if (uc == 127)
            nonPrintable++;
    }
    return (nonPrintable * 100 / data.size()) > 30;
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
