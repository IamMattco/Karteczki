import SwiftUI

enum NoteKind: String, Codable {
    case text, checklist
}

enum NoteColor: String, Codable, CaseIterable, Identifiable {
    case sunset, mint, indigo, gold, violet
    var id: Self { self }

    var colors: [Color] {
        switch self {
        case .sunset: return [Color(red: 1.0, green: 0.55, blue: 0.25), Color(red: 1.0, green: 0.25, blue: 0.45)]
        case .mint:   return [Color(red: 0.20, green: 0.88, blue: 0.69), Color(red: 0.10, green: 0.75, blue: 0.80)]
        case .indigo: return [Color(red: 0.35, green: 0.34, blue: 0.84), Color(red: 0.55, green: 0.60, blue: 1.0)]
        case .gold:   return [Color(red: 1.0, green: 0.80, blue: 0.0), Color(red: 1.0, green: 0.58, blue: 0.0)]
        case .violet: return [Color(red: 0.69, green: 0.32, blue: 0.87), Color(red: 0.80, green: 0.25, blue: 0.95)]
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

struct ChecklistItem: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var done = false
}

struct Note: Identifiable, Codable, Equatable {
    var id = UUID()
    var title = ""
    var kind: NoteKind = .text
    var body = ""
    var items: [ChecklistItem] = []
    var color: NoteColor = .sunset
    var pinned = false
    var created = Date()
    var updated = Date()

    var doneCount: Int { items.filter(\.done).count }
    var progress: Double { items.isEmpty ? 0 : Double(doneCount) / Double(items.count) }
    var isComplete: Bool { kind == .checklist && !items.isEmpty && doneCount == items.count }
    var displayTitle: String { title.isEmpty ? L10n.untitled : title }
    var isEmpty: Bool {
        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        items.isEmpty
    }
}

func relativeDate(_ date: Date) -> String {
    if abs(date.timeIntervalSinceNow) < 60 { return L10n.justNow }
    let f = RelativeDateTimeFormatter()
    f.locale = L10n.locale
    f.unitsStyle = .full
    return f.localizedString(for: date, relativeTo: Date())
}
