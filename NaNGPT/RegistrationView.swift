//
//  RegistrationView.swift
//  NaNGPT
//
//  Created by Nana Akwasi Boamah on 26/06/2025.
//

import SwiftUI

struct RegistrationView: View {
    @Binding var showRegistration: Bool
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var registrationMessage = ""

    var body: some View {
        VStack {
            Text("Register for NaNGPT")
                .font(.largeTitle)
                .padding()

            TextField("Username", text: $username)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
                .autocapitalization(.none)

            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)

            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            Button("Register") {
                registerUser()
            }
            .padding()

            Text(registrationMessage)
                .foregroundColor(.red)
                .padding()

            Button("Back to Login") {
                showRegistration = false
            }
            .padding()
        }
    }

    private func registerUser() {
        // Placeholder for your PHP server endpoint
        let phpServerEndpoint = "https://cod-credible-evidently.ngrok-free.app/var/www/html/loginpage.html"

        guard let url = URL(string: phpServerEndpoint) else {
            registrationMessage = "Invalid server URL."
            return
        }

        let body: [String: Any] = [
            "username": username,
            "email": email,
            "password": password
        ]

        guard let jsonData = try? JSONSerialization.data(withJSONObject: body) else {
            registrationMessage = "Error encoding registration data."
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = jsonData

        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    registrationMessage = "Network error: \(error.localizedDescription)"
                    return
                }

                guard let httpResponse = response as? HTTPURLResponse else {
                    registrationMessage = "Invalid response from server."
                    return
                }

                if httpResponse.statusCode == 200 {
                    registrationMessage = "Registration successful!"
                    // Optionally, navigate back to login or directly to chat
                    // showRegistration = false
                } else {
                    let responseString = data.map { String(decoding: $0, as: UTF8.self) } ?? "Unknown error"
                    registrationMessage = "Registration failed: Status \(httpResponse.statusCode) - \(responseString)"
                }
            }
        }.resume()
    }
}

struct RegistrationView_Previews: PreviewProvider {
    static var previews: some View {
        RegistrationView(showRegistration: .constant(true))
    }
}
