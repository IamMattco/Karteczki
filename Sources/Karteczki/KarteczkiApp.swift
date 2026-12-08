import SwiftUI
import AppKit

@main
struct KarteczkiApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store = NotesStore.shared
    @StateObject private var ui = UIState()

    var body: some Scene {
        MenuBarExtra("Karteczki", systemImage: "note.text") {
            RootView()
                .environmentObject(store)
                .environmentObject(ui)
        }
        .menuBarExtraStyle(.window)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory) // no Dock icon
    }

    func applicationWillTerminate(_ notification: Notification) {
        NotesStore.shared.saveNow()
    }
}

/// UI state (no @State, so it also builds with just the Command Line Tools)
final class UIState: ObservableObject {
    @Published var selected: UUID?
    @Published var filter: NoteFilter = .all
    @Published var search = ""
    @Published var newItem = ""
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
