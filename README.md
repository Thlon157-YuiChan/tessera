# Tessera

A lightweight text editor implementing the Metro (Modern UI) design language.

Target OS: Linux (GNOME/KDE, Wayland-compatible). Built with C++17 + Qt 6 (QML hybrid).

## Design Principles

1. **Flat** — no rounded corners, shadows, or gradients
2. **Typography-first** — Light weight + large text
3. **Content-first** — minimal decoration, whitespace defines structure
4. **Motion speaks** — short smooth transitions (0.2–0.3s, ease-out)

## Features

### MVP
- Frameless window with custom title bar (drag, resize, min/max/close)
- Start screen with colorful tile menu
- Editor screen with syntax-aware text editing
- File operations: new, open, save, save-as
- Unsaved change confirmation on close
- Light / Dark theme switching

### Phase 2
- Recent files list (persisted via QSettings)
- Search and replace panel (Ctrl+F)
- Command bar (Ctrl+/)
- Syntax highlighting (C++, QML, Python)
- Tab management (multiple files, embedded in title bar)
- Directory tree explorer (right sidebar)
- Line number gutter
- Keyboard shortcuts (Ctrl+T, Ctrl+W, Ctrl+Q, Ctrl+Tab, Ctrl+H)
- Binary file detection and warning
- Auto-hiding scrollbar on start screen

## Build & Run

### Dependencies

- Qt 6 (Core, Gui, Quick, Widgets, Test)
- CMake ≥ 3.16
- GCC or Clang

### Build

```bash
cmake -B build -S .
cmake --build build
./build/tessera
```

### Run Tests

```bash
ctest --test-dir build
```

### Headless / CI

```bash
QT_QPA_PLATFORM=offscreen ./build/tessera
```

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| Ctrl+T | New tab |
| Ctrl+W | Close current tab |
| Ctrl+Q | Close all tabs (except Home) |
| Ctrl+Tab | Next tab |
| Ctrl+Shift+Tab | Previous tab |
| Ctrl+H | Go to Home tab |
| Ctrl+F | Search panel |
| Ctrl+/ | Command bar |
| PageUp / PageDown | Scroll by page |

## Project Structure

```
tessera/
├── CMakeLists.txt
├── SPEC.md              # Requirements specification (Japanese)
├── AGENTS.md            # Agent development guide
├── src/                 # C++ source
│   ├── main.cpp
│   ├── Document.h/.cpp
│   ├── TabManager.h/.cpp
│   ├── Theme.h/.cpp
│   ├── FileManager.h/.cpp
│   ├── RecentFiles.h/.cpp
│   ├── SyntaxHighlighter.h/.cpp
│   └── FileSystemModel.h/.cpp
├── qml/                 # QML UI
│   ├── main.qml
│   ├── StartScreen.qml
│   ├── EditorScreen.qml
│   ├── TitleBar.qml
│   └── components/Tile.qml
├── resources/
│   └── resources.qrc
└── tests/
    ├── test_document.cpp
    ├── test_filemanager.cpp
    └── test_theme.cpp
```

## License

This project is licensed under the **GNU General Public License v3.0** (GPL-3.0).

See [LICENSE](LICENSE) for the full text.

### Qt Licensing Note

Tessera links against Qt 6, which is licensed under the GNU Lesser General Public License (LGPL v3) and commercial licenses. The application code is GPL-3.0, which is compatible with linking against LGPL libraries. Qt itself remains LGPL-licensed.
