import Foundation
// import AuthenticationServices

class LoginViewModel: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var username: String? = nil

    func login() {
        // let authURL = URL(string: "https://cod-credible-evidently.ngrok-free.app/var/www/html/loginpage.html")!
        // authenticate(with: authURL)
        print("Login function called, but AuthenticationServices is disabled.")
        // For testing, let's just set authenticated to true
        self.isAuthenticated = true
        self.username = "TestUser"
    }

    func handle(url: URL) {
        // Extract the username from the URL
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let username = components.queryItems?.first(where: { $0.name == "username" })?.value else {
            return
        }

        self.username = username
        isAuthenticated = true
    }

    // private func authenticate(with url: URL) {
    //     let session = ASWebAuthenticationSession(url: url, callbackURLScheme: "nangpt") { callbackURL, error in
    //         if let callbackURL = callbackURL {
    //             self.handle(url: callbackURL)
    //         }
    //     }
    //
    //     session.presentationContextProvider = self
    //     session.start()
    // }
}

// extension LoginViewModel: ASWebAuthenticationPresentationContextProviding {
//     func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
//         return ASPresentationAnchor()
//     }
// }