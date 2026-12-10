#include "SyntaxHighlighter.h"

#include <QColor>

SyntaxHighlighter::SyntaxHighlighter(QObject *parent)
    : QSyntaxHighlighter(parent)
{
    setupRules();
}

SyntaxHighlighter::SyntaxHighlighter(QTextDocument *parent)
    : QSyntaxHighlighter(parent)
{
    setupRules();
}

void SyntaxHighlighter::setDocument(QTextDocument *document)
{
    QSyntaxHighlighter::setDocument(document);
}

QString SyntaxHighlighter::language() const
{
    return m_language;
}

void SyntaxHighlighter::setLanguage(const QString &lang)
{
    if (m_language == lang)
        return;
    m_language = lang;
    setupRules();
    rehighlight();
    emit languageChanged();
}

void SyntaxHighlighter::setupRules()
{
    m_rules.clear();

    QTextCharFormat keywordFormat;
    keywordFormat.setForeground(QColor("#569CD6"));
    keywordFormat.setFontWeight(QFont::Bold);

    QTextCharFormat stringFormat;
    stringFormat.setForeground(QColor("#CE9178"));

    QTextCharFormat commentFormat;
    commentFormat.setForeground(QColor("#6A9955"));
    commentFormat.setFontItalic(true);

    QTextCharFormat numberFormat;
    numberFormat.setForeground(QColor("#B5CEA8"));

    QStringList keywords;

    if (m_language == "cpp" || m_language == "c++") {
        keywords << "if" << "else" << "for" << "while" << "do" << "switch" << "case"
                 << "break" << "continue" << "return" << "class" << "struct" << "enum"
                 << "namespace" << "template" << "typename" << "public" << "private"
                 << "protected" << "virtual" << "override" << "const" << "static"
                 << "void" << "int" << "float" << "double" << "bool" << "char"
                 << "auto" << "nullptr" << "true" << "false" << "new" << "delete"
                 << "include" << "using" << "typename" << "constexpr" << "inline";
    } else if (m_language == "qml") {
        keywords << "import" << "property" << "signal" << "function" << "readonly"
                 << "default" << "required" << "alias" << "id" << "true" << "false"
                 << "null" << "undefined" << "var" << "int" << "real" << "string"
                 << "bool" << "color" << "font" << "url" << "list" << "enum"
                 << "Component" << "Qt" << "console";
    } else if (m_language == "python") {
        keywords << "def" << "class" << "if" << "elif" << "else" << "for" << "while"
                 << "return" << "import" << "from" << "as" << "try" << "except"
                 << "finally" << "with" << "pass" << "break" << "continue" << "and"
                 << "or" << "not" << "in" << "is" << "lambda" << "yield" << "True"
                 << "False" << "None" << "self" << "async" << "await";
    }

    for (const QString &kw : keywords) {
        HighlightRule rule;
        rule.pattern = QRegularExpression("\\b" + kw + "\\b");
        rule.format = keywordFormat;
        m_rules.append(rule);
    }

    // Strings (double and single quotes)
    HighlightRule strRule;
    strRule.pattern = QRegularExpression("\"[^\"]*\"");
    strRule.format = stringFormat;
    m_rules.append(strRule);

    HighlightRule strRule2;
    strRule2.pattern = QRegularExpression("'[^']*'");
    strRule2.format = stringFormat;
    m_rules.append(strRule2);

    // Numbers
    HighlightRule numRule;
    numRule.pattern = QRegularExpression("\\b[0-9]+\\.?[0-9]*\\b");
    numRule.format = numberFormat;
    m_rules.append(numRule);

    // Comments
    if (m_language == "python") {
        HighlightRule cRule;
        cRule.pattern = QRegularExpression("#[^\\n]*");
        cRule.format = commentFormat;
        m_rules.append(cRule);
    } else {
        // C-style single line comments
        HighlightRule cRule;
        cRule.pattern = QRegularExpression("//[^\\n]*");
        cRule.format = commentFormat;
        m_rules.append(cRule);

        // C-style multi-line comments
        // (handled separately in highlightBlock for state tracking)
    }
}

void SyntaxHighlighter::highlightBlock(const QString &text)
{
    for (const HighlightRule &rule : m_rules) {
        QRegularExpressionMatchIterator it = rule.pattern.globalMatch(text);
        while (it.hasNext()) {
            QRegularExpressionMatch match = it.next();
            setFormat(match.capturedStart(), match.capturedLength(), rule.format);
        }
    }

    // Multi-line comments for C/C++/QML
    if (m_language != "python") {
        QTextCharFormat commentFormat;
        commentFormat.setForeground(QColor("#6A9955"));
        commentFormat.setFontItalic(true);

        int startIndex = 0;
        if (previousBlockState() != 1)
            startIndex = text.indexOf("/*");

        while (startIndex >= 0) {
            int endIndex = text.indexOf("*/", startIndex + 2);
            int commentLength;
            if (endIndex == -1) {
                setCurrentBlockState(1);
                commentLength = text.length() - startIndex;
            } else {
                commentLength = endIndex - startIndex + 2;
            }
            setFormat(startIndex, commentLength, commentFormat);
            startIndex = text.indexOf("/*", startIndex + commentLength);
        }
    }
}
