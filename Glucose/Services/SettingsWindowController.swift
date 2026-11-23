import AppKit
import SwiftUI

/// Shows `SettingsView` in a plain AppKit window. The SwiftUI `Settings` scene
/// can't be opened from here: macOS 14 ignores the `showSettingsWindow:`
/// action, and `openSettings` only works from views inside a SwiftUI scene,
/// not from the popover's `NSHostingView`.
///
/// While the window is open the app runs as a regular app, so it has a Dock
/// icon and shows up in Cmd-Tab. It goes back to a menu-bar-only accessory app
/// when the window closes.
@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private let store: GlucoseStore
    private var window: NSWindow?

    init(store: GlucoseStore) {
        self.store = store
    }

    func show() {
        let window = self.window ?? makeWindow()
        self.window = window
        center(window)
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// Center on the screen under the mouse, which is the one whose menu bar
    /// was just clicked. `NSWindow.center()` puts the window above center, and
    /// can run before SwiftUI has sized the content.
    private func center(_ window: NSWindow) {
        if let view = window.contentViewController?.view {
            window.setContentSize(view.fittingSize)
        }
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { $0.frame.contains(mouse) }) ?? NSScreen.main
        else { return }
        let visible = screen.visibleFrame
        let size = window.frame.size
        window.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2,
                                      y: visible.midY - size.height / 2))
    }

    private func makeWindow() -> NSWindow {
        let controller = NSHostingController(rootView: SettingsView().environment(store))
        // Resize the window when the Sign out row comes or goes.
        controller.sizingOptions = [.preferredContentSize]
        let window = NSWindow(contentViewController: controller)
        window.title = "Glucose Settings"
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.delegate = self
        return window
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
