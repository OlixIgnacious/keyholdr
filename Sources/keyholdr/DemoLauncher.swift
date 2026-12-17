import AppKit
import KeyholdrKit

/// Switches between the real vault and the sample vault by starting a fresh copy
/// of the app (demo mode is decided once, at launch) and quitting this one.
enum DemoLauncher {
    static func relaunch(demo: Bool) {
        let config = NSWorkspace.OpenConfiguration()
        config.arguments = demo ? ["--demo"] : []
        config.createsNewApplicationInstance = true
        NSWorkspace.shared.openApplication(at: Bundle.main.bundleURL, configuration: config) { _, error in
            guard error == nil else { return }
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
    }
}
