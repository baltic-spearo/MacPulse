import SwiftUI

@main
struct MacPulseApp: App {
    @State private var monitor = SystemMonitor()

    var body: some Scene {
            MenuBarExtra("MacPulse", systemImage: "display") {
                ContentView(monitor: monitor)
            }
            .menuBarExtraStyle(.window)
    }
}
