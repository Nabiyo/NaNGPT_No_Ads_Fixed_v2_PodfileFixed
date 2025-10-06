
import SwiftUI

struct ContentView: View {
    @State private var isActive: Bool = false

    var body: some View {
        ZStack {
            if self.isActive {
                LoginView()
            } else {
                SplashScreenView()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                withAnimation {
                    self.isActive = true
                }
            }
        }
    }
}


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}