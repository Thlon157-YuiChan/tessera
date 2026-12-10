#pragma once

#include <QObject>
#include <QColor>
#include <QMap>
#include <QString>

struct ThemePalette {
    QColor backgroundColor;
    QColor textColor;
    QColor accentColor;
    QColor surfaceColor;
    QColor borderColor;
    QColor secondaryTextColor;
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

public:
    explicit Theme(QObject *parent = nullptr);

    QString themeName() const;
    QColor backgroundColor() const;
    QColor textColor() const;
    QColor accentColor() const;
    QColor surfaceColor() const;
    QColor borderColor() const;
    QColor secondaryTextColor() const;

    Q_INVOKABLE void applyTheme(const QString &name);
    Q_INVOKABLE QStringList availableThemes() const;

signals:
    void themeChanged();

private:
    void registerDefaultThemes();
    ThemePalette m_current;
    QString m_currentName;
    QMap<QString, ThemePalette> m_themes;
};
