import Foundation
import SwiftUI

enum StorageLocation: String {
    case local, iCloud
}

/// Notes saved to notes.json, either in ~/Library/Application Support/Karteczki
/// or in iCloud Drive/Karteczki so several Macs share them.
final class NotesStore: ObservableObject {
    static let shared = NotesStore()

    @Published var notes: [Note] = [] {
        didSet { if !applyingExternal { scheduleSave() } }
    }

    /// Last deleted note, kept for a few seconds so the delete can be undone
    @Published private(set) var recentlyDeleted: Note?
    private var deletedIndex = 0
    private var undoWork: DispatchWorkItem?

    @Published private(set) var location: StorageLocation
    private(set) var fileURL: URL

    private var saveWork: DispatchWorkItem?
    private var hasUnsavedChanges = false
    private var applyingExternal = false
    /// Modification date of the file as we last read or wrote it
    private var lastModified: Date?
    private var watchTimer: Timer?

    // MARK: - Locations

    private static let locationKey = "storageLocation"

    static let iCloudDrive = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Mobile Documents/com~apple~CloudDocs", isDirectory: true)

    static var iCloudAvailable: Bool {
        FileManager.default.fileExists(atPath: iCloudDrive.path)
    }

    private static func url(for location: StorageLocation) -> URL {
        let dir: URL
        switch location {
        case .local:
            dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Karteczki", isDirectory: true)
        case .iCloud:
            dir = iCloudDrive.appendingPathComponent("Karteczki", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("notes.json")
    }

    private init() {
        let saved = StorageLocation(rawValue: UserDefaults.standard.string(forKey: Self.locationKey) ?? "")
        let start: StorageLocation = (saved == .iCloud && Self.iCloudAvailable) ? .iCloud : .local
        location = start
        fileURL = Self.url(for: start)
        if location == .iCloud { requestDownload() }
        notes = Self.load(fileURL) ?? []
        lastModified = modificationDate()
        startWatching()
    }

    /// Moves the notes to another place. Going to iCloud merges with notes already there.
    func setLocation(_ newLocation: StorageLocation) {
        guard newLocation != location else { return }
        if newLocation == .iCloud && !Self.iCloudAvailable { return }
        saveNow()

        location = newLocation
        fileURL = Self.url(for: newLocation)
        UserDefaults.standard.set(newLocation.rawValue, forKey: Self.locationKey)

        if newLocation == .iCloud {
            requestDownload()
            if let remote = Self.load(fileURL) {
                applyExternal(Self.merge(notes, remote))
            }
        }
        lastModified = modificationDate()
        saveNow()
    }

    // MARK: - Files

    private static func load(_ url: URL) -> [Note]? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try? decoder.decode([Note].self, from: data)
    }

    private func modificationDate() -> Date? {
        (try? FileManager.default.attributesOfItem(atPath: fileURL.path))?[.modificationDate] as? Date
    }

    /// iCloud may keep only a placeholder (.notes.json.icloud) until the file is downloaded
    private var isEvicted: Bool {
        let placeholder = fileURL.deletingLastPathComponent()
            .appendingPathComponent(".\(fileURL.lastPathComponent).icloud")
        return !FileManager.default.fileExists(atPath: fileURL.path)
            && FileManager.default.fileExists(atPath: placeholder.path)
    }

    private func requestDownload() {
        try? FileManager.default.startDownloadingUbiquitousItem(at: fileURL)
    }

    /// Union of both lists; for a note present in both, the later edit wins
    private static func merge(_ ours: [Note], _ theirs: [Note]) -> [Note] {
        var result = ours
        for remote in theirs {
            if let i = result.firstIndex(where: { $0.id == remote.id }) {
                if remote.updated > result[i].updated { result[i] = remote }
            } else {
                result.append(remote)
            }
        }
        return result
    }

    /// Replaces the notes with data from the file, without saving it right back
    private func applyExternal(_ newNotes: [Note]) {
        guard newNotes != notes else { return }
        applyingExternal = true
        notes = newNotes
        applyingExternal = false
    }

    // MARK: - Sync with other Macs

    private func startWatching() {
        let timer = Timer(timeInterval: 3, repeats: true) { [weak self] _ in
            self?.checkForExternalChanges()
        }
        RunLoop.main.add(timer, forMode: .common)
        watchTimer = timer
    }

    private func checkForExternalChanges() {
        guard location == .iCloud else { return }
        if isEvicted { requestDownload(); return }
        guard let modified = modificationDate(), modified != lastModified,
              let remote = Self.load(fileURL) else { return } // missing or half-synced: try again later
        lastModified = modified
        // Local edits not written yet are merged in, otherwise the file is the truth
        // (that way notes deleted on the other Mac go away here too)
        applyExternal(hasUnsavedChanges ? Self.merge(notes, remote) : remote)
    }

    // MARK: - Saving

    private func scheduleSave() {
        hasUnsavedChanges = true
        saveWork?.cancel()
        let work = DispatchWorkItem { [weak self] in self?.saveNow() }
        saveWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6, execute: work)
    }

    func saveNow() {
        saveWork?.cancel()
        if location == .iCloud {
            // Never overwrite a file iCloud has not brought down yet
            if isEvicted { requestDownload(); scheduleSave(); return }
            // The other Mac wrote in the meantime: merge before overwriting
            if let modified = modificationDate(), modified != lastModified,
               let remote = Self.load(fileURL) {
                applyExternal(Self.merge(notes, remote))
            }
        }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(notes) {
            try? data.write(to: fileURL, options: .atomic)
            lastModified = modificationDate()
            hasUnsavedChanges = false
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
