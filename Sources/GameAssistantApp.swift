import SwiftUI

@main
struct GameAssistantApp: App {
    @AppStorage("xb_license") private var license: String = ""

    var body: some Scene {
        WindowGroup {
            Group {
                if license.isEmpty {
                    ActivationView()
                } else {
                    ContentView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
