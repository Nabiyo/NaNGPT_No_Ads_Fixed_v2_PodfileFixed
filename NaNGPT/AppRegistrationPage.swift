import SwiftUI

struct AppRegistrationPage: View {
    @Binding var showRegistration: Bool
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var registrationMessage = ""
    @State private var isRegistered = false

    var body: some View {
        VStack {
            Text("Create Account")
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.bottom, 30)

            TextField("Username", text: $username)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(5.0)
                .padding(.bottom, 20)

            TextField("Email", text: $email)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(5.0)
                .padding(.bottom, 20)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)

            SecureField("Password", text: $password)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(5.0)
                .padding(.bottom, 20)

            SecureField("Confirm Password", text: $confirmPassword)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(5.0)
                .padding(.bottom, 20)

            if !registrationMessage.isEmpty {
                Text(registrationMessage)
                    .foregroundColor(isRegistered ? .green : .red)
                    .padding()
            }

            Button(action: {
                registerUser()
            }) {
                Text("Register")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(width: 220, height: 60)
                    .background(Color.blue)
                    .cornerRadius(15.0)
            }
            .disabled(!isFormValid)

            Button("Back to Login") {
                showRegistration = false
            }
            .padding()
        }
        .padding()
    }

    var isFormValid: Bool {
        !email.isEmpty && isValidEmail(email) && !password.isEmpty && password == confirmPassword && !username.isEmpty
    }

    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }

    func registerUser() {
        guard isFormValid else {
            registrationMessage = "Please fill all fields correctly."
            isRegistered = false
            return
        }

        guard let url = URL(string: "https://cod-credible-evidently.ngrok-free.app/var/www/html/loginpage.html") else {
            registrationMessage = "Invalid URL"
            isRegistered = false
            return
        }

        let parameters: [String: Any] = [
            "username": username,
            "email": email,
            "password": password
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: [])
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    registrationMessage = "Registration failed: \(error.localizedDescription)"
                    isRegistered = false
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                    registrationMessage = "Registration failed with status code: \((response as? HTTPURLResponse)?.statusCode ?? 0)"
                    isRegistered = false
                    return
                }

                registrationMessage = "Registration successful!"
                isRegistered = true
            }
        }.resume()
    }
}

struct AppRegistrationPage_Previews: PreviewProvider {
    static var previews: some View {
        AppRegistrationPage(showRegistration: .constant(true))
    }
}