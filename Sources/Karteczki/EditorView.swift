import SwiftUI

struct EditorView: View {
    @EnvironmentObject var store: NotesStore
    @EnvironmentObject var ui: UIState
    let id: UUID
    @FocusState private var titleFocused: Bool

    var body: some View {
        let note = store.binding(for: id)
        let n = note.wrappedValue

        VStack(alignment: .leading, spacing: 14) {
            // Top bar
            HStack {
                CircleIconButton(icon: "chevron.left", size: 32) { close() }
                Spacer()
                CircleIconButton(icon: n.pinned ? "pin.fill" : "pin", size: 32,
                                 tint: n.pinned ? Color.yellow : Color.white) {
                    note.wrappedValue.pinned.toggle()
                }
                CircleIconButton(icon: "trash", size: 32,
                                 tint: Color(red: 1.0, green: 0.42, blue: 0.54)) {
                    store.delete(id)
                    ui.selected = nil
                }
            }

            TextField("", text: note.title)
                .textFieldStyle(.plain)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .placeholder(L10n.title, when: note.wrappedValue.title.isEmpty)
                .focused($titleFocused)

            // Colors
            HStack(spacing: 12) {
                Text(L10n.color)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
                ForEach(NoteColor.allCases) { c in
                    Circle()
                        .fill(c.gradient)
                        .frame(width: 20, height: 20)
                        .background(
                            Circle()
                                .stroke(Color.white, lineWidth: 2)
                                .frame(width: 28, height: 28)
                                .opacity(n.color == c ? 1 : 0)
                        )
                        .shadow(color: c.colors[0].opacity(n.color == c ? 0.7 : 0), radius: 6)
                        .contentShape(Circle())
                        .onTapGesture { note.wrappedValue.color = c }
                }
            }
            .padding(.leading, 2)

            GlassSegmented(selection: kindBinding(note),
                           options: [NoteKind.text, NoteKind.checklist],
                           title: { $0 == .text ? L10n.text : L10n.checklist },
                           icon: { $0 == .text ? "text.alignleft" : "checklist" })

            if n.kind == .text {
                textEditor(note)
            } else {
                checklist(note)
            }

            Text(L10n.edited(relativeDate(n.updated)))
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.4))
                .frame(maxWidth: .infinity)
        }
        .padding(16)
        .onAppear { if n.isEmpty { focusTitle() } }
        .onChange(of: ui.focusTitle) { _ in focusTitle() }
    }

    /// Delayed a bit: the panel has to become the key window first
    private func focusTitle() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { titleFocused = true }
    }

    // MARK: - Text

    private func textEditor(_ note: Binding<Note>) -> some View {
        TextEditor(text: note.body)
            .font(.system(size: 13, design: .rounded))
            .foregroundColor(.white)
            .scrollContentBackground(.hidden)
            .padding(10)
            .overlay(alignment: .topLeading) {
                if note.wrappedValue.body.isEmpty {
                    Text(L10n.writeSomething)
                        .font(.system(size: 13, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.6))
                        .padding(.leading, 15)
                        .padding(.top, 10)
                        .allowsHitTesting(false)
                }
            }
            .frame(maxHeight: .infinity)
            .glassCard(radius: 14)
    }

    // MARK: - Checklist

    private func checklist(_ note: Binding<Note>) -> some View {
        let n = note.wrappedValue
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L10n.progress).foregroundStyle(Color.white.opacity(0.55))
                Spacer()
                Text("\(L10n.doneOf(n.doneCount, n.items.count)) · \(Int((n.progress * 100).rounded()))%")
                    .foregroundStyle(.white)
            }
            .font(.system(size: 11, weight: .semibold, design: .rounded))

            ProgressBar(value: n.progress, colors: n.color.colors, height: 6)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 9) {
                    ForEach(note.items) { $item in
                        HStack(spacing: 9) {
                            CheckBox(done: item.done, colors: n.color.colors, size: 20) {
                                $item.wrappedValue.done.toggle()
                            }
                            TextField("", text: $item.text)
                                .textFieldStyle(.plain)
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(item.done ? Color.white.opacity(0.45) : Color.white)
                                .placeholder(L10n.item, when: item.text.isEmpty)
                            Button {
                                let itemID = item.id
                                note.wrappedValue.items.removeAll { $0.id == itemID }
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(Color.white.opacity(0.4))
                                    .frame(width: 20, height: 20)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.vertical, 2)
            }

            Rectangle().fill(Color.white.opacity(0.1)).frame(height: 1)

            HStack(spacing: 9) {
                GradientPlusButton(size: 20) { addItem(note) }
                TextField("", text: $ui.newItem)
                    .textFieldStyle(.plain)
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(.white)
                    .placeholder(L10n.addItem, when: ui.newItem.isEmpty)
                    .onSubmit { addItem(note) }
            }
        }
        .padding(12)
        .frame(maxHeight: .infinity, alignment: .top)
        .glassCard(radius: 14)
    }

    // MARK: - Actions

    private func addItem(_ note: Binding<Note>) {
        let text = ui.newItem.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }
        note.wrappedValue.items.append(ChecklistItem(text: text))
        ui.newItem = ""
    }

    private func close() {
        let text = ui.newItem.trimmingCharacters(in: .whitespaces)
        if !text.isEmpty && store.binding(for: id).wrappedValue.kind == .checklist {
            addItem(store.binding(for: id))
        }
        ui.newItem = ""
        store.removeIfEmpty(id)
        ui.selected = nil
    }

    /// Switch the kind and keep the content: text lines ↔ checklist items
    private func kindBinding(_ note: Binding<Note>) -> Binding<NoteKind> {
        Binding(
            get: { note.wrappedValue.kind },
            set: { newKind in
                var n = note.wrappedValue
                guard n.kind != newKind else { return }
                if newKind == .checklist && n.items.isEmpty {
                    let strip = CharacterSet(charactersIn: "•✓-*").union(.whitespaces)
                    n.items = n.body
                        .split(whereSeparator: \.isNewline)
                        .map { String($0).trimmingCharacters(in: strip) }
                        .filter { !$0.isEmpty }
                        .map { ChecklistItem(text: $0) }
                } else if newKind == .text && n.body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    n.body = n.items.map { ($0.done ? "✓ " : "• ") + $0.text }.joined(separator: "\n")
                }
                n.kind = newKind
                note.wrappedValue = n
            }
        )
    }
}
