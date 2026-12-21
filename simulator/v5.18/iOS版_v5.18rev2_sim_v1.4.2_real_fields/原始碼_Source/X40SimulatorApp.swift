import SwiftUI

@main
struct X40SimulatorApp: App {
    var body: some Scene {
        WindowGroup {
            SimulatorScreen()
                .ignoresSafeArea()
                .background(Color(red: 0.043, green: 0.067, blue: 0.102))
        }
    }
}
