import SwiftUI
import AppKit

@main
struct CatPetApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var vm = CatViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
        }
        .windowStyle(.hiddenTitleBar)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        CatAssets.preload()
        // Set Dock and app icon from bundle resource
        if let iconURL = Bundle.main.url(forResource: "CatPet", withExtension: "icns"),
           let iconImage = NSImage(contentsOf: iconURL) {
            NSApplication.shared.applicationIconImage = iconImage
        }
        configureWindows()
        // SwiftUI may recreate windows; re-apply styles when any window becomes key
        NotificationCenter.default.addObserver(
            forName: NSWindow.didBecomeKeyNotification,
            object: nil,
            queue: .main
        ) { [weak self] note in
            guard let w = note.object as? NSWindow else { return }
            self?.applyStyle(to: w)
        }
    }

    private func configureWindows() {
        NSApplication.shared.windows.forEach(applyStyle)
    }

    private func applyStyle(to window: NSWindow) {
        window.isOpaque = false
        window.backgroundColor = .clear
        window.styleMask = [.borderless, .fullSizeContentView]
        window.level = .floating
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.hasShadow = false
        window.acceptsMouseMovedEvents = true
        window.isMovable = false

        let size = CGSize(width: 240, height: 340)
        if let screen = window.screen ?? NSScreen.main {
            let frame = screen.visibleFrame
            let x = frame.minX + (frame.width - size.width) / 2
            let y = frame.minY + (frame.height - size.height) / 2
            window.setFrame(CGRect(origin: CGPoint(x: x, y: y), size: size), display: true)
        }

        window.makeKeyAndOrderFront(nil)
    }
}
