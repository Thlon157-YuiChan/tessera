#include <QtTest>
#include "Document.h"

class TestDocument : public QObject
{
    Q_OBJECT
private slots:
    void testInitial();
    void testModifiedFlag();
    void testClear();
};

void TestDocument::testInitial()
{
    Document doc;
    QCOMPARE(doc.text(), QString());
    QCOMPARE(doc.filePath(), QString());
    QCOMPARE(doc.modified(), false);
}

void TestDocument::testModifiedFlag()
{
    Document doc;
    doc.setText("hello");
    QCOMPARE(doc.modified(), false);  // setText doesn't auto-set modified
    doc.setModified(true);
    QCOMPARE(doc.modified(), true);
}

void TestDocument::testClear()
{
    Document doc;
    doc.setText("hello");
    doc.setFilePath("/tmp/test.txt");
    doc.setModified(true);
    doc.clear();
    QCOMPARE(doc.text(), QString());
    QCOMPARE(doc.filePath(), QString());
    QCOMPARE(doc.modified(), false);
}

QTEST_MAIN(TestDocument)
#include "test_document.moc"
