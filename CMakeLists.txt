cmake_minimum_required(VERSION 3.16)
project(tessera VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Core Gui Quick Widgets Test)

# Main executable
add_executable(tessera
    src/main.cpp
    src/Document.cpp
    src/TabManager.cpp
    src/FileSystemModel.cpp
    src/Theme.cpp
    src/FileManager.cpp
    src/RecentFiles.cpp
    src/SyntaxHighlighter.cpp
    resources/resources.qrc
)

target_include_directories(tessera PRIVATE src)

target_link_libraries(tessera PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::Widgets
)

# Tests
enable_testing()

add_executable(test_document
    tests/test_document.cpp
    src/Document.cpp
    src/TabManager.cpp
)
target_include_directories(test_document PRIVATE src)
target_link_libraries(test_document PRIVATE Qt6::Core Qt6::Test)
add_test(NAME test_document COMMAND test_document)

add_executable(test_theme
    tests/test_theme.cpp
    src/Theme.cpp
)
target_include_directories(test_theme PRIVATE src)
target_link_libraries(test_theme PRIVATE Qt6::Core Qt6::Gui Qt6::Test)
add_test(NAME test_theme COMMAND test_theme)

add_executable(test_filemanager
    tests/test_filemanager.cpp
    src/FileManager.cpp
)
target_include_directories(test_filemanager PRIVATE src)
target_link_libraries(test_filemanager PRIVATE Qt6::Core Qt6::Gui Qt6::Widgets Qt6::Test)
add_test(NAME test_filemanager COMMAND test_filemanager)
