import SwiftUI
import ToastKit

@main
struct ToastKitDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .toastHost()
        }
    }
}
