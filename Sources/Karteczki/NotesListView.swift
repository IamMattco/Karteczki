import SwiftUI
import AppKit

struct NotesListView: View {
    @EnvironmentObject var store: NotesStore
    @EnvironmentObject var ui: UIState

    private let columns = [GridItem(.flexible(), spacing: 10, alignment: .top),
                           GridItem(.flexible(), spacing: 10, alignment: .top)]

    var body: some View {
        let notes = store.filtered(ui.filter, search: ui.search)

        VStack(spacing: 14) {
            header
            searchField
            GlassSegmented(selection: $ui.filter,
                           options: NoteFilter.allCases,
                           title: { $0.title })

            if notes.isEmpty {
                EmptyState(filter: ui.filter, searching: !ui.search.isEmpty)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                        ForEach(notes) { note in
                            NoteCard(note: note)
                                .onTapGesture { select(note.id) }
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            footer
        }
        .padding(16)
    }

    private var header: some View {
        HStack {
            HStack(spacing: 8) {
                AppBadge(icon: "note.text")
                Text("Karteczki")
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
            }
            Spacer()
            if !ui.isWindow {
                OpenWindowButton()
            }
            GradientPlusButton {
                ui.newItem = ""
                select(store.create())
            }
        }
    }

    /// In the window the editor sits next to the list, so drop the note we leave if it stayed empty
    private func select(_ id: UUID) {
        if let current = ui.selected, current != id { store.removeIfEmpty(current) }
        ui.selected = id
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.white.opacity(0.5))
            TextField("", text: $ui.search)
                .textFieldStyle(.plain)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(.white)
                .placeholder(L10n.searchPlaceholder, when: ui.search.isEmpty)
            if !ui.search.isEmpty {
                Button { ui.search = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                }
                .buttonStyle(.plain)
                .foregroundStyle(Color.white.opacity(0.5))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Capsule().fill(Color.white.opacity(0.07)))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
    }

    private var footer: some View {
        HStack {
            Label(L10n.doneCount(store.count(.done)), systemImage: "checkmark.seal")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.45))
            Spacer()
            SettingsMenu()
                .padding(.trailing, 6)
            Button {
                store.saveNow()
                NSApp.terminate(nil)
            } label: {
                Label(L10n.quit, systemImage: "power")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.white.opacity(0.55))
        }
    }
}

struct NoteCard: View {
    @EnvironmentObject var store: NotesStore
    let note: Note

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(note.displayTitle)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Spacer(minLength: 4)
                if note.pinned {
                    Image(systemName: "pin.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.yellow)
                }
            }

            if note.kind == .text {
                Text(note.body.isEmpty ? L10n.emptyNote : note.body)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.6))
                    .lineLimit(5)
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(note.items.prefix(4)) { item in
                        HStack(spacing: 6) {
                            CheckBox(done: item.done, colors: note.color.colors, size: 14) {
                                store.toggle(item: item.id, in: note.id)
                            }
                            Text(item.text)
                                .strikethrough(item.done)
                                .font(.system(size: 11, design: .rounded))
                                .foregroundStyle(item.done ? Color.white.opacity(0.45) : Color.white)
                                .lineLimit(1)
                        }
                    }
                    if note.items.count > 4 {
                        Text(L10n.more(note.items.count - 4))
                            .font(.system(size: 10, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.45))
                    }
                }
                ProgressBar(value: note.progress, colors: note.color.colors, height: 4)
                Text("\(note.doneCount) / \(note.items.count)")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
            }

            Label(relativeDate(note.updated),
                  systemImage: note.kind == .text ? "text.alignleft" : "checklist")
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.4))
        }
        .padding(11)
        .padding(.top, 2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .top) {
            Rectangle().fill(note.color.gradient).frame(height: 3)
        }
        .glassCard(radius: 14)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .contextMenu {
            Button(note.pinned ? L10n.unpin : L10n.pin) { store.togglePin(note.id) }
            Button(L10n.delete, role: .destructive) { store.delete(note.id) }
        }
    }
}

struct EmptyState: View {
    let filter: NoteFilter
    let searching: Bool

    private var icon: String {
        searching ? "magnifyingglass" : (filter == .done ? "checkmark.seal" : "note.text.badge.plus")
    }
    private var title: String {
        if searching { return L10n.nothingFound }
        return filter == .done ? L10n.nothingDone : L10n.startFirst
    }
    private var subtitle: String {
        if searching { return L10n.tryAnotherWord }
        return filter == .done ? L10n.doneHint : L10n.startHint
    }

    var body: some View {
        VStack(spacing: 10) {
            Spacer()
            Image(systemName: icon)
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(Theme.gradient)
                .shadow(color: Theme.colors[1].opacity(0.5), radius: 12)
            Text(title)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 12, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.55))
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
