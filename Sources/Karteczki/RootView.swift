import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: NotesStore
    @EnvironmentObject var ui: UIState

    var body: some View {
        ZStack {
            if let id = ui.selected, store.notes.contains(where: { $0.id == id }) {
                EditorView(id: id)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                NotesListView()
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .undoBanner(bottomPadding: 44)
        .frame(width: 380, height: 590)
        .clipped()
        .background(AnimatedBackground().ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .animation(.spring(response: 0.4, dampingFraction: 0.88), value: ui.selected)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: store.recentlyDeleted?.id)
    }
}

struct UndoBannerOverlay: ViewModifier {
    @EnvironmentObject var store: NotesStore
    let bottomPadding: CGFloat

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if let note = store.recentlyDeleted {
                UndoBanner(note: note)
                    .frame(maxWidth: 360)
                    .padding(.horizontal, 16)
                    .padding(.bottom, bottomPadding)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }
}

extension View {
    func undoBanner(bottomPadding: CGFloat) -> some View {
        modifier(UndoBannerOverlay(bottomPadding: bottomPadding))
    }
}

/// "Deleted · Undo" bar shown for a few seconds after a delete
struct UndoBanner: View {
    @EnvironmentObject var store: NotesStore
    let note: Note

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "trash")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.7))
            Text(L10n.deleted(note.displayTitle))
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
            Spacer(minLength: 4)
            Button(L10n.undo) { store.undoDelete() }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.gradientH)
                .keyboardShortcut("z", modifiers: .command)
            Button { store.dismissUndo() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 10, weight: .bold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.white.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassCard(radius: 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(red: 0.12, green: 0.08, blue: 0.22).opacity(0.95))
        )
        .shadow(color: .black.opacity(0.4), radius: 12, y: 4)
    }
}
