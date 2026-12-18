import Foundation
import SwiftUI

/// Notes saved to ~/Library/Application Support/Karteczki/notes.json
final class NotesStore: ObservableObject {
    static let shared = NotesStore()

    @Published var notes: [Note] = [] {
        didSet { scheduleSave() }
    }

    /// Last deleted note, kept for a few seconds so the delete can be undone
    @Published private(set) var recentlyDeleted: Note?
    private var deletedIndex = 0
    private var undoWork: DispatchWorkItem?

    private var saveWork: DispatchWorkItem?

    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Karteczki", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("notes.json")
    }()

    private init() {
        if let data = try? Data(contentsOf: fileURL) {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            notes = (try? decoder.decode([Note].self, from: data)) ?? []
        }
    }

    // MARK: - Saving

    private func scheduleSave() {
        saveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.saveNow() }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: work)
    }

    func saveNow() {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(notes) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }

    // MARK: - Operations

    func binding(for id: UUID) -> Binding<Note> {
        Binding(
            get: { [weak self] in self?.notes.first { $0.id == id } ?? Note() },
            set: { [weak self] newValue in
                guard let self = self,
                      let i = self.notes.firstIndex(where: { $0.id == id }) else { return }
                var note = newValue
                if note != self.notes[i] {
                    note.updated = Date()
                    self.notes[i] = note
                }
            }
        )
    }

    func create() -> UUID {
        let note = Note()
        notes.insert(note, at: 0)
        return note.id
    }

    func delete(_ id: UUID) {
        guard let i = notes.firstIndex(where: { $0.id == id }) else { return }
        let note = notes.remove(at: i)
        guard !note.isEmpty else { return } // nothing worth restoring

        recentlyDeleted = note
        deletedIndex = i
        undoWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.recentlyDeleted = nil }
        undoWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 6, execute: work)
    }

    func undoDelete() {
        guard let note = recentlyDeleted else { return }
        notes.insert(note, at: min(deletedIndex, notes.count))
        dismissUndo()
    }

    func dismissUndo() {
        undoWork?.cancel()
        recentlyDeleted = nil
    }

    func removeIfEmpty(_ id: UUID) {
        if let note = notes.first(where: { $0.id == id }), note.isEmpty { delete(id) }
    }

    func togglePin(_ id: UUID) {
        guard let i = notes.firstIndex(where: { $0.id == id }) else { return }
        notes[i].pinned.toggle()
    }

    func toggle(item: UUID, in noteID: UUID) {
        guard let i = notes.firstIndex(where: { $0.id == noteID }),
              let j = notes[i].items.firstIndex(where: { $0.id == item }) else { return }
        notes[i].items[j].done.toggle()
        notes[i].updated = Date()
    }

    // MARK: - Filtering

    private func matches(_ n: Note, _ filter: NoteFilter) -> Bool {
        switch filter {
        case .all:   return !n.isComplete
        case .text:  return n.kind == .text
        case .lists: return n.kind == .checklist && !n.isComplete
        case .done:  return n.isComplete   // finished lists = archive
        }
    }

    func count(_ filter: NoteFilter) -> Int {
        notes.filter { matches($0, filter) }.count
    }

    func filtered(_ filter: NoteFilter, search: String) -> [Note] {
        let q = search.trimmingCharacters(in: .whitespaces).lowercased()
        return notes
            .filter { n in
                guard matches(n, filter) else { return false }
                if q.isEmpty { return true }
                return n.title.lowercased().contains(q)
                    || n.body.lowercased().contains(q)
                    || n.items.contains { $0.text.lowercased().contains(q) }
            }
            .sorted { a, b in
                a.pinned != b.pinned ? a.pinned : a.created > b.created
            }
    }
}
