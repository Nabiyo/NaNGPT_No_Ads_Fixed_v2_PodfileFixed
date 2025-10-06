//
//  GoogleSignInButton.swift
//  NaNGPT
//
//  Created by Nana Akwasi Boamah on 26/06/2025.
//

import SwiftUI

struct GoogleSignInButton: View {
    var body: some View {
        Text("Sign in with Google")
            .font(.headline)
            .foregroundColor(.white)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.blue)
            .cornerRadius(10)
    }
}

struct GoogleSignInButton_Previews: PreviewProvider {
    static var previews: some View {
        GoogleSignInButton()
    }
}
