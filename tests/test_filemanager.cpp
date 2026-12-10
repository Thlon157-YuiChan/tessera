#include <QtTest>
#include <QTemporaryFile>
#include <QTextStream>
#include "FileManager.h"

class TestFileManager : public QObject
{
    Q_OBJECT
private slots:
    void testWriteAndRead();
    void testReadNonexistent();
};

void TestFileManager::testWriteAndRead()
{
    FileManager fm;
    QTemporaryFile tmp;
    QVERIFY(tmp.open());
    QString path = tmp.fileName();
    tmp.close();

    QVERIFY(fm.writeFile(path, "hello world"));
    QString content = fm.readFile(path);
    QVERIFY(fm.lastReadOk());
    QCOMPARE(content, QString("hello world"));
}

void TestFileManager::testReadNonexistent()
{
    FileManager fm;
    QString content = fm.readFile("/nonexistent/path/file.txt");
    QVERIFY(!fm.lastReadOk());
    QCOMPARE(content, QString());
}

QTEST_MAIN(TestFileManager)
#include "test_filemanager.moc"
