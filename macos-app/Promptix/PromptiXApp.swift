import SwiftUI
import AppKit

@main
struct PromptiXApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState()

    var body: some Scene {
        Settings {
            ContentView()
                .environmentObject(appState)
        }

        MenuBarExtra("Promptix", systemImage: "bolt.fill") {
            MenuBarView()
                .environmentObject(appState)
        }
        .menuBarExtraStyle(.window)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var hotkeyMonitor: HotkeyMonitor?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Initialize hotkey monitoring
        hotkeyMonitor = HotkeyMonitor()
        hotkeyMonitor?.startMonitoring()

        // Request accessibility permissions
        requestAccessibilityPermissions()
    }

    func requestAccessibilityPermissions() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true]
        let accessEnabled = AXIsProcessTrustedWithOptions(options)

        if !accessEnabled {
            print("Accessibility permissions not granted")
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        hotkeyMonitor?.stopMonitoring()
    }
}
