#include "Theme.h"

// Tile color palette presets
struct TileColorSet {
    QColor c1, c2, c3, c4;
};

static QMap<QString, TileColorSet> defaultTilePalettes()
{
    QMap<QString, TileColorSet> palettes;
    // Vibrant (Windows 8 style)
    palettes["Vibrant"] = { QColor("#00BCF2"), QColor("#FF8C00"), QColor("#7FBA00"), QColor("#F25022") };
    // Pastel
    palettes["Pastel"] = { QColor("#A8D8EA"), QColor("#FFD3B6"), QColor("#C7CEEA"), QColor("#E8D5B7") };
    // Monochrome
    palettes["Monochrome"] = { QColor("#4A90D9"), QColor("#6C757D"), QColor("#28A745"), QColor("#DC3545") };
    // Neon
    palettes["Neon"] = { QColor("#00FF87"), QColor("#FF00FF"), QColor("#00FFFF"), QColor("#FFFF00") };
    // Earth
    palettes["Earth"] = { QColor("#8B4513"), QColor("#228B22"), QColor("#DAA520"), QColor("#8B0000") };
    return palettes;
}

Theme::Theme(QObject *parent)
    : QObject(parent), m_tilePalette("Vibrant")
{
    registerDefaultThemes();
    applyTheme("Dark");
    applyTilePalette("Vibrant");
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
QString Theme::tilePalette() const { return m_tilePalette; }

void Theme::applyTheme(const QString &name)
{
    if (!m_themes.contains(name))
        return;
    m_current = m_themes.value(name);
    m_currentName = name;
    // Re-apply tile palette colors
    applyTilePalette(m_tilePalette);
}

QStringList Theme::availableThemes() const
{
    return m_themes.keys();
}

void Theme::applyTilePalette(const QString &name)
{
    static QMap<QString, TileColorSet> palettes = defaultTilePalettes();
    if (!palettes.contains(name))
        return;
    TileColorSet set = palettes.value(name);
    m_current.tileColor1 = set.c1;
    m_current.tileColor2 = set.c2;
    m_current.tileColor3 = set.c3;
    m_current.tileColor4 = set.c4;
    m_tilePalette = name;
    emit tilePaletteChanged();
    emit themeChanged();
}

QStringList Theme::availableTilePalettes() const
{
    return defaultTilePalettes().keys();
}

void Theme::registerDefaultThemes()
{
    ThemePalette dark;
    dark.backgroundColor = QColor("#1D1D1D");
    dark.textColor = QColor("#FFFFFF");
    dark.accentColor = QColor("#00BCF2");
    dark.surfaceColor = QColor("#2D2D2D");
    dark.borderColor = QColor("#3C3C3C");
    dark.secondaryTextColor = QColor("#A0A0A0");
    dark.titleBarColor = QColor("#141414");
    dark.tileColor1 = QColor("#00BCF2");
    dark.tileColor2 = QColor("#FF8C00");
    dark.tileColor3 = QColor("#7FBA00");
    dark.tileColor4 = QColor("#F25022");
    dark.successColor = QColor("#7FBA00");
    dark.warningColor = QColor("#FF8C00");
    dark.errorColor = QColor("#F25022");
    m_themes["Dark"] = dark;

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
