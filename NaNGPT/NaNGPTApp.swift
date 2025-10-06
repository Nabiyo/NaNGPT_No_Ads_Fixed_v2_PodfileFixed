import SwiftUI
import FirebaseCore

@main
struct NaNGPTApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var loginViewModel = LoginViewModel()

    init() {
        print("NaNGPTApp: App is starting up!")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(loginViewModel)
                .onOpenURL { url in
                    loginViewModel.handle(url: url)
                }
        }
    }
}