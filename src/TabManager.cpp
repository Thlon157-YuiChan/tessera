#include "TabManager.h"
#include "Document.h"

TabManager::TabManager(QObject *parent)
    : QObject(parent)
{
    // Home tab is always first
    m_documents.append(nullptr);
    m_hasHomeTab = true;
    m_currentIndex = 0;
}

TabManager::~TabManager()
{
    for (Document *doc : m_documents) {
        if (doc)
            delete doc;
    }
}

Document *TabManager::currentDocument() const
{
    if (m_currentIndex > 0 && m_currentIndex < m_documents.size())
        return m_documents[m_currentIndex];
    return nullptr;
}

Document *TabManager::documentAt(int index) const
{
    if (index > 0 && index < m_documents.size())
        return m_documents[index];
    return nullptr;
}

bool TabManager::isHomeTab() const
{
    return m_currentIndex == 0;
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
    // Home tab
    titles.append("Home");
    for (int i = 1; i < m_documents.size(); i++) {
        Document *doc = m_documents[i];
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

void TabManager::newTab(bool directoryMode)
{
    Document *doc = new Document(this);
    connectDocument(doc);
    m_documents.append(doc);
    m_currentIndex = m_documents.size() - 1;
    setDirectoryMode(directoryMode);
    emit tabsChanged();
    emit currentIndexChanged();
    emit textChanged();
    emit filePathChanged();
    emit modifiedChanged();
}

void TabManager::closeTab(int index)
{
    // Can't close home tab
    if (index <= 0 || index >= m_documents.size())
        return;
    Document *doc = m_documents[index];
    disconnectDocument(doc);
    m_documents.remove(index);
    delete doc;

    if (m_currentIndex >= m_documents.size())
        m_currentIndex = m_documents.size() - 1;
    else if (m_currentIndex > index)
        m_currentIndex--;

    if (m_currentIndex < 0)
        m_currentIndex = 0;

    emit tabsChanged();
    emit currentIndexChanged();
    emit textChanged();
    emit filePathChanged();
    emit modifiedChanged();
}

void TabManager::closeCurrentTab()
{
    closeTab(m_currentIndex);
}

void TabManager::clearCurrent()
{
    Document *doc = currentDocument();
    if (doc)
        doc->clear();
}

int TabManager::findTabByPath(const QString &path) const
{
    if (path.isEmpty())
        return -1;
    for (int i = 1; i < m_documents.size(); i++) {  // skip home tab (0)
        Document *doc = m_documents[i];
        if (doc && doc->filePath() == path)
            return i;
    }
    return -1;
}

bool TabManager::directoryMode() const
{
    return m_directoryMode;
}

void TabManager::setDirectoryMode(bool mode)
{
    if (m_directoryMode != mode) {
        m_directoryMode = mode;
        emit directoryModeChanged();
    }
}

void TabManager::connectDocument(Document *doc)
{
    connect(doc, &Document::textChanged, this, &TabManager::textChanged);
    connect(doc, &Document::filePathChanged, this, [this]() {
        emit filePathChanged();
        emit tabsChanged();
    });
    connect(doc, &Document::modifiedChanged, this, [this]() {
        emit modifiedChanged();
        emit tabsChanged();
    });
}

void TabManager::disconnectDocument(Document *doc)
{
    disconnect(doc, nullptr, this, nullptr);
}
