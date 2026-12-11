#pragma once

#include <QObject>
#include <QColor>
#include <QMap>
#include <QString>
#include <QVector>

struct ThemePalette {
    QColor backgroundColor;
    QColor textColor;
    QColor accentColor;
    QColor surfaceColor;
    QColor borderColor;
    QColor secondaryTextColor;
    QColor titleBarColor;
    QColor tileColor1;
    QColor tileColor2;
    QColor tileColor3;
    QColor tileColor4;
    QColor successColor;
    QColor warningColor;
    QColor errorColor;
};

class Theme : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString themeName READ themeName NOTIFY themeChanged)
    Q_PROPERTY(QColor backgroundColor READ backgroundColor NOTIFY themeChanged)
    Q_PROPERTY(QColor textColor READ textColor NOTIFY themeChanged)
    Q_PROPERTY(QColor accentColor READ accentColor NOTIFY themeChanged)
    Q_PROPERTY(QColor surfaceColor READ surfaceColor NOTIFY themeChanged)
    Q_PROPERTY(QColor borderColor READ borderColor NOTIFY themeChanged)
    Q_PROPERTY(QColor secondaryTextColor READ secondaryTextColor NOTIFY themeChanged)
    Q_PROPERTY(QColor titleBarColor READ titleBarColor NOTIFY themeChanged)
    Q_PROPERTY(QColor tileColor1 READ tileColor1 NOTIFY themeChanged)
    Q_PROPERTY(QColor tileColor2 READ tileColor2 NOTIFY themeChanged)
    Q_PROPERTY(QColor tileColor3 READ tileColor3 NOTIFY themeChanged)
    Q_PROPERTY(QColor tileColor4 READ tileColor4 NOTIFY themeChanged)
    Q_PROPERTY(QColor successColor READ successColor NOTIFY themeChanged)
    Q_PROPERTY(QColor warningColor READ warningColor NOTIFY themeChanged)
    Q_PROPERTY(QColor errorColor READ errorColor NOTIFY themeChanged)
    Q_PROPERTY(QString tilePalette READ tilePalette NOTIFY tilePaletteChanged)

public:
    explicit Theme(QObject *parent = nullptr);

    QString themeName() const;
    QColor backgroundColor() const;
    QColor textColor() const;
    QColor accentColor() const;
    QColor surfaceColor() const;
    QColor borderColor() const;
    QColor secondaryTextColor() const;
    QColor titleBarColor() const;
    QColor tileColor1() const;
    QColor tileColor2() const;
    QColor tileColor3() const;
    QColor tileColor4() const;
    QColor successColor() const;
    QColor warningColor() const;
    QColor errorColor() const;
    QString tilePalette() const;
    Q_INVOKABLE void applyTilePalette(const QString &name);
    Q_INVOKABLE QStringList availableTilePalettes() const;

    Q_INVOKABLE void applyTheme(const QString &name);
    Q_INVOKABLE QStringList availableThemes() const;

signals:
    void themeChanged();
    void tilePaletteChanged();

private:
    void registerDefaultThemes();
    ThemePalette m_current;
    QString m_currentName;
    QMap<QString, ThemePalette> m_themes;
    QString m_tilePalette;
};
