import SwiftUI
import ServiceManagement

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    /// Only an .app bundle can be a login item (not `swift run`)
    var canLaunchAtLogin: Bool { Bundle.main.bundlePath.hasSuffix(".app") }

    var launchAtLogin: Bool {
        get { SMAppService.mainApp.status == .enabled }
        set {
            objectWillChange.send()
            do {
                if newValue { try SMAppService.mainApp.register() }
                else { try SMAppService.mainApp.unregister() }
            } catch {
                NSLog("Karteczki: login item change failed: \(error)")
            }
        }
    }
}

/// Gear menu in the list footer
struct SettingsMenu: View {
    @ObservedObject var settings = AppSettings.shared

    var body: some View {
        Menu {
            Toggle(L10n.launchAtLogin, isOn: $settings.launchAtLogin)
                .disabled(!settings.canLaunchAtLogin)
        } label: {
            Image(systemName: "gearshape")
                .font(.system(size: 12, weight: .semibold))
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .foregroundStyle(Color.white.opacity(0.55))
    }
}
