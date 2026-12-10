#include "TabManager.h"
#include "Document.h"

TabManager::TabManager(QObject *parent)
    : QObject(parent)
{
    newTab();
}

TabManager::~TabManager()
{
    for (Document *doc : m_documents)
        delete doc;
}

Document *TabManager::currentDocument() const
{
    if (m_currentIndex >= 0 && m_currentIndex < m_documents.size())
        return m_documents[m_currentIndex];
    return nullptr;
}

Document *TabManager::documentAt(int index) const
{
    if (index >= 0 && index < m_documents.size())
        return m_documents[index];
    return nullptr;
}

QString TabManager::text() const
{
    Document *doc = currentDocument();
    return doc ? doc->text() : QString();
}

void TabManager::setText(const QString &text)
{
    Document *doc = currentDocument();
    if (doc)
        doc->setText(text);
}

QString TabManager::filePath() const
{
    Document *doc = currentDocument();
    return doc ? doc->filePath() : QString();
}

void TabManager::setFilePath(const QString &path)
{
    Document *doc = currentDocument();
    if (doc)
        doc->setFilePath(path);
}

bool TabManager::modified() const
{
    Document *doc = currentDocument();
    return doc ? doc->modified() : false;
}

void TabManager::setModified(bool modified)
{
    Document *doc = currentDocument();
    if (doc)
        doc->setModified(modified);
}

int TabManager::currentIndex() const
{
    return m_currentIndex;
}

void TabManager::setCurrentIndex(int index)
{
    if (index < 0 || index >= m_documents.size() || index == m_currentIndex)
        return;
    m_currentIndex = index;
    emit currentIndexChanged();
    emit textChanged();
    emit filePathChanged();
    emit modifiedChanged();
    emit tabsChanged();
}

int TabManager::tabCount() const
{
    return m_documents.size();
}

QStringList TabManager::tabTitles() const
{
    QStringList titles;
    for (Document *doc : m_documents) {
        QString t = doc->filePath();
        if (t.isEmpty())
            t = "Untitled";
        else
            t = t.split('/').last();
        if (doc->modified())
            t += " *";
        titles.append(t);
    }
    return titles;
}

void TabManager::newTab()
{
    Document *doc = new Document(this);
    connectDocument(doc);
    m_documents.append(doc);
    int newIndex = m_documents.size() - 1;
    if (m_currentIndex < 0)
        m_currentIndex = 0;
    else
        m_currentIndex = newIndex;
    emit tabsChanged();
    emit currentIndexChanged();
    emit textChanged();
    emit filePathChanged();
    emit modifiedChanged();
}

void TabManager::closeTab(int index)
{
    if (index < 0 || index >= m_documents.size())
        return;
    if (m_documents.size() == 1) {
        // Don't close last tab, just clear it
        m_documents[0]->clear();
        emit tabsChanged();
        emit textChanged();
        emit filePathChanged();
        emit modifiedChanged();
        return;
    }
    Document *doc = m_documents[index];
    disconnectDocument(doc);
    m_documents.remove(index);
    delete doc;

    if (m_currentIndex >= m_documents.size())
        m_currentIndex = m_documents.size() - 1;
    else if (m_currentIndex > index)
        m_currentIndex--;

    emit tabsChanged();
    emit currentIndexChanged();
    emit textChanged();
    emit filePathChanged();
    emit modifiedChanged();
}

void TabManager::clearCurrent()
{
    Document *doc = currentDocument();
    if (doc)
        doc->clear();
}

void TabManager::closeCurrentTab()
{
    closeTab(m_currentIndex);
}

void TabManager::connectDocument(Document *doc)
{
    connect(doc, &Document::textChanged, this, &TabManager::textChanged);
    connect(doc, &Document::filePathChanged, this, &TabManager::filePathChanged);
    connect(doc, &Document::modifiedChanged, this, &TabManager::modifiedChanged);
}

void TabManager::disconnectDocument(Document *doc)
{
    disconnect(doc, nullptr, this, nullptr);
}
