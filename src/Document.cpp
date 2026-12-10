#include "Document.h"

Document::Document(QObject *parent)
    : QObject(parent)
{
}

QString Document::text() const
{
    return m_text;
}

void Document::setText(const QString &text)
{
    if (m_text == text)
        return;
    m_text = text;
    emit textChanged();
}

QString Document::filePath() const
{
    return m_filePath;
}

void Document::setFilePath(const QString &path)
{
    if (m_filePath == path)
        return;
    m_filePath = path;
    emit filePathChanged();
}

bool Document::modified() const
{
    return m_modified;
}

void Document::setModified(bool modified)
{
    if (m_modified == modified)
        return;
    m_modified = modified;
    emit modifiedChanged();
}

void Document::clear()
{
    setText(QString());
    setFilePath(QString());
    setModified(false);
}
