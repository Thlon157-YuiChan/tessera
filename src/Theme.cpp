#include "Theme.h"

Theme::Theme(QObject *parent)
    : QObject(parent)
{
    registerDefaultThemes();
    applyTheme("Dark");
}

QString Theme::themeName() const
{
    return m_currentName;
}

QColor Theme::backgroundColor() const { return m_current.backgroundColor; }
QColor Theme::textColor() const { return m_current.textColor; }
QColor Theme::accentColor() const { return m_current.accentColor; }
QColor Theme::surfaceColor() const { return m_current.surfaceColor; }
QColor Theme::borderColor() const { return m_current.borderColor; }
QColor Theme::secondaryTextColor() const { return m_current.secondaryTextColor; }

void Theme::applyTheme(const QString &name)
{
    if (!m_themes.contains(name))
        return;
    m_current = m_themes.value(name);
    m_currentName = name;
    emit themeChanged();
}

QStringList Theme::availableThemes() const
{
    return m_themes.keys();
}

void Theme::registerDefaultThemes()
{
    ThemePalette dark;
    dark.backgroundColor = QColor("#1E1E1E");
    dark.textColor = QColor("#E0E0E0");
    dark.accentColor = QColor("#0078D4");
    dark.surfaceColor = QColor("#2D2D2D");
    dark.borderColor = QColor("#3C3C3C");
    dark.secondaryTextColor = QColor("#A0A0A0");
    m_themes["Dark"] = dark;

    ThemePalette light;
    light.backgroundColor = QColor("#FFFFFF");
    light.textColor = QColor("#1E1E1E");
    light.accentColor = QColor("#0078D4");
    light.surfaceColor = QColor("#F3F3F3");
    light.borderColor = QColor("#D0D0D0");
    light.secondaryTextColor = QColor("#606060");
    m_themes["Light"] = light;
}
