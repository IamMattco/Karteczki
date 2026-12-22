import Foundation

/// UI strings in English and Polish, picked from the system language.
/// Kept in code on purpose: SwiftPM resource bundles need extra steps in a
/// hand-made .app, and this way `swift run` and `build-app.sh` behave the same.
/// To add a language: add a case to `Lang` and an argument to `t`.
enum L10n {
    enum Lang: String { case en, pl }

    /// First preferred system language we support, English otherwise
    static let lang: Lang = Locale.preferredLanguages
        .lazy
        .compactMap { Lang(rawValue: String($0.prefix(2))) }
        .first ?? .en

    /// Locale for dates, matching the UI language
    static let locale = Locale(identifier: lang.rawValue)

    private static func t(_ en: String, _ pl: String) -> String {
        switch lang {
        case .en: return en
        case .pl: return pl
        }
    }

    // List
    static var all: String { t("All", "Wszystkie") }
    static var notes: String { t("Notes", "Notatki") }
    static var lists: String { t("Lists", "Listy") }
    static var done: String { t("Done", "Gotowe") }
    static var searchPlaceholder: String { t("Search notes…", "Szukaj karteczek…") }
    static func doneCount(_ n: Int) -> String { t("Done: \(n)", "Gotowe: \(n)") }
    static var launchAtLogin: String { t("Open at login", "Uruchamiaj przy logowaniu") }
    static var storeInICloud: String { t("Keep notes in iCloud Drive", "Trzymaj karteczki w iCloud Drive") }
    static var showInFinder: String { t("Show notes file in Finder", "Pokaż plik z karteczkami w Finderze") }
    static var openWindow: String { t("Open in a window", "Otwórz w oknie") }
    static var pickNote: String { t("Pick a note", "Wybierz karteczkę") }
    static var pickNoteHint: String { t("Or click + to start a new one.", "Albo kliknij +, żeby zacząć nową.") }
    static var quit: String { t("Quit", "Zakończ") }
    static var emptyNote: String { t("Empty note", "Pusta notatka") }
    static func more(_ n: Int) -> String { t("+\(n) more", "+\(n) więcej") }
    static var pin: String { t("Pin", "Przypnij") }
    static var unpin: String { t("Unpin", "Odepnij") }
    static var delete: String { t("Delete", "Usuń") }
    static var untitled: String { t("Untitled", "Bez tytułu") }
    static func deleted(_ title: String) -> String { t("Deleted \u{201C}\(title)\u{201D}", "Usunięto \u{201E}\(title)\u{201D}") }
    static var undo: String { t("Undo", "Cofnij") }
    static var justNow: String { t("just now", "przed chwilą") }

    // Empty states
    static var nothingFound: String { t("Nothing found", "Nic nie znaleziono") }
    static var tryAnotherWord: String { t("Try another word.", "Spróbuj innego słowa.") }
    static var nothingDone: String { t("Nothing finished yet", "Jeszcze nic nie ukończone") }
    static var doneHint: String { t("Finished lists end up here.", "Ukończone listy trafią tutaj.") }
    static var startFirst: String { t("Start with your first note", "Zacznij od pierwszej karteczki") }
    static var startHint: String { t("Click + to add a note or a list.", "Kliknij + i dodaj notatkę albo listę.") }

    // Editor
    static var title: String { t("Title", "Tytuł") }
    static var color: String { t("Color", "Kolor") }
    static var text: String { t("Text", "Tekst") }
    static var checklist: String { t("Checklist", "Checklista") }
    static func edited(_ when: String) -> String {
        t("Edited \(when) · saves automatically", "Edytowano \(when) · zapisuje się automatycznie")
    }
    static var writeSomething: String { t("Write something…", "Napisz coś…") }
    static var progress: String { t("Progress", "Postęp") }
    static func doneOf(_ done: Int, _ total: Int) -> String { t("\(done) of \(total)", "\(done) z \(total)") }
    static var item: String { t("Item", "Punkt") }
    static var addItem: String { t("Add item…", "Dodaj punkt…") }
}
