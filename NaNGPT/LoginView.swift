import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var viewModel: LoginViewModel
    @State private var appleSignInDelegate: SignInWithAppleDelegates?

    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                VStack(spacing: 20) {
                    Image("companylogoicon")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity) // Fill available space

                    NavigationLink(destination: ChatView(username: "Guest")) {
                        Text("Continue as Guest")
                    }
                    .buttonStyle(WhiteBorderButtonStyle())

                    Button("SignUp/Register") {
                        viewModel.login()
                    }
                    .buttonStyle(WhiteBorderButtonStyle())

                    Button("Login with Apple") {
                        let request = ASAuthorizationAppleIDProvider().createRequest()
                        request.requestedScopes = [.fullName, .email]

                        self.appleSignInDelegate = SignInWithAppleDelegates(onCompletion: { result in
                            switch result {
                            case .success(let authResult):
                                print("Apple Login Successful")
                                switch authResult.credential {
                                case let appleIDCredential as ASAuthorizationAppleIDCredential:
                                    let userIdentifier = appleIDCredential.user
                                    let fullName = appleIDCredential.fullName
                                    let email = appleIDCredential.email

                                    // You can now use this information to authenticate the user in your app
                                    print("User ID: \(userIdentifier)")
                                    print("Full Name: \(fullName?.givenName ?? "") \(fullName?.familyName ?? "")")
                                    print("Email: \(email ?? "")")

                                    // Send user data to the server
                                    sendUserDataToServer(userID: userIdentifier, fullName: fullName, email: email)

                                default:
                                    break
                                }
                            case .failure(let error):
                                print("Apple Login Failed: \(error.localizedDescription)")
                            }
                        })

                        let controller = ASAuthorizationController(authorizationRequests: [request])
                        controller.delegate = self.appleSignInDelegate
                        controller.performRequests()
                    }
                    .buttonStyle(WhiteBorderButtonStyle())
                    
                    Button("Login with Google") {
                        // Add Google login logic here
                    }
                    .buttonStyle(WhiteBorderButtonStyle())

                    Button("Login with Meta") {
                        // Add Meta login logic here
                    }
                    .buttonStyle(WhiteBorderButtonStyle())

                    Button("Login with Microsoft") {
                        // Add Microsoft login logic here
                    }
                    .buttonStyle(WhiteBorderButtonStyle())

                    Button("Login with x.com") {
                        // Add x.com login logic here
                    }
                    .buttonStyle(WhiteBorderButtonStyle())
                }
                .padding(.horizontal)
            }
            .navigationBarHidden(true)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    func sendUserDataToServer(userID: String, fullName: PersonNameComponents?, email: String?) {
        guard let url = URL(string: "https://cod-credible-evidently.ngrok-free.app/var/www/html/loginpage.html") else {
            print("Invalid URL")
            return
        }

        let parameters: [String: Any] = [
            "user_id": userID,
            "full_name": "\(fullName?.givenName ?? "") \(fullName?.familyName ?? "")",
            "email": email ?? ""
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: [])
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("Failed to send user data: \(error.localizedDescription)")
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    print("Failed to send user data with status code: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
                    return
                }

                print("User data sent successfully")
            }
        }.resume()
    }
}

struct WhiteBorderButtonStyle: ButtonStyle {
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.black)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(Color.white, lineWidth: 1)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(LoginViewModel())
    }
}