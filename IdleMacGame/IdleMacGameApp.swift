import SwiftUI

extension CGFloat: Randomable {}

@main
struct IdleMacGameApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Create the floating window
        let contentView = ContentView()

        // Get screen dimensions
        guard let screen = NSScreen.main else { return }
        let screenRect = screen.visibleFrame

        // Position at bottom-right corner
        let windowWidth: CGFloat = 200
        let windowHeight: CGFloat = 150
        let xPos = screenRect.maxX - windowWidth - 20
        let yPos = screenRect.minY + 20

        window = NSWindow(
            contentRect: NSRect(x: xPos, y: yPos, width: windowWidth, height: windowHeight),
            styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )

        window.contentView = NSHostingView(rootView: contentView)
        window.title = "Samus Adventure"
        window.level = .floating // Always on top
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isMovableByWindowBackground = true
        window.titlebarAppearsTransparent = true
        window.makeKeyAndOrderFront(nil)

        // Activate the app
        NSApp.activate(ignoringOtherApps: true)
    }
}
