import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: NotesStore
    @EnvironmentObject var ui: UIState

    var body: some View {
        ZStack {
            if let id = ui.selected {
                EditorView(id: id)
                    .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                NotesListView()
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .frame(width: 380, height: 590)
        .clipped()
        .background(AnimatedBackground().ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .animation(.spring(response: 0.4, dampingFraction: 0.88), value: ui.selected)
    }
}
