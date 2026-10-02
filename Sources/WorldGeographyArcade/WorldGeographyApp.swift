import AppKit
import SwiftUI

@main
struct WorldGeographyArcadeApp: App {
    init() {
        NSApplication.shared.setActivationPolicy(.regular)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // `swift run` starts from Terminal, which can otherwise keep keyboard focus.
                    DispatchQueue.main.async {
                        NSApplication.shared.activate(ignoringOtherApps: true)
                    }
                }
        }
        .defaultSize(width: 600, height: 560)
    }
}
