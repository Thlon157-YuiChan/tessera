#pragma once

#include <QSyntaxHighlighter>
#include <QTextCharFormat>
#include <QRegularExpression>

class SyntaxHighlighter : public QSyntaxHighlighter
{
    Q_OBJECT
    Q_PROPERTY(QString language READ language WRITE setLanguage NOTIFY languageChanged)
public:
    explicit SyntaxHighlighter(QObject *parent = nullptr);
    explicit SyntaxHighlighter(QTextDocument *parent);

    Q_INVOKABLE void setDocument(QTextDocument *document);

    QString language() const;
    void setLanguage(const QString &lang);

protected:
    void highlightBlock(const QString &text) override;

signals:
    void languageChanged();

private:
    void setupRules();
    struct HighlightRule {
        QRegularExpression pattern;
        QTextCharFormat format;
    };
    QVector<HighlightRule> m_rules;
    QString m_language;
};
