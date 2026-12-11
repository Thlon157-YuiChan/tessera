#pragma once

#include <QObject>
#include <QVector>
#include <QStringList>

class Document;

class TabManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString text READ text WRITE setText NOTIFY textChanged)
    Q_PROPERTY(QString filePath READ filePath WRITE setFilePath NOTIFY filePathChanged)
    Q_PROPERTY(bool modified READ modified WRITE setModified NOTIFY modifiedChanged)
    Q_PROPERTY(int currentIndex READ currentIndex WRITE setCurrentIndex NOTIFY currentIndexChanged)
    Q_PROPERTY(int tabCount READ tabCount NOTIFY tabsChanged)
    Q_PROPERTY(QStringList tabTitles READ tabTitles NOTIFY tabsChanged)
    Q_PROPERTY(bool isHomeTab READ isHomeTab NOTIFY currentIndexChanged)
    Q_PROPERTY(bool directoryMode READ directoryMode WRITE setDirectoryMode NOTIFY directoryModeChanged)

public:
    explicit TabManager(QObject *parent = nullptr);
    ~TabManager();

    QString text() const;
    Q_INVOKABLE void setText(const QString &text);

    QString filePath() const;
    Q_INVOKABLE void setFilePath(const QString &path);

    bool modified() const;
    Q_INVOKABLE void setModified(bool modified);

    int currentIndex() const;
    Q_INVOKABLE void setCurrentIndex(int index);

    int tabCount() const;
    QStringList tabTitles() const;
    bool isHomeTab() const;

    Q_INVOKABLE void newTab(bool directoryMode = false);
    Q_INVOKABLE void closeTab(int index);
    Q_INVOKABLE void closeCurrentTab();
    Q_INVOKABLE void clearCurrent();
    Q_INVOKABLE int findTabByPath(const QString &path) const;
    bool directoryMode() const;
    Q_INVOKABLE void setDirectoryMode(bool mode);

    Document *currentDocument() const;
    Document *documentAt(int index) const;

signals:
    void textChanged();
    void filePathChanged();
    void modifiedChanged();
    void currentIndexChanged();
    void tabsChanged();
    void directoryModeChanged();

private:
    void connectDocument(Document *doc);
    void disconnectDocument(Document *doc);
    void ensureHomeTab();
    QVector<Document *> m_documents;
    int m_currentIndex = 0;
    bool m_hasHomeTab = false;
    bool m_directoryMode = false;
};
