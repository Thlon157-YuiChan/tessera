#include "Theme.h"

Theme::Theme(QObject *parent)
    : QObject(parent)
{
    registerDefaultThemes();
    applyTheme("Dark");
}

QString Theme::themeName() const { return m_currentName; }
QColor Theme::backgroundColor() const { return m_current.backgroundColor; }
QColor Theme::textColor() const { return m_current.textColor; }
QColor Theme::accentColor() const { return m_current.accentColor; }
QColor Theme::surfaceColor() const { return m_current.surfaceColor; }
QColor Theme::borderColor() const { return m_current.borderColor; }
QColor Theme::secondaryTextColor() const { return m_current.secondaryTextColor; }
QColor Theme::titleBarColor() const { return m_current.titleBarColor; }
QColor Theme::tileColor1() const { return m_current.tileColor1; }
QColor Theme::tileColor2() const { return m_current.tileColor2; }
QColor Theme::tileColor3() const { return m_current.tileColor3; }
QColor Theme::tileColor4() const { return m_current.tileColor4; }
QColor Theme::successColor() const { return m_current.successColor; }
QColor Theme::warningColor() const { return m_current.warningColor; }
QColor Theme::errorColor() const { return m_current.errorColor; }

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
    // Dark theme (Windows 8 Metro style)
    ThemePalette dark;
    dark.backgroundColor = QColor("#1D1D1D");
    dark.textColor = QColor("#FFFFFF");
    dark.accentColor = QColor("#00BCF2");
    dark.surfaceColor = QColor("#2D2D2D");
    dark.borderColor = QColor("#3C3C3C");
    dark.secondaryTextColor = QColor("#A0A0A0");
    dark.titleBarColor = QColor("#141414");
    dark.tileColor1 = QColor("#00BCF2");   // cyan
    dark.tileColor2 = QColor("#FF8C00");   // orange
    dark.tileColor3 = QColor("#7FBA00");   // green
    dark.tileColor4 = QColor("#F25022");   // red
    dark.successColor = QColor("#7FBA00");
    dark.warningColor = QColor("#FF8C00");
    dark.errorColor = QColor("#F25022");
    m_themes["Dark"] = dark;

    // Light theme
    ThemePalette light;
    light.backgroundColor = QColor("#FFFFFF");
    light.textColor = QColor("#1D1D1D");
    light.accentColor = QColor("#00BCF2");
    light.surfaceColor = QColor("#F2F2F2");
    light.borderColor = QColor("#D0D0D0");
    light.secondaryTextColor = QColor("#606060");
    light.titleBarColor = QColor("#E8E8E8");
    light.tileColor1 = QColor("#00BCF2");
    light.tileColor2 = QColor("#FF8C00");
    light.tileColor3 = QColor("#7FBA00");
    light.tileColor4 = QColor("#F25022");
    light.successColor = QColor("#7FBA00");
    light.warningColor = QColor("#FF8C00");
    light.errorColor = QColor("#F25022");
    m_themes["Light"] = light;
}
