# AGENTS.md — Tessera

## Project Overview

Tessera is a lightweight text editor implementing the Metro (Modern UI) design language.
Target OS: Linux (GNOME/KDE, Wayland-compatible). Built with C++17 + Qt 6 (QML hybrid).

Core design principles (upper-level norms for all requirements):
1. Flat — no rounded corners, shadows, or gradients
2. Typography-first — Light weight + large text
3. Content-first — minimal decoration, whitespace defines structure
4. Motion speaks — short smooth transitions (0.2–0.3s, ease-out)

## Build & Run

```bash
cmake -B build -S .
cmake --build build
./build/tessera
```

Run tests:
```bash
ctest --test-dir build
```

Run with offscreen platform (headless/CI):
```bash
QT_QPA_PLATFORM=offscreen ./build/tessera
```

Dependencies: Qt 6 (Core, Gui, Quick, Widgets, Test), CMake ≥ 3.16, GCC/Clang.

## Directory Structure

```
tessera/
├── CMakeLists.txt
├── SPEC.md              # Requirements spec (Japanese)
├── AGENTS.md            # This file
├── src/
│   ├── main.cpp              # Entry point, QML engine setup
│   ├── Document.h/.cpp       # Single editor state (text, filePath, modified)
│   ├── TabManager.h/.cpp     # Multiple tab management, delegates to current doc
│   ├── Theme.h/.cpp          # Centralized design tokens (colors)
│   ├── FileManager.h/.cpp    # File I/O + native dialogs
│   ├── RecentFiles.h/.cpp    # Persisted recent file list (QSettings)
│   ├── SyntaxHighlighter.h/.cpp  # QSyntaxHighlighter (C++, QML, Python)
│   └── FileSystemModel.h/.cpp    # QFileSystemModel wrapper for directory tree
├── qml/
│   ├── main.qml         # ApplicationWindow + StackView transitions
│   ├── StartScreen.qml  # Tile grid menu
│   ├── EditorScreen.qml # TextArea + file name + buttons
│   ├── TitleBar.qml     # Minimal (system decorations used)
│   └── components/
│       └── Tile.qml     # Start screen tile component
├── resources/
│   └── resources.qrc    # Qt resource file
└── tests/
    ├── test_document.cpp
    └── test_theme.cpp
```

## Architecture

- **QML is stateless.** All state lives in C++ (`Document`, `Theme`). QML binds to C++ via `Q_PROPERTY` and signals.
- **`TabManager`** is exposed as `document` context property. It manages multiple `Document` instances and delegates text/filePath/modified to the current tab. QML uses `document.xxx` as before.
- **`Document`** holds text content, file path, modified flag for a single tab.
- **`Theme`** holds all color tokens as `Q_PROPERTY`. Theme switching calls `applyTheme(name)`, which replaces the entire palette. No bool toggle — any number of themes can be registered in `m_themes` map. Exposed as `theme`.
- **`FileManager`** handles file read/write and native `QFileDialog`. Exposed as `fileManager`.
- Screen transitions use `StackView` with 250ms horizontal slide (EaseOutCubic).

## Key Conventions

- **Colors**: Must go through `Theme` tokens. No hardcoded colors in QML (except none — always `theme.xxx`).
- **Fonts**: UI uses "M PLUS 1" (Light weight), code uses "M PLUS 1 Code" (Light). Fallback: Noto Sans. Bold is forbidden.
- **No rounded corners**: `radius: 0` everywhere. No shadows, gradients.
- **Animation**: Only 250ms transitions and 100ms hover color changes. No bounce or long easing.
- **Text sync**: TextArea ↔ Document sync uses `Connections` + guard checks to avoid feedback loops. Do not use direct two-way binding.

## Testing

- Qt Test (`QTest`) for C++ logic. Tests are separate executables per class.
- Add new test files to CMakeLists.txt as separate `add_executable` + `add_test`.
- QML UI is manually verified (no automated UI tests in MVP).

## Important Gotchas

- **qrc paths**: Resources are at repo root (`qml/`, not `resources/qml/`). The qrc uses `../qml/...` relative paths.
- **QML ↔ C++ interop**: QML cannot pass pointers or reference parameters. Use properties (e.g., `lastReadOk`) instead of `bool *ok` out-params.
- **Q_INVOKABLE**: C++ methods called directly from QML (e.g., `document.setText()`) must be marked `Q_INVOKABLE`. Property setters alone are not callable as methods from QML.
- **Font family name**: "M PLUS 1" (with spaces) and "M PLUS 1 Code". Qt resolves via fontconfig.
- **TextArea sync**: Direct `text: document.text` binding breaks on user input. Use the Connections pattern in EditorScreen.qml.
- **Window close**: `allowClose` flag prevents re-triggering close confirmation. Set it before calling `window.close()`.
- **System decorations**: Frameless window now implemented (Phase 2a). Uses startSystemMove/startSystemResize.
- **KDE TabButton**: KDE desktop style TabButton has issues with contentItem. Use custom tab bar implementation instead.
- **QFileSystemModel roles**: `hasChildren` is NOT a role in QFileSystemModel. Use `isDirectory()` check or model method instead of `model.hasChildren` in QML.
- **Theme extensibility**: To add a theme, add an entry to `m_themes` in `Theme::registerDefaultThemes()`. No other changes needed.

## Phase 2 Features (Implemented)

- **Frameless window**: Custom title bar with drag, resize handles, min/max/close. Uses `startSystemMove`/`startSystemResize` for compositor-native behavior.
- **Recent files**: Persisted via QSettings, max 10 entries. Shown in "最近" tile dialog.
- **Search/replace panel**: Ctrl+F, find next/prev, replace/replace-all.
- **Command bar**: Ctrl+/ toggles bottom bar. Commands: theme, save, new, search, close.
- **Syntax highlighting**: C++, QML, Python. Auto-detected from file extension.
- **Tab management**: Multiple files in tabs. Tabs are embedded in the title bar (browser-style). Double-click closes tab. First tab is always "Home" (start screen, cannot be closed).
- **Directory tree**: File explorer sidebar on the right side of the editor. Click files to open in new tab. Uses QFileSystemModel.

## Non-Goals (Do Not Implement)

Code completion (LSP), Git integration, plugins, Markdown preview, cloud sync. See SPEC.md §2.3.
