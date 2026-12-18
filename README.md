# Karteczki

<img width="376" height="587" alt="image" src="https://github.com/user-attachments/assets/0681b71c-e142-4024-a894-ae2e4057ebb9" />


Colorful notes and checklists in the macOS menu bar. SwiftUI, no dependencies.
("Karteczki" is Polish for "little notes".)

- Menu bar icon → a panel of colorful note cards
- A note is either **text** or a **checklist**; switch in the editor and text lines turn into items and back
- Tick items right from the list, with a progress bar
- 5 colors, pinning, search
- Finished checklists move to the **Done** tab on their own
- Right-click a note: Pin / Delete
- **⌥⌘K** from any app opens the panel with a new note, cursor in the title
- Deleted by mistake? Click **Undo** in the bar that shows up for a few seconds (or press ⌘Z)
- English and Polish, following the system language
- Autosaves to `~/Library/Application Support/Karteczki/notes.json`, no network access

## Requirements

macOS 13 (Ventura) or later, with Xcode or just the Command Line Tools (`xcode-select --install`).

## Build

```bash
git clone https://github.com/IamMattco/Karteczki.git
cd Karteczki
./build-app.sh
mv Karteczki.app /Applications/
open /Applications/Karteczki.app
```

Quick run without building the .app: `swift run`

To start it at login: gear icon at the bottom of the panel → **Open at login** (works for the built .app, not for `swift run`).

## Customizing

Texts and languages live in `Sources/Karteczki/L10n.swift`. To try the other language without changing system settings:

```bash
swift run Karteczki -AppleLanguages '(en)'
```

## License

[MIT](LICENSE)
