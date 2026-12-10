#include <QtTest>
#include "Theme.h"

class TestTheme : public QObject
{
    Q_OBJECT
private slots:
    void testDefaultTheme();
    void testSwitchTheme();
    void testUnknownTheme();
};

void TestTheme::testDefaultTheme()
{
    Theme theme;
    QCOMPARE(theme.themeName(), QString("Dark"));
}

void TestTheme::testSwitchTheme()
{
    Theme theme;
    theme.applyTheme("Light");
    QCOMPARE(theme.themeName(), QString("Light"));
    theme.applyTheme("Dark");
    QCOMPARE(theme.themeName(), QString("Dark"));
}

void TestTheme::testUnknownTheme()
{
    Theme theme;
    theme.applyTheme("NonExistent");
    QCOMPARE(theme.themeName(), QString("Dark"));  // unchanged
}

QTEST_MAIN(TestTheme)
#include "test_theme.moc"
