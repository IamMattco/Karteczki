# Karteczki

<img width="376" height="587" alt="image" src="https://github.com/user-attachments/assets/0681b71c-e142-4024-a894-ae2e4057ebb9" />


Colorful notes and checklists in the macOS menu bar. SwiftUI, no dependencies.
("Karteczki" is Polish for "little notes".)

- Menu bar icon → a panel of colorful note cards
- Window button in the panel opens a bigger window: notes on the left, the open note on the right. While it is open, Karteczki shows in the Dock and in ⌘Tab
- A note is either **text** or a **checklist**; switch in the editor and text lines turn into items and back
- Tick items right from the list, with a progress bar
- 5 colors, pinning, search
- Finished checklists move to the **Done** tab on their own
- Right-click a note: Pin / Delete
- **⌥⌘K** from any app opens the panel with a new note, cursor in the title
- Deleted by mistake? Click **Undo** in the bar that shows up for a few seconds (or press ⌘Z)
- English and Polish, following the system language
- Autosaves to `~/Library/Application Support/Karteczki/notes.json`, the app itself makes no network calls
- Optional iCloud Drive storage to share notes between Macs (see below)

## Requirements

macOS 13 (Ventura) or later, with Xcode or just the Command Line Tools (`xcode-select --install`).

## Download

Grab `Karteczki.zip` from the [latest release](https://github.com/IamMattco/Karteczki/releases/latest), unzip, move `Karteczki.app` to Applications. It works on Apple Silicon and Intel.

The app is not notarized by Apple (that needs a paid developer account), so the first launch is blocked. Either right-click the app → **Open** → **Open**, or go to System Settings → Privacy & Security → **Open Anyway**. In Terminal the same thing is:

```bash
xattr -dr com.apple.quarantine /Applications/Karteczki.app
```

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

## Notes on several Macs (iCloud Drive)

Gear icon at the bottom of the panel → **Keep notes in iCloud Drive**. The notes move to `iCloud Drive/Karteczki/notes.json`; turn it on on each Mac. Notes already in iCloud Drive are merged with the ones on this Mac, nothing is lost. The first time, macOS may ask whether Karteczki can access iCloud Drive: allow it.

How syncing works: iCloud Drive copies the file, Karteczki checks it every few seconds and picks up changes from the other Mac. If the same note is edited on both, the later edit wins. Avoid editing on two Macs while one of them is offline: iCloud may then keep a second copy (`notes 2.json`) instead of merging. Turning the option off copies the current notes back to the local folder.

Gear → **Show notes file in Finder** shows where the file is right now.

## Releases

Push a tag and GitHub Actions builds a universal `Karteczki.app` and attaches it to a release:

```bash
git tag v1.1.0 && git push origin v1.1.0
```

Locally: `VERSION=1.1.0 UNIVERSAL=1 ./build-app.sh`.

## Customizing

Texts and languages live in `Sources/Karteczki/L10n.swift`. To try the other language without changing system settings:

```bash
swift run Karteczki -AppleLanguages '(en)'
```

## License

[MIT](LICENSE)
