import SwiftUI
import AppKit
import Carbon.HIToolbox

@main
struct KarteczkiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = NotesStore.shared
    @StateObject private var ui = UIState.shared

    var body: some Scene {
        MenuBarExtra("Karteczki", systemImage: "note.text") {
            RootView()
                .environmentObject(store)
                .environmentObject(ui)
        }
        .menuBarExtraStyle(.window)

        Window("Karteczki", id: MainWindow.id) {
            MainWindowView()
                .environmentObject(store)
                .environmentObject(UIState.window)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1000, height: 680)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var newNoteHotKey: HotKey?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory) // no Dock icon

        // Option+Command+K: open the panel with a new note, from any app
        newNoteHotKey = HotKey(keyCode: kVK_ANSI_K, modifiers: optionKey | cmdKey) {
            QuickNote.create()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        NotesStore.shared.saveNow()
    }
}

enum QuickNote {
    static func create() {
        let store = NotesStore.shared
        let ui = UIState.shared
        // Reuse an untouched new note instead of piling up empty ones
        if let id = ui.selected, store.notes.first(where: { $0.id == id })?.isEmpty == true {
            // keep it
        } else {
            if let id = ui.selected { store.removeIfEmpty(id) }
            ui.newItem = ""
            ui.selected = store.create()
        }
        MenuBarPanel.open()
        ui.focusTitle += 1
    }
}

/// UI state (no @State, so it also builds with just the Command Line Tools)
final class UIState: ObservableObject {
    static let shared = UIState()                    // menu bar panel
    static let window = UIState(isWindow: true)      // big window

    let isWindow: Bool
    init(isWindow: Bool = false) { self.isWindow = isWindow }

    @Published var selected: UUID?
    @Published var filter: NoteFilter = .all
    @Published var search = ""
    @Published var newItem = ""
    /// Bumped to move the cursor to the open note's title
    @Published var focusTitle = 0
}

enum NoteFilter: CaseIterable, Identifiable {
    case all, text, lists, done
    var id: Self { self }

    var title: String {
        switch self {
        case .all: return L10n.all
        case .text: return L10n.notes
        case .lists: return L10n.lists
        case .done: return L10n.done
        }
    }
}
