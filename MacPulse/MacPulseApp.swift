import SwiftUI

@main
struct MacPulseApp: App {
    var body: some Scene {
            MenuBarExtra("MacPulse", systemImage: "display") {
                ContentView()
            }
            .menuBarExtraStyle(.window)
    }
}
