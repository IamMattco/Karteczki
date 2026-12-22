import SwiftUI
import AppKit

/// Larger window: notes on the left, the open note on the right.
/// Has its own UIState, so the menu bar panel and the window don't fight over the selection.
struct MainWindowView: View {
    @EnvironmentObject var store: NotesStore
    @EnvironmentObject var ui: UIState

    var body: some View {
        HStack(spacing: 0) {
            NotesListView()
                .frame(width: 400)

            Rectangle().fill(Color.white.opacity(0.1)).frame(width: 1)

            Group {
                if let id = ui.selected, store.notes.contains(where: { $0.id == id }) {
                    EditorView(id: id)
                        .id(id)
                        .frame(maxWidth: 720)
                } else {
                    NoNoteSelected()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .undoBanner(bottomPadding: 20)
        .frame(minWidth: 760, minHeight: 500)
        .background(AnimatedBackground().ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: store.recentlyDeleted?.id)
        // While the window is open the app shows in the Dock and in Cmd+Tab
        .onAppear { MainWindow.windowDidOpen() }
        .onDisappear { MainWindow.windowDidClose() }
    }
}

struct NoNoteSelected: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "note.text")
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(Theme.gradient)
                .shadow(color: Theme.colors[1].opacity(0.5), radius: 12)
            Text(L10n.pickNote)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(L10n.pickNoteHint)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.6))
        }
    }
}

enum MainWindow {
    static let id = "main"

    static func windowDidOpen() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    static func windowDidClose() {
        if let id = UIState.window.selected { NotesStore.shared.removeIfEmpty(id) }
        NSApp.setActivationPolicy(.accessory)
    }
}

/// Button in the panel header that opens the big window
struct OpenWindowButton: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject var ui: UIState

    var body: some View {
        CircleIconButton(icon: "macwindow", size: 34) {
            // Carry over the note open in the panel
            if let id = ui.selected { UIState.window.selected = id }
            openWindow(id: MainWindow.id)
            NSApp.activate(ignoringOtherApps: true)
        }
        .help(L10n.openWindow)
    }
}
