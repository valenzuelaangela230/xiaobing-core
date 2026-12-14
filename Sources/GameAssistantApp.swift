import SwiftUI

@main
struct GameAssistantApp: App {
    @AppStorage("xb_license") private var license: String = ""

    /// 本次启动是否还需要展示欢迎页
    @State private var showWelcome = true

    var body: some Scene {
        WindowGroup {
            Group {
                if license.isEmpty {
                    ActivationView()
                } else if showWelcome {
                    WelcomeView(onEnter: { showWelcome = false })
                } else {
                    ContentView()
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
